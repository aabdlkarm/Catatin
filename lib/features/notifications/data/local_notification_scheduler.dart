import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/l10n/strings.dart';
import '../domain/notification_scheduler.dart';
import '../domain/reminder_plan.dart';

/// Penjadwal notifikasi lokal Android (tanpa server, tanpa internet).
///
/// Memakai alarm *inexact* (`inexactAllowWhileIdle`) agar tidak perlu izin
/// alarm tepat waktu; pengingat bisa mundur beberapa menit saat hemat daya.
class LocalNotificationScheduler implements NotificationScheduler {
  LocalNotificationScheduler._(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;
  final _taps = StreamController<String>.broadcast();
  Future<void> _queue = Future.value();

  static const _icon = 'ic_stat_catatin';
  static const _taskChannel = 'task_deadlines';
  static const _classChannel = 'class_schedule';

  /// Siapkan zona waktu dan plugin. Gagal (mis. platform tak didukung) → no-op.
  static Future<NotificationScheduler> create() async {
    try {
      tzdata.initializeTimeZones();
      try {
        final info = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(info.identifier));
      } on Object {
        // Zona tidak dikenali: tetap UTC; waktu dihitung dari DateTime lokal.
      }
      final plugin = FlutterLocalNotificationsPlugin();
      final scheduler = LocalNotificationScheduler._(plugin);
      await plugin.initialize(
        settings: const InitializationSettings(android: AndroidInitializationSettings(_icon)),
        onDidReceiveNotificationResponse: (r) {
          final route = r.payload;
          if (route != null && route.startsWith('/')) scheduler._taps.add(route);
        },
      );
      final launch = await plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        scheduler._launchRoute = launch!.notificationResponse?.payload;
      }
      return scheduler;
    } on Object catch (e) {
      debugPrint('Notifikasi tidak tersedia: $e');
      return const NoopNotificationScheduler();
    }
  }

  String? _launchRoute;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  NotificationDetails _details(ReminderKind kind, S s) => NotificationDetails(
    android: kind == ReminderKind.task
        ? AndroidNotificationDetails(
            _taskChannel,
            s.channelTasks,
            channelDescription: s.channelTasksDesc,
            importance: Importance.high,
            priority: Priority.high,
            category: AndroidNotificationCategory.reminder,
          )
        : AndroidNotificationDetails(
            _classChannel,
            s.channelClasses,
            channelDescription: s.channelClassesDesc,
            importance: Importance.high,
            priority: Priority.high,
            category: AndroidNotificationCategory.event,
          ),
  );

  /// Jalankan berurutan: sinkronisasi cepat beruntun tidak saling tumpang tindih.
  Future<void> _serial(Future<void> Function() body) {
    final next = _queue.then((_) => body());
    _queue = next.catchError((Object e) => debugPrint('Gagal menjadwalkan notifikasi: $e'));
    return next;
  }

  @override
  Future<void> replaceAll(List<Reminder> reminders, S strings) => _serial(() async {
    await _plugin.cancelAllPendingNotifications();
    for (final r in reminders) {
      await _plugin.zonedSchedule(
        id: r.id,
        title: r.title,
        body: r.body,
        payload: r.route,
        scheduledDate: tz.TZDateTime.from(r.at, tz.local),
        notificationDetails: _details(r.kind, strings),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: r.weekly ? DateTimeComponents.dayOfWeekAndTime : null,
      );
    }
  });

  @override
  Future<void> cancelAll() => _serial(_plugin.cancelAllPendingNotifications);

  @override
  Future<bool> requestPermission() async {
    final android = _android;
    if (android == null) return true;
    if (await android.areNotificationsEnabled() ?? false) return true;
    return await android.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> showTest(S strings) => _plugin.show(
    id: 0,
    title: strings.testNotificationTitle,
    body: strings.testNotificationBody,
    payload: '/profile',
    notificationDetails: _details(ReminderKind.task, strings),
  );

  @override
  Stream<String> get taps => _taps.stream;

  @override
  Future<String?> takeLaunchRoute() async {
    final r = _launchRoute;
    _launchRoute = null;
    return r;
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/strings.dart';
import 'reminder_plan.dart';

/// Penjadwal notifikasi perangkat. Implementasi nyata ada di
/// `LocalNotificationScheduler`; default no-op dipakai di test.
abstract class NotificationScheduler {
  /// Ganti semua pengingat terjadwal dengan [reminders].
  Future<void> replaceAll(List<Reminder> reminders, S strings);

  Future<void> cancelAll();

  /// Minta izin notifikasi (Android 13+). true bila diizinkan.
  Future<bool> requestPermission();

  /// Tampilkan notifikasi uji sekarang.
  Future<void> showTest(S strings);

  /// Rute dari notifikasi yang diketuk (termasuk yang membuka aplikasi).
  Stream<String> get taps;

  /// Rute notifikasi yang membuka aplikasi dari keadaan tertutup (sekali pakai).
  Future<String?> takeLaunchRoute();
}

class NoopNotificationScheduler implements NotificationScheduler {
  const NoopNotificationScheduler();

  @override
  Future<void> replaceAll(List<Reminder> reminders, S strings) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> showTest(S strings) async {}

  @override
  Stream<String> get taps => const Stream.empty();

  @override
  Future<String?> takeLaunchRoute() async => null;
}

/// Di-override di `main` dengan penjadwal perangkat.
final notificationSchedulerProvider = Provider<NotificationScheduler>((_) => const NoopNotificationScheduler());

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:catatin_app/app.dart';
import 'package:catatin_app/core/l10n/strings.dart';
import 'package:catatin_app/core/riverpod.dart';
import 'package:catatin_app/core/storage/local_store.dart';
import 'package:catatin_app/core/ui/theme/catatin_colors.dart';
import 'package:catatin_app/features/auth/data/local_auth_repository.dart';
import 'package:catatin_app/features/auth/domain/auth_repository.dart';
import 'package:catatin_app/features/backup/data/backup_file_gateway.dart';
import 'package:catatin_app/features/notifications/domain/notification_scheduler.dart';
import 'package:catatin_app/features/profile/ui/profile_screen.dart';
import 'package:catatin_app/features/settings/data/local_settings_repository.dart';
import 'package:catatin_app/features/settings/domain/settings_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/fake_notification_scheduler.dart';

class MemoryGateway implements BackupFileGateway {
  Uint8List? saved;
  String? savedName;
  Uint8List? toPick;

  @override
  Future<bool> save(String fileName, Uint8List bytes) async {
    savedName = fileName;
    saved = bytes;
    return true;
  }

  @override
  Future<Uint8List?> pick() async => toPick;
}

/// Aplikasi utuh (penyimpanan asli) untuk fitur baru: notifikasi, bahasa,
/// ekspor/impor JSON.
void main() {
  late Directory dir;
  late FakeNotificationScheduler notif;
  late MemoryGateway gateway;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('catatin_new_');
    notif = FakeNotificationScheduler();
    gateway = MemoryGateway();
  });
  tearDown(() {
    dir.deleteSync(recursive: true);
    S.current = S.id;
  });

  // Memuat data dari file asli butuh banyak siklus IO. Setelah aksi yang
  // memunculkan SnackBar (4 dtk) pakai [step] kecil agar belum hilang.
  Future<void> settle(WidgetTester t, {int n = 40, int step = 100}) async {
    for (var i = 0; i < n; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await t.pump(Duration(milliseconds: step));
    }
  }

  Future<void> start(WidgetTester t, Directory d) async {
    await initializeDateFormatting('id_ID');
    await initializeDateFormatting('en_US');
    final store = LocalStore(d);
    final auth = (await t.runAsync(() => LocalAuthRepository.open(store)))!;
    final settings = (await t.runAsync(() => LocalSettingsRepository(store).load()))!;
    await t.pumpWidget(
      ProviderScope(
        retry: noRetry,
        overrides: [
          localStoreProvider.overrideWithValue(store),
          authRepositoryProvider.overrideWithValue(auth),
          initialSettingsProvider.overrideWithValue(settings),
          notificationSchedulerProvider.overrideWithValue(notif),
          backupFileGatewayProvider.overrideWithValue(gateway),
        ],
        child: const CatatinApp(),
      ),
    );
    await settle(t);
  }

  Future<void> seed(Directory d) async {
    final store = LocalStore(d);
    final due = DateTime.now().add(const Duration(days: 3));
    await store.writeList('courses', [
      {'id': 'c1', 'name': 'Kalkulus', 'day_of_week': 1, 'start_minute': 480, 'end_minute': 580, 'color': -12627531},
    ]);
    await store.writeList('tasks', [
      {
        'id': 't1',
        'title': 'Kuis Bab 3',
        'is_done': false,
        'created_at': '2026-11-01T00:00:00.000Z',
        'due_at': due.toUtc().toIso8601String(),
        'course_id': 'c1',
      },
    ]);
  }

  Finder profileList() => find.descendant(of: find.byType(ProfileScreen), matching: find.byType(Scrollable)).first;

  Future<void> openProfileMenu(WidgetTester t, String key) async {
    await t.tap(find.byKey(const ValueKey('nav-Profil')));
    await settle(t);
    await t.scrollUntilVisible(find.byKey(ValueKey(key)), 200, scrollable: profileList());
    await t.ensureVisible(find.byKey(ValueKey(key)));
    await t.pump();
    await t.tap(find.byKey(ValueKey(key)));
    await settle(t, step: 25);
  }

  testWidgets('pengingat dijadwalkan, ganti bahasa, lalu notifikasi dimatikan', (t) async {
    await t.runAsync(() => seed(dir));
    await start(t, dir);
    await t.tap(find.text('Mulai'));
    await settle(t);

    // Satu kelas mingguan + satu deadline tugas.
    expect(notif.last.map((r) => r.title), containsAll(['Kelas: Kalkulus', 'Deadline: Kuis Bab 3']));
    expect(notif.permissionRequests, greaterThan(0));

    await openProfileMenu(t, 'menu-language');
    await t.tap(find.byKey(const ValueKey('lang-en')));
    await settle(t);
    expect(find.text('Tasks'), findsOneWidget); // label nav
    expect(find.text('Profile'), findsWidgets);
    expect(jsonDecode(File('${dir.path}/settings.json').readAsStringSync())['language'], 'en');
    expect(notif.last.map((r) => r.title), containsAll(['Class: Kalkulus', 'Due: Kuis Bab 3']));

    await t.scrollUntilVisible(
      find.byKey(const ValueKey('menu-notifications')),
      200,
      scrollable: profileList(),
    );
    await t.ensureVisible(find.byKey(const ValueKey('menu-notifications')));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('menu-notifications')));
    await settle(t);
    expect(find.text('2 reminders scheduled'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('switch-notifications')));
    await settle(t);
    expect(notif.last, isEmpty);
    expect(find.text('0 reminders scheduled'), findsOneWidget);

    // Bahasa & pengaturan tetap setelah aplikasi dibuka ulang.
    await t.pumpWidget(const SizedBox());
    await start(t, dir);
    expect(find.text('Tasks'), findsOneWidget);
    expect(notif.last, isEmpty);
  });

  testWidgets('tampilan: mode gelap + aksen teal diterapkan dan disimpan', (t) async {
    await start(t, dir);
    await t.tap(find.text('Mulai'));
    await settle(t);

    await openProfileMenu(t, 'menu-appearance');
    final scheduled = notif.plans.length;
    await t.tap(find.byKey(const ValueKey('theme-dark')));
    await settle(t, step: 25);
    await t.tap(find.byKey(const ValueKey('accent-teal')));
    await settle(t, step: 25);

    final ctx = t.element(find.byType(ProfileScreen));
    expect(Theme.of(ctx).brightness, Brightness.dark);
    expect(ctx.cc.isDark, isTrue);
    final saved = jsonDecode(File('${dir.path}/settings.json').readAsStringSync());
    expect(saved['theme_mode'], 'dark');
    expect(saved['accent'], 'teal');
    // Ganti tampilan tidak menjadwalkan ulang notifikasi.
    expect(notif.plans.length, scheduled);

    // Tetap setelah aplikasi dibuka ulang.
    await t.pumpWidget(const SizedBox());
    await start(t, dir);
    final again = t.element(find.byType(Scaffold).first);
    expect(Theme.of(again).brightness, Brightness.dark);
  });

  testWidgets('ekspor JSON lalu impor di perangkat lain', (t) async {
    await t.runAsync(() => seed(dir));
    await start(t, dir);
    await t.tap(find.text('Mulai'));
    await settle(t);

    await openProfileMenu(t, 'menu-export');
    expect(find.text('Cadangan berhasil disimpan.'), findsOneWidget);
    expect(gateway.savedName, startsWith('catatin-backup-'));
    expect(utf8.decode(gateway.saved!), contains('Kuis Bab 3'));

    // "HP baru" kosong.
    final dir2 = Directory.systemTemp.createTempSync('catatin_new2_');
    addTearDown(() => dir2.deleteSync(recursive: true));
    await t.pumpWidget(const SizedBox());
    await start(t, dir2);
    await t.tap(find.text('Mulai'));
    await settle(t);
    expect(find.text('Belum ada tugas. Tekan + untuk menambah.'), findsOneWidget);

    // File rusak ditolak tanpa mengubah data.
    gateway.toPick = Uint8List.fromList(utf8.encode('{"format":"lain"}'));
    await openProfileMenu(t, 'menu-import');
    expect(find.text('File bukan cadangan Catatin yang valid.'), findsOneWidget);

    gateway.toPick = gateway.saved;
    await t.tap(find.byKey(const ValueKey('menu-import')));
    await settle(t);
    expect(find.text('Ganti data dengan cadangan?'), findsOneWidget);
    expect(find.textContaining('1 tugas, 1 mata kuliah, 0 kartu, 0 catatan'), findsOneWidget);
    await t.tap(find.text('Ganti data'));
    await settle(t, step: 25);
    expect(find.text('Data berhasil dipulihkan.'), findsOneWidget);
    expect(File('${dir2.path}/tasks.json').readAsStringSync(), contains('Kuis Bab 3'));

    await t.tap(find.byKey(const ValueKey('nav-Tugas')));
    await settle(t);
    expect(find.text('Kuis Bab 3'), findsOneWidget);
    expect(notif.last.map((r) => r.title), contains('Deadline: Kuis Bab 3'));
  });
}

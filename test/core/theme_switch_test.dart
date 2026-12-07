import 'package:catatin_app/core/l10n/strings.dart';
import 'package:catatin_app/core/ui/theme/app_theme.dart';
import 'package:catatin_app/core/ui/theme/catatin_colors.dart';
import 'package:catatin_app/core/ui/theme/theme_fade.dart';
import 'package:catatin_app/features/notifications/domain/reminder_plan.dart';
import 'package:catatin_app/features/notifications/ui/reminder_sync.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/fake_notification_scheduler.dart';

Reminder reminder(int id, {String title = 'Deadline'}) => Reminder(
  id: id,
  kind: ReminderKind.task,
  at: DateTime(2026, 12, 9, 9),
  title: title,
  body: 'b',
  route: '/tasks',
);

void main() {
  group('cache tema', () {
    test('palet dihitung sekali per aksen dan mode', () {
      final a = CatatinColors.from(0xFF0F766E, Brightness.dark);
      expect(CatatinColors.from(0xFF0F766E, Brightness.dark), same(a));
      expect(CatatinColors.from(0xFF0F766E, Brightness.light), isNot(same(a)));
    });

    test('ThemeData dipakai ulang, bukan dibangun di setiap build', () {
      final t = themeFor(0xFF2563EB, Brightness.light);
      expect(themeFor(0xFF2563EB, Brightness.light), same(t));
      expect(themeFor(0xFF2563EB, Brightness.dark).brightness, Brightness.dark);
      expect(t.extension<CatatinColors>(), same(CatatinColors.from(0xFF2563EB, Brightness.light)));
    });
  });

  group('syncReminders', () {
    test('rencana yang isinya sama tidak dijadwalkan ulang', () async {
      final notif = FakeNotificationScheduler();
      syncReminders(notif, null, [reminder(1)], S.id);
      await Future<void>.delayed(Duration.zero);
      expect(notif.plans, hasLength(1));

      // Daftar baru dengan isi sama (mis. setelah tema diganti atau absensi berubah).
      syncReminders(notif, [reminder(1)], [reminder(1)], S.id);
      await Future<void>.delayed(Duration.zero);
      expect(notif.plans, hasLength(1));

      syncReminders(notif, [reminder(1)], [reminder(1, title: 'Deadline baru')], S.id);
      await Future<void>.delayed(Duration.zero);
      expect(notif.plans, hasLength(2));
    });

    test('rencana belum siap (null) diabaikan', () async {
      final notif = FakeNotificationScheduler();
      syncReminders(notif, null, null, S.id);
      await Future<void>.delayed(Duration.zero);
      expect(notif.plans, isEmpty);
    });
  });

  group('ThemeFade', () {
    Future<ValueNotifier<bool>> pump(WidgetTester t) async {
      final dark = ValueNotifier(false);
      await t.pumpWidget(
        ValueListenableBuilder<bool>(
          valueListenable: dark,
          builder: (_, isDark, _) => MaterialApp(
            theme: themeFor(0xFF6C52E7, Brightness.light),
            darkTheme: themeFor(0xFF6C52E7, Brightness.dark),
            themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
            themeAnimationDuration: Duration.zero,
            builder: (_, child) => ThemeFade(child: child!),
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => ThemeFade.run(context, () async => dark.value = !dark.value),
                  child: const Text('ganti'),
                ),
              ),
            ),
          ),
        ),
      );
      return dark;
    }

    testWidgets('tema baru langsung diterapkan; potret lama memudar lalu dibuang', (t) async {
      final dark = await pump(t);
      await t.tap(find.text('ganti'));
      // Tunggu frame berjalan selesai (lalu potret diambil dan tema diganti).
      for (var i = 0; i < 5 && !dark.value; i++) {
        await t.pump();
      }
      expect(dark.value, isTrue);
      await t.pump(); // tema baru + potret lama di atasnya
      final el = t.element(find.text('ganti'));
      final chain = <String>[];
      el.visitAncestorElements((e) { if (e.widget is Theme || e.widget.runtimeType.toString().contains('Theme')) chain.add('${e.widget.runtimeType}:${e.widget is Theme ? (e.widget as Theme).data.brightness : ''}'); return true; });
      // ignore: avoid_print
      print('DBG ${find.text('ganti').evaluate().length} $chain');
      expect(Theme.of(t.element(find.byType(Scaffold))).brightness, Brightness.dark);
      // Tombol juga langsung memakai tema baru (tanpa lerp tema per tombol).
      expect(Theme.of(t.element(find.text('ganti'))).brightness, Brightness.dark);
      expect(find.byType(RawImage), findsOneWidget);

      await t.pump(ThemeFade.duration ~/ 2);
      expect(find.byType(RawImage), findsOneWidget);
      await t.pumpAndSettle();
      expect(find.byType(RawImage), findsNothing);
    });

    testWidgets('tanpa animasi (aksesibilitas) tema diganti tanpa potret', (t) async {
      t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final dark = await pump(t);
      await t.tap(find.text('ganti'));
      await t.pump();
      expect(dark.value, isTrue);
      expect(find.byType(RawImage), findsNothing);
    });

    testWidgets('tanpa ThemeFade di atasnya, perubahan tetap dijalankan', (t) async {
      var ran = false;
      await t.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => ThemeFade.run(context, () async => ran = true),
              child: const Text('x'),
            ),
          ),
        ),
      );
      await t.tap(find.text('x'));
      await t.pump();
      expect(ran, isTrue);
    });
  });
}

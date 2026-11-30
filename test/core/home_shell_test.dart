import 'package:catatin_app/core/riverpod.dart';
import 'package:catatin_app/core/router/app_router.dart';
import 'package:catatin_app/core/ui/floating_nav_bar.dart';
import 'package:catatin_app/core/ui/theme/app_theme.dart';
import 'package:catatin_app/features/auth/domain/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/fake_auth_repository.dart';
import 'router_test_overrides.dart';

void main() {
  late GoRouter router;

  Future<void> pump(WidgetTester t) async {
    await initializeDateFormatting('id_ID');
    final container = ProviderContainer(
      retry: noRetry,
      overrides: [
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(
            initial: const AppUser(id: 'u1', email: 'a@b.c'),
          ),
        ),
        ...routerTestOverrides(),
      ],
    );
    addTearDown(container.dispose);
    router = container.read(routerProvider);
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('menampilkan 5 tab berurutan', (t) async {
    await pump(t);
    final labels = t.widgetList<NavTab>(find.byType(NavTab)).map((n) => n.label).toList();
    expect(labels, ['Tugas', 'Kalender', 'Flashcard', 'Notes', 'Profil']);
  });

  testWidgets('tab awal setelah login adalah Tugas', (t) async {
    await pump(t);
    expect(t.widget<NavTab>(find.byKey(const ValueKey('nav-Tugas'))).selected, isTrue);
  });

  testWidgets('tap Kalender pindah ke /calendar', (t) async {
    await pump(t);
    await t.tap(find.byKey(const ValueKey('nav-Kalender')));
    await t.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.uri.path, '/calendar');
    expect(t.widget<NavTab>(find.byKey(const ValueKey('nav-Kalender'))).selected, isTrue);
    expect(t.widget<NavTab>(find.byKey(const ValueKey('nav-Tugas'))).selected, isFalse);
  });

  testWidgets('nav tidak overflow di 320dp dengan teks 1.3x', (t) async {
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    for (var i = 0; i < navItems.length; i++) {
      await t.pumpWidget(
        MaterialApp(
          theme: buildTheme(),
          home: MediaQuery(
            data: const MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(1.3)),
            child: Scaffold(
              bottomNavigationBar: FloatingNavBar(currentIndex: i, onSelect: (_) {}),
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull, reason: 'tab aktif $i');
    }
  });
}

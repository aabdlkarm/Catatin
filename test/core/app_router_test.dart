import 'package:catatin_app/core/riverpod.dart';
import 'package:catatin_app/core/router/app_router.dart';
import 'package:catatin_app/features/auth/domain/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/fake_auth_repository.dart';
import 'router_test_overrides.dart';

void main() {
  late FakeAuthRepository fake;
  late GoRouter router;

  Future<void> pump(WidgetTester t) async {
    await initializeDateFormatting('id_ID');
    final container = ProviderContainer(
      retry: noRetry,
      overrides: [authRepositoryProvider.overrideWithValue(fake), ...routerTestOverrides()],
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

  String path() => router.routerDelegate.currentConfiguration.uri.path;

  testWidgets('belum login diarahkan ke /login', (t) async {
    fake = FakeAuthRepository();
    await pump(t);
    expect(path(), '/login');
    expect(find.text('Mulai'), findsOneWidget);
  });

  testWidgets('setelah login diarahkan ke /tasks', (t) async {
    fake = FakeAuthRepository();
    await pump(t);
    fake.emit(const AppUser(id: 'u1', email: 'a@b.c'));
    await t.pumpAndSettle();
    expect(path(), '/tasks');
  });

  testWidgets('sesi tersimpan langsung ke /tasks', (t) async {
    fake = FakeAuthRepository(
      initial: const AppUser(id: 'u1', email: 'a@b.c'),
    );
    await pump(t);
    expect(path(), '/tasks');
  });

  testWidgets('signOut kembali ke /login', (t) async {
    fake = FakeAuthRepository(
      initial: const AppUser(id: 'u1', email: 'a@b.c'),
    );
    await pump(t);
    await fake.signOut();
    await t.pumpAndSettle();
    expect(path(), '/login');
  });

  testWidgets('belum login tidak bisa membuka /notes', (t) async {
    fake = FakeAuthRepository();
    await pump(t);
    router.go('/notes');
    await t.pumpAndSettle();
    expect(path(), '/login');
  });
}

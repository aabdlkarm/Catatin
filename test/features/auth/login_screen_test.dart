import 'dart:async';

import 'package:catatin_app/features/auth/domain/auth_repository.dart';
import 'package:catatin_app/features/auth/ui/login_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/fake_auth_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeAuthRepository fake;

  setUp(() => fake = FakeAuthRepository());

  Future<void> pump(WidgetTester t) =>
      pumpApp(t, const LoginScreen(), overrides: [authRepositoryProvider.overrideWithValue(fake)]);

  testWidgets('menampilkan nama app dan tombol masuk', (t) async {
    await pump(t);
    expect(find.text('Catatin'), findsOneWidget);
    expect(find.text('Mulai'), findsOneWidget);
  });

  testWidgets('tap tombol langsung masuk (sesi lokal)', (t) async {
    await pump(t);
    await t.tap(find.text('Mulai'));
    await t.pumpAndSettle();
    expect(fake.signInCalls, 1);
  });

  testWidgets('gagal menyimpan sesi menampilkan pesan dan tombol aktif lagi', (t) async {
    fake.nextError = Exception('network');
    await pump(t);
    await t.tap(find.text('Mulai'));
    await t.pumpAndSettle();
    expect(find.text('Gagal masuk. Coba lagi.'), findsOneWidget);
    await t.tap(find.text('Mulai'));
    await t.pumpAndSettle();
    expect(fake.signInCalls, 2);
  });

  testWidgets('selama loading tombol disabled dan ada indikator', (t) async {
    fake.gate = Completer<void>();
    await pump(t);
    await t.tap(find.text('Mulai'));
    await t.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Memproses…'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('start-button')));
    await t.pump();
    expect(fake.signInCalls, 1);
    fake.gate!.complete();
    await t.pumpAndSettle();
  });

  testWidgets('hero menampilkan logo Catatin', (t) async {
    await pump(t);
    expect(find.byKey(const ValueKey('app-logo')), findsOneWidget);
    expect(find.text('Catatin'), findsOneWidget);
  });

  testWidgets('layar pendek tidak overflow', (t) async {
    t.view.physicalSize = const Size(320, 560);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await pump(t);
    expect(t.takeException(), isNull);
    await t.scrollUntilVisible(find.text('Mulai'), 100);
    expect(find.text('Mulai'), findsOneWidget);
  });
}

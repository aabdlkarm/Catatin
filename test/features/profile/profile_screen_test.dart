import 'dart:typed_data';

import 'package:catatin_app/features/auth/domain/auth_repository.dart';
import 'package:catatin_app/features/profile/domain/profile.dart';
import 'package:catatin_app/features/profile/domain/profile_repository.dart';
import 'package:catatin_app/features/profile/ui/profile_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/fake_auth_repository.dart';
import '../../fakes/fake_profile_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeProfileRepository fake;
  late FakeAuthRepository auth;

  Future<void> pump(WidgetTester t, {Uint8List? picked}) async {
    await pumpApp(
      t,
      const ProfileScreen(),
      overrides: [
        profileRepositoryProvider.overrideWithValue(fake),
        authRepositoryProvider.overrideWithValue(auth),
        imagePickerProvider.overrideWithValue(() async => picked),
      ],
    );
    await t.pumpAndSettle();
  }

  setUp(() {
    fake = FakeProfileRepository();
    auth = FakeAuthRepository(
      initial: const AppUser(id: 'u1', email: 'budi@gmail.com'),
    );
  });

  testWidgets('menampilkan nama dan inisial tanpa email', (t) async {
    await pump(t);
    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.text('budi@gmail.com'), findsNothing);
    expect(find.text('BS'), findsOneWidget);
  });

  testWidgets('tidak ada field yang bisa diedit langsung', (t) async {
    await pump(t);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('ubah nama ter-trim', (t) async {
    await pump(t);
    await t.tap(find.byTooltip('Ubah nama'));
    await t.pumpAndSettle();
    expect(find.text('Ubah nama'), findsOneWidget);
    expect(find.byType(BottomSheet), findsOneWidget);
    await t.enterText(find.byType(TextFormField), '  Budi  ');
    await t.tap(find.text('Simpan'));
    await t.pumpAndSettle();
    expect(fake.updatedName, 'Budi');
    expect(find.text('Budi'), findsOneWidget);
  });

  testWidgets('nama kosong ditolak', (t) async {
    await pump(t);
    await t.tap(find.byTooltip('Ubah nama'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField), '   ');
    await t.tap(find.text('Simpan'));
    await t.pumpAndSettle();
    expect(find.text('Wajib diisi'), findsOneWidget);
    expect(fake.updatedName, isNull);
  });

  testWidgets('ganti foto mengunggah bytes', (t) async {
    await pump(t, picked: Uint8List.fromList([1, 2, 3]));
    await t.tap(find.byTooltip('Ganti foto'));
    await t.pumpAndSettle();
    expect(fake.uploaded.single, [1, 2, 3]);
  });

  testWidgets('picker dibatalkan tidak upload dan tidak ada SnackBar', (t) async {
    await pump(t);
    await t.tap(find.byTooltip('Ganti foto'));
    await t.pumpAndSettle();
    expect(fake.uploaded, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('upload gagal menampilkan SnackBar', (t) async {
    fake.failWrite = true;
    await pump(t, picked: Uint8List.fromList([1]));
    await t.tap(find.byTooltip('Ganti foto'));
    await t.pumpAndSettle();
    expect(find.text('Gagal menyimpan. Coba lagi.'), findsOneWidget);
  });

  testWidgets('Keluar dengan konfirmasi', (t) async {
    await pump(t);
    // Tombol Keluar ada di bawah menu pengaturan; gulir dulu.
    await t.scrollUntilVisible(find.text('Keluar'), 200);
    await t.tap(find.text('Keluar'));
    await t.pumpAndSettle();
    expect(find.text('Keluar dari Catatin?'), findsOneWidget);
    expect(find.text('Datamu tetap tersimpan di perangkat ini. Tekan Mulai untuk masuk lagi.'), findsOneWidget);
    expect(auth.signOutCalls, 0);
    await t.tap(find.text('Keluar').last);
    await t.pumpAndSettle();
    expect(auth.signOutCalls, 1);
  });

  testWidgets('Keluar gagal menampilkan pesan', (t) async {
    auth.failSignOut = true;
    await pump(t);
    // Tombol Keluar ada di bawah menu pengaturan; gulir dulu.
    await t.scrollUntilVisible(find.text('Keluar'), 200);
    await t.tap(find.text('Keluar'));
    await t.pumpAndSettle();
    await t.tap(find.text('Keluar').last);
    await t.pumpAndSettle();
    expect(find.text('Gagal keluar. Coba lagi.'), findsOneWidget);
  });

  testWidgets('hero menampilkan inisial bila tanpa foto', (t) async {
    await pump(t);
    expect(find.text('BS'), findsOneWidget);
    expect(find.byTooltip('Ganti foto'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
  });

  testWidgets('Keluar dibatalkan tidak memanggil signOut', (t) async {
    await pump(t);
    // Tombol Keluar ada di bawah menu pengaturan; gulir dulu.
    await t.scrollUntilVisible(find.text('Keluar'), 200);
    await t.tap(find.text('Keluar'));
    await t.pumpAndSettle();
    await t.tap(find.text('Batal'));
    await t.pumpAndSettle();
    expect(auth.signOutCalls, 0);
  });

  testWidgets('nama 100 karakter di hero tanpa overflow', (t) async {
    fake.profile = Profile(id: 'u1', fullName: ('Budi Santoso Wijaya ' * 5).substring(0, 100), email: 'budi@gmail.com');
    await pump(t);
    expect(t.takeException(), isNull);
  });
}

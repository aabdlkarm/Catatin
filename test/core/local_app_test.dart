import 'dart:io';

import 'package:catatin_app/app.dart';
import 'package:catatin_app/core/riverpod.dart';
import 'package:catatin_app/core/storage/local_store.dart';
import 'package:catatin_app/features/auth/data/local_auth_repository.dart';
import 'package:catatin_app/features/auth/domain/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

/// Aplikasi utuh dengan penyimpanan lokal asli (bukan fake) di folder sementara.
void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('catatin_app_'));
  tearDown(() => dir.deleteSync(recursive: true));

  // IO file asli hanya berjalan di runAsync; spinner membuat pumpAndSettle tak pernah tenang.
  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 10; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> start(WidgetTester t) async {
    await initializeDateFormatting('id_ID');
    final store = LocalStore(dir);
    final auth = (await t.runAsync(() => LocalAuthRepository.open(store)))!;
    await t.pumpWidget(
      ProviderScope(
        retry: noRetry,
        overrides: [localStoreProvider.overrideWithValue(store), authRepositoryProvider.overrideWithValue(auth)],
        child: const CatatinApp(),
      ),
    );
    await settle(t);
  }

  testWidgets('masuk lokal, tambah tugas, data tetap ada setelah dibuka ulang', (t) async {
    await start(t);
    expect(find.text('Mulai'), findsOneWidget);

    await t.tap(find.text('Mulai'));
    await settle(t);
    expect(find.text('Pengguna Catatin 👋'), findsOneWidget);
    expect(find.text('Belum ada tugas. Tekan + untuk menambah.'), findsOneWidget);

    await t.tap(find.byTooltip('Tambah tugas'));
    await settle(t);
    await t.enterText(find.widgetWithText(TextFormField, 'Judul *'), 'Kuis Bab 3');
    await t.tap(find.text('Simpan'));
    await settle(t);
    expect(find.text('Kuis Bab 3'), findsOneWidget);
    expect(File('${dir.path}/tasks.json').readAsStringSync(), contains('Kuis Bab 3'));

    // "Buka ulang": aplikasi baru di folder yang sama langsung masuk dan memuat tugas.
    await t.pumpWidget(const SizedBox());
    await start(t);
    expect(find.text('Mulai'), findsNothing);
    expect(find.text('Kuis Bab 3'), findsOneWidget);
  });
}

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'core/riverpod.dart';
import 'core/storage/local_store.dart';
import 'features/auth/data/local_auth_repository.dart';
import 'features/auth/domain/auth_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Semua data disimpan lokal di folder dokumen aplikasi (tanpa server).
  final docs = await getApplicationDocumentsDirectory();
  final store = LocalStore(Directory('${docs.path}/catatin'));
  final auth = await LocalAuthRepository.open(store);
  await initializeDateFormatting('id_ID');
  runApp(
    ProviderScope(
      retry: noRetry,
      overrides: [localStoreProvider.overrideWithValue(store), authRepositoryProvider.overrideWithValue(auth)],
      child: const CatatinApp(),
    ),
  );
}

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'core/l10n/strings.dart';
import 'core/riverpod.dart';
import 'core/storage/local_store.dart';
import 'core/storage/schema.dart';
import 'features/auth/data/local_auth_repository.dart';
import 'features/auth/domain/auth_repository.dart';
import 'features/notifications/data/local_notification_scheduler.dart';
import 'features/notifications/domain/notification_scheduler.dart';
import 'features/settings/data/local_settings_repository.dart';
import 'features/settings/domain/settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Semua data disimpan lokal di folder dokumen aplikasi (tanpa server).
  final docs = await getApplicationDocumentsDirectory();
  final store = LocalStore(Directory('${docs.path}/catatin'));
  // Bawa data lama ke versi skema terbaru sebelum ada yang membacanya.
  await migrateStore(store);
  final auth = await LocalAuthRepository.open(store);
  // Bahasa harus diketahui sebelum frame pertama.
  final settings = await LocalSettingsRepository(store).load();
  S.current = S.of(settings.language);
  for (final l in AppLanguage.values) {
    await initializeDateFormatting(l.dateLocale);
  }
  final notifications = await LocalNotificationScheduler.create();
  runApp(
    ProviderScope(
      retry: noRetry,
      overrides: [
        localStoreProvider.overrideWithValue(store),
        authRepositoryProvider.overrideWithValue(auth),
        initialSettingsProvider.overrideWithValue(settings),
        notificationSchedulerProvider.overrideWithValue(notifications),
      ],
      child: const CatatinApp(),
    ),
  );
}

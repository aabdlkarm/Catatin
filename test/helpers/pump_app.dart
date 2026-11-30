import 'package:catatin_app/core/riverpod.dart';
import 'package:catatin_app/core/ui/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

Future<void> pumpApp(WidgetTester t, Widget child, {List<Override> overrides = const []}) async {
  await initializeDateFormatting('id_ID');
  await t.pumpWidget(
    ProviderScope(
      overrides: overrides,
      retry: noRetry,
      child: MaterialApp(theme: buildTheme(), home: child),
    ),
  );
}

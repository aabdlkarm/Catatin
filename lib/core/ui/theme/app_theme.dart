import 'package:material_ui/material_ui.dart';

import 'catatin_colors.dart';

const _fontFamily = 'PlusJakartaSans';

TextStyle _style(double size, double lineHeight, FontWeight weight, Color color, {double? letterSpacing}) => TextStyle(
  fontFamily: _fontFamily,
  fontSize: size,
  height: lineHeight / size,
  fontWeight: weight,
  letterSpacing: letterSpacing,
  color: color,
);

ThemeData buildTheme() {
  const c = CatatinColors.light;

  final colorScheme = ColorScheme.fromSeed(seedColor: c.primary).copyWith(
    primary: c.primary,
    onPrimary: c.onPrimary,
    secondary: c.blue,
    onSecondary: c.onPrimary,
    error: c.red,
    onError: c.onPrimary,
    surface: c.card,
    onSurface: c.textPrimary,
    onSurfaceVariant: c.textSecondary,
    outline: c.border,
    outlineVariant: c.border,
    primaryContainer: c.primarySoft,
    onPrimaryContainer: c.primaryStrong,
  );

  // PRD §3.3.
  final textTheme = TextTheme(
    headlineSmall: _style(24, 32, FontWeight.w700, c.textPrimary),
    titleLarge: _style(18, 24, FontWeight.w700, c.textPrimary),
    titleMedium: _style(16, 22, FontWeight.w600, c.textPrimary),
    bodyMedium: _style(14, 21, FontWeight.w400, c.textPrimary),
    labelLarge: _style(14, 20, FontWeight.w600, c.textPrimary),
    bodySmall: _style(12, 16, FontWeight.w500, c.textSecondary),
    labelSmall: _style(11, 14, FontWeight.w600, c.textSecondary, letterSpacing: 0.5),
  );

  OutlineInputBorder fieldBorder(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color, width: width),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: c.page,
    fontFamily: _fontFamily,
    textTheme: textTheme,
    extensions: const [CatatinColors.light],
    appBarTheme: AppBarTheme(
      backgroundColor: c.page,
      surfaceTintColor: Colors.transparent,
      foregroundColor: c.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: textTheme.titleLarge,
    ),
    // CMP-5.
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.card,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      labelStyle: textTheme.bodySmall,
      hintStyle: textTheme.bodyMedium!.copyWith(color: c.textSecondary),
      errorStyle: textTheme.bodySmall!.copyWith(color: c.red),
      border: fieldBorder(c.border, 1),
      enabledBorder: fieldBorder(c.border, 1),
      disabledBorder: fieldBorder(c.border, 1),
      focusedBorder: fieldBorder(c.primary, 1.5),
      errorBorder: fieldBorder(c.red, 1.5),
      focusedErrorBorder: fieldBorder(c.red, 1.5),
    ),
    // CMP-14.
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide.none,
      showCheckmark: false,
      backgroundColor: c.primarySoft,
      selectedColor: c.primary,
      labelStyle: textTheme.labelLarge!.copyWith(color: c.primaryStrong),
      secondaryLabelStyle: textTheme.labelLarge!.copyWith(color: c.onPrimary),
    ),
    // CMP-12.
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.textPrimary,
      actionTextColor: c.primarySoft,
      contentTextStyle: textTheme.bodyMedium!.copyWith(color: c.onPrimary),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

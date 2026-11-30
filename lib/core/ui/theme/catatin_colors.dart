import 'package:material_ui/material_ui.dart';

/// Token warna desain Catatin (PRD redesign §3.1).
@immutable
class CatatinColors extends ThemeExtension<CatatinColors> {
  const CatatinColors({
    required this.page,
    required this.card,
    required this.primary,
    required this.primaryStrong,
    required this.primarySoft,
    required this.ink,
    required this.textPrimary,
    required this.textSecondary,
    required this.onPrimary,
    required this.blue,
    required this.red,
    required this.redSoft,
    required this.pink,
    required this.yellow,
    required this.border,
    required this.primaryGradient,
    required this.blueGradient,
    required this.cardShadow,
    required this.floatingShadow,
    required this.pillOverlay,
  });

  final Color page;
  final Color card;
  final Color primary;
  final Color primaryStrong;
  final Color primarySoft;
  final Color ink;
  final Color textPrimary;
  final Color textSecondary;
  final Color onPrimary;
  final Color blue;
  final Color red;
  final Color redSoft;
  final Color pink;
  final Color yellow;
  final Color border;
  final LinearGradient primaryGradient;
  final LinearGradient blueGradient;
  final BoxShadow cardShadow;
  final BoxShadow floatingShadow;
  final Color pillOverlay;

  static const light = CatatinColors(
    page: Color(0xFFF7F5FF),
    card: Color(0xFFFFFFFF),
    primary: Color(0xFF6C52E7),
    primaryStrong: Color(0xFF5B3FD9),
    primarySoft: Color(0xFFECE8FF),
    ink: Color(0xFF00005A),
    textPrimary: Color(0xFF1C1A33),
    textSecondary: Color(0xFF6F6C8F),
    onPrimary: Color(0xFFFFFFFF),
    blue: Color(0xFF2D6DD1),
    red: Color(0xFFC93432),
    redSoft: Color(0xFFFBE6E6),
    pink: Color(0xFFE252CB),
    yellow: Color(0xFFF0A92B),
    border: Color(0xFFE7E4F5),
    // 135°: kiri-atas → kanan-bawah.
    primaryGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF6A5AE8), Color(0xFF6C52E7), Color(0xFF694AE5)],
    ),
    blueGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF2F73D6), Color(0xFF2A62C0)],
    ),
    cardShadow: BoxShadow(color: Color(0x1F6C52E7), offset: Offset(0, 8), blurRadius: 24),
    floatingShadow: BoxShadow(color: Color(0x596C52E7), offset: Offset(0, 10), blurRadius: 20),
    pillOverlay: Color(0x5900005A),
  );

  @override
  CatatinColors copyWith({
    Color? page,
    Color? card,
    Color? primary,
    Color? primaryStrong,
    Color? primarySoft,
    Color? ink,
    Color? textPrimary,
    Color? textSecondary,
    Color? onPrimary,
    Color? blue,
    Color? red,
    Color? redSoft,
    Color? pink,
    Color? yellow,
    Color? border,
    LinearGradient? primaryGradient,
    LinearGradient? blueGradient,
    BoxShadow? cardShadow,
    BoxShadow? floatingShadow,
    Color? pillOverlay,
  }) => CatatinColors(
    page: page ?? this.page,
    card: card ?? this.card,
    primary: primary ?? this.primary,
    primaryStrong: primaryStrong ?? this.primaryStrong,
    primarySoft: primarySoft ?? this.primarySoft,
    ink: ink ?? this.ink,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    onPrimary: onPrimary ?? this.onPrimary,
    blue: blue ?? this.blue,
    red: red ?? this.red,
    redSoft: redSoft ?? this.redSoft,
    pink: pink ?? this.pink,
    yellow: yellow ?? this.yellow,
    border: border ?? this.border,
    primaryGradient: primaryGradient ?? this.primaryGradient,
    blueGradient: blueGradient ?? this.blueGradient,
    cardShadow: cardShadow ?? this.cardShadow,
    floatingShadow: floatingShadow ?? this.floatingShadow,
    pillOverlay: pillOverlay ?? this.pillOverlay,
  );

  /// Hanya ada satu tema (terang), jadi tidak ada interpolasi.
  @override
  CatatinColors lerp(ThemeExtension<CatatinColors>? other, double t) => this;
}

extension CatatinContext on BuildContext {
  /// Jatuh ke [CatatinColors.light] bila tema tidak memasang extension
  /// (mis. `MaterialApp` tanpa `buildTheme()`), supaya widget tidak crash.
  CatatinColors get cc => Theme.of(this).extension<CatatinColors>() ?? CatatinColors.light;
}

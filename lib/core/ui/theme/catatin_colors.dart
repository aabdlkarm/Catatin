import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Token warna desain Catatin (PRD redesign §3.1).
@immutable
class CatatinColors extends ThemeExtension<CatatinColors> {
  const CatatinColors({
    this.brightness = Brightness.light,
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

  final Brightness brightness;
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

  bool get isDark => brightness == Brightness.dark;

  static final _cache = <(int, Brightness), CatatinColors>{};

  /// Palet dari warna aksen [seed] (ARGB) dan mode terang/gelap.
  /// Aksen ungu bawaan + terang = persis [light] (token Figma).
  ///
  /// Hasilnya di-cache: perhitungan kontras WCAG di [_compute] berulang-ulang
  /// dan palet dipanggil di build (akar aplikasi, pratinjau aksen).
  /// Kombinasinya terbatas (aksen × 2 mode), jadi cache tidak membengkak.
  factory CatatinColors.from(int seed, Brightness brightness) {
    if (brightness == Brightness.light && seed == light.primary.toARGB32()) return light;
    return _cache.putIfAbsent((seed, brightness), () => _compute(seed, brightness));
  }

  static CatatinColors _compute(int seed, Brightness brightness) {
    final base = HSLColor.fromColor(Color(seed));
    final h = base.hue;
    Color hsl(double s, double l, [double hue = -1]) =>
        HSLColor.fromAHSL(1, hue < 0 ? h : hue, s.clamp(0.0, 1.0), l.clamp(0.0, 1.0)).toColor();
    // Hue hijau/kuning lebih terang di mata: geser lightness sampai kontras
    // terhadap [bg] memenuhi [target] (WCAG).
    Color readable(Color fg, Color bg, double target) {
      var c = HSLColor.fromColor(fg);
      final darken = bg.computeLuminance() > 0.5;
      double ratio(Color a) {
        final la = a.computeLuminance(), lb = bg.computeLuminance();
        return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
      }

      while (ratio(c.toColor()) < target && c.lightness > 0.02 && c.lightness < 0.98) {
        c = c.withLightness((c.lightness + (darken ? -0.01 : 0.01)).clamp(0.0, 1.0));
      }
      return c.toColor();
    }

    LinearGradient gradient(HSLColor c) => LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        c.withLightness((c.lightness + 0.03).clamp(0.0, 1.0)).toColor(),
        c.toColor(),
        c.withLightness((c.lightness - 0.03).clamp(0.0, 1.0)).toColor(),
      ],
    );

    if (brightness == Brightness.light) {
      final primary = base.toColor();
      const card = Color(0xFFFFFFFF);
      final soft = hsl(base.saturation, 0.955);
      return CatatinColors(
        page: hsl(1, 0.98),
        card: card,
        primary: primary,
        primaryStrong: readable(base.withLightness((base.lightness - 0.07).clamp(0.0, 1.0)).toColor(), soft, 4.8),
        primarySoft: soft,
        ink: hsl(1, 0.18),
        textPrimary: hsl(0.32, 0.15),
        textSecondary: readable(hsl(0.14, 0.49), card, 4.8),
        onPrimary: const Color(0xFFFFFFFF),
        blue: light.blue,
        red: light.red,
        redSoft: light.redSoft,
        pink: light.pink,
        yellow: light.yellow,
        border: hsl(0.5, 0.927),
        primaryGradient: gradient(base),
        blueGradient: light.blueGradient,
        cardShadow: BoxShadow(color: primary.withAlpha(0x1F), offset: const Offset(0, 8), blurRadius: 24),
        floatingShadow: BoxShadow(color: primary.withAlpha(0x59), offset: const Offset(0, 10), blurRadius: 20),
        pillOverlay: hsl(1, 0.18).withAlpha(0x59),
      );
    }

    // Gelap: aksen sedikit dicerahkan, permukaan gelap bernuansa aksen,
    // `primaryStrong` jadi terang karena dipakai sebagai teks di atas `primarySoft`/`card`.
    final accent = base.withLightness((base.lightness + 0.06).clamp(0.0, 0.62));
    final primary = accent.toColor();
    final card = hsl(0.18, 0.125);
    final soft = hsl(0.32, 0.22);
    return CatatinColors(
      brightness: Brightness.dark,
      page: hsl(0.22, 0.075),
      card: card,
      primary: primary,
      primaryStrong: readable(hsl(0.9, 0.82), soft, 4.8),
      primarySoft: soft,
      ink: hsl(0.7, 0.3),
      textPrimary: hsl(0.25, 0.94),
      textSecondary: readable(hsl(0.12, 0.7), card, 4.8),
      onPrimary: const Color(0xFFFFFFFF),
      blue: const Color(0xFF4A86E8),
      red: const Color(0xFFE5534F),
      redSoft: const Color(0xFF3B2026),
      pink: const Color(0xFFE765D2),
      yellow: light.yellow,
      border: hsl(0.16, 0.22),
      primaryGradient: gradient(accent),
      blueGradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF3A7DE0), Color(0xFF2F6BCB)],
      ),
      cardShadow: const BoxShadow(color: Color(0x40000000), offset: Offset(0, 8), blurRadius: 24),
      floatingShadow: BoxShadow(color: primary.withAlpha(0x40), offset: const Offset(0, 10), blurRadius: 20),
      pillOverlay: const Color(0x40000000),
    );
  }

  @override
  CatatinColors copyWith({
    Brightness? brightness,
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
    brightness: brightness ?? this.brightness,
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

  /// Transisi halus saat pengguna mengganti aksen/mode.
  @override
  CatatinColors lerp(ThemeExtension<CatatinColors>? other, double t) {
    if (other is! CatatinColors) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return CatatinColors(
      brightness: t < 0.5 ? brightness : other.brightness,
      page: c(page, other.page),
      card: c(card, other.card),
      primary: c(primary, other.primary),
      primaryStrong: c(primaryStrong, other.primaryStrong),
      primarySoft: c(primarySoft, other.primarySoft),
      ink: c(ink, other.ink),
      textPrimary: c(textPrimary, other.textPrimary),
      textSecondary: c(textSecondary, other.textSecondary),
      onPrimary: c(onPrimary, other.onPrimary),
      blue: c(blue, other.blue),
      red: c(red, other.red),
      redSoft: c(redSoft, other.redSoft),
      pink: c(pink, other.pink),
      yellow: c(yellow, other.yellow),
      border: c(border, other.border),
      primaryGradient: LinearGradient.lerp(primaryGradient, other.primaryGradient, t)!,
      blueGradient: LinearGradient.lerp(blueGradient, other.blueGradient, t)!,
      cardShadow: BoxShadow.lerp(cardShadow, other.cardShadow, t)!,
      floatingShadow: BoxShadow.lerp(floatingShadow, other.floatingShadow, t)!,
      pillOverlay: c(pillOverlay, other.pillOverlay),
    );
  }
}

/// Rasio kontras WCAG antara dua warna.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// Warna latar untuk ikon putih: [color] digelapkan seperlunya sampai ikon
/// putih mencapai kontras [minContrast] (WCAG untuk ikon/grafik = 3:1).
/// Warna yang sudah cukup gelap dikembalikan apa adanya.
Color backgroundForWhite(Color color, {double minContrast = 3}) {
  const white = Color(0xFFFFFFFF);
  var c = HSLColor.fromColor(color);
  while (contrastRatio(c.toColor(), white) < minContrast && c.lightness > 0.02) {
    c = c.withLightness((c.lightness - 0.01).clamp(0.0, 1.0));
  }
  return c.toColor().withValues(alpha: color.a);
}

extension CatatinContext on BuildContext {
  /// Jatuh ke [CatatinColors.light] bila tema tidak memasang extension
  /// (mis. `MaterialApp` tanpa `buildTheme()`), supaya widget tidak crash.
  CatatinColors get cc => Theme.of(this).extension<CatatinColors>() ?? CatatinColors.light;
}

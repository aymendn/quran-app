import 'package:flutter/material.dart';

extension ColorExt on ColorScheme {
  bool get isLight => brightness == Brightness.light;
  bool get isDark => brightness == Brightness.dark;
}

/// Everything is black, white and gray, so the Quran page stands out. The brand
/// green is only for the logo, and [primary] and [accent] below.
class AppColors {
  const AppColors({
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.logo,
    required this.surface,
    required this.surfaceContainer,
    required this.textPrimary,
    required this.textSecondary,
    required this.label,
    required this.stroke,
    required this.strokeDarker,
    required this.error,
    required this.menu,
    required this.quranPageBackground,
  });

  /// The two brand colors, used by the logo and the app icon.
  static const emerald = Color(0xFF0D3D32);
  static const ivory = Color(0xFFF2ECD9);

  static const light = AppColors(
    primary: emerald,
    onPrimary: Color(0xFFFFFFFF),
    accent: emerald,
    logo: emerald,
    surface: Color(0xFFFFFFFF),
    surfaceContainer: Color(0xFFF4F4F4),
    textPrimary: Color(0xFF161616),
    textSecondary: Color(0xFF595959),
    label: Color(0xFF6E6E6E),
    stroke: Color(0xFFE8E8E8),
    strokeDarker: Color(0xFFCFCFCF),
    error: Color(0xFFC0362C),
    menu: Color(0xFFFFFFFF),
    quranPageBackground: Color(0xFFFFFFFF),
  );

  static const dark = AppColors(
    primary: Color(0xFFEDEDED),
    onPrimary: Color(0xFF111111),
    // Emerald is too dark to see on black
    accent: Color(0xFF7DB8A2),
    logo: ivory,
    surface: Color(0xFF0E0E0E),
    surfaceContainer: Color(0xFF1C1C1C),
    textPrimary: Color(0xFFEDEDED),
    textSecondary: Color(0xFFA6A6A6),
    label: Color(0xFF8F8F8F),
    stroke: Color(0xFF262626),
    strokeDarker: Color(0xFF3D3D3D),
    error: Color(0xFFF2857B),
    menu: Color(0xFF1A1A1A),
    quranPageBackground: Color(0xFF000000),
  );

  /// The main button of a screen.
  final Color primary;
  final Color onPrimary;

  /// Progress bars, and the mark of what is selected or installed.
  final Color accent;
  final Color logo;
  final Color surface;
  final Color surfaceContainer;
  final Color textPrimary;
  final Color textSecondary;
  final Color label;
  final Color stroke;
  final Color strokeDarker;
  final Color error;

  /// The bars over the Quran page.
  final Color menu;
  final Color quranPageBackground;
}

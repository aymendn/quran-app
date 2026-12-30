import 'package:flutter/material.dart';

extension ColorExt on ColorScheme {
  bool get isLight => brightness == Brightness.light;
  bool get isDark => brightness == Brightness.dark;
}

/// A color the user can pick, in a shade for each background.
class AccentColors {
  const AccentColors({required this.light, required this.dark});

  factory AccentColors.fromSeed(Color seed) => AccentColors(
        light: ColorScheme.fromSeed(seedColor: seed).primary,
        dark: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ).primary,
      );

  static const emerald = AccentColors(
    light: AppColors.emerald,
    // Emerald is too dark to see on black
    dark: Color(0xFF7DB8A2),
  );
  static const blue = AccentColors(
    light: Color(0xFF1D5FC4),
    dark: Color(0xFF8AB4F8),
  );
  static const orange = AccentColors(
    light: Color(0xFFC2540A),
    dark: Color(0xFFF5A262),
  );
  static const monochrome = AccentColors(
    light: Color(0xFF161616),
    dark: Color(0xFFEDEDED),
  );

  final Color light;
  final Color dark;

  @override
  bool operator ==(Object other) =>
      other is AccentColors && other.light == light && other.dark == dark;

  @override
  int get hashCode => Object.hash(light, dark);
}

/// Everything is black, white and gray, so the Quran page stands out. The color
/// the user picked is only for [primary] and [accent] below, and the brand green
/// for the logo.
///
/// It is part of the theme, so changes are animated.
class AppColors extends ThemeExtension<AppColors> {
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
    required this.overlay,
    required this.onOverlay,
    required this.quranPageBackground,
    required this.quranPageAccent,
    this.invertsQuranPage = false,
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
    overlay: Color(0xFA101010),
    onOverlay: Color(0xFFFFFFFF),
    quranPageBackground: Color(0xFFFFFFFF),
    quranPageAccent: emerald,
  );

  /// Like paper, easy on the eyes.
  static const sepia = AppColors(
    primary: emerald,
    onPrimary: Color(0xFFFFFFFF),
    accent: emerald,
    logo: emerald,
    surface: Color(0xFFFAF4E4),
    surfaceContainer: Color(0xFFF0E7D0),
    textPrimary: Color(0xFF2B2318),
    textSecondary: Color(0xFF5E5341),
    label: Color(0xFF6F6350),
    stroke: Color(0xFFE6DCC3),
    strokeDarker: Color(0xFFCFC2A3),
    error: Color(0xFFB3301F),
    menu: Color(0xFFFAF4E4),
    overlay: Color(0xFA1A1510),
    onOverlay: Color(0xFFFFFFFF),
    quranPageBackground: Color(0xFFF8F0DC),
    quranPageAccent: emerald,
  );

  /// [sepia] when it is the least and the most yellow.
  static final _palePaper = sepia.copyWith(
    surface: const Color(0xFFFDFBF5),
    surfaceContainer: const Color(0xFFF5F1E7),
    stroke: const Color(0xFFECE7DB),
    strokeDarker: const Color(0xFFD3CCBC),
    menu: const Color(0xFFFDFBF5),
    quranPageBackground: const Color(0xFFFDFAF2),
  );
  static final _yellowPaper = sepia.copyWith(
    surface: const Color(0xFFF1E0BB),
    surfaceContainer: const Color(0xFFE5D1A5),
    textSecondary: const Color(0xFF4F4533),
    label: const Color(0xFF5C503C),
    stroke: const Color(0xFFD9C498),
    strokeDarker: const Color(0xFFBFA878),
    error: const Color(0xFFA02A1A),
    menu: const Color(0xFFF1E0BB),
    quranPageBackground: const Color(0xFFEFDAAF),
  );

  /// The one that gives [sepia] itself.
  static const defaultWarmth = .5;

  /// [sepia], from almost white at 0 to very yellow at 1.
  factory AppColors.paper(double warmth) => warmth < defaultWarmth
      ? _palePaper.lerp(sepia, warmth / defaultWarmth)
      : sepia.lerp(
          _yellowPaper,
          (warmth - defaultWarmth) / (1 - defaultWarmth),
        );

  /// The main button stays white here, whatever the accent.
  static const dark = AppColors(
    primary: Color(0xFFEDEDED),
    onPrimary: Color(0xFF111111),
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
    overlay: Color(0xFA202020),
    onOverlay: Color(0xFFF2F2F2),
    quranPageBackground: Color(0xFF000000),
    quranPageAccent: Color(0xFF7DB8A2),
    invertsQuranPage: true,
  );

  /// [dark], but the pages stay as they are printed.
  static final darkWhitePages = dark.copyWith(
    quranPageBackground: light.quranPageBackground,
    quranPageAccent: light.quranPageAccent,
    invertsQuranPage: false,
  );

  /// [dark], but far from black, with less contrast.
  static final softDark = dark.copyWith(
    surface: const Color(0xFF222222),
    surfaceContainer: const Color(0xFF2E2E2E),
    textSecondary: const Color(0xFFB3B3B3),
    label: const Color(0xFF9E9E9E),
    stroke: const Color(0xFF383838),
    strokeDarker: const Color(0xFF505050),
    menu: const Color(0xFF2A2A2A),
    overlay: const Color(0xFA303030),
    quranPageBackground: const Color(0xFF222222),
  );

  /// [softDark] around the pages of [AppColors.paper].
  factory AppColors.darkPaper(double warmth) => softDark.copyWith(
        quranPageBackground: AppColors.paper(warmth).quranPageBackground,
        quranPageAccent: sepia.quranPageAccent,
        invertsQuranPage: false,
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

  /// Bottom sheets.
  final Color menu;

  /// What lies over the Quran page. Dark in every theme, to stand out from it.
  final Color overlay;
  final Color onOverlay;

  /// The paper. It also tints the page, which is printed on white.
  final Color quranPageBackground;

  /// [accent] for what is drawn on the page, which may be light in a dark app.
  final Color quranPageAccent;

  /// Whether the page is shown light on dark.
  final bool invertsQuranPage;

  @override
  AppColors copyWith({
    Color? primary,
    Color? accent,
    Color? surface,
    Color? surfaceContainer,
    Color? textSecondary,
    Color? label,
    Color? stroke,
    Color? strokeDarker,
    Color? error,
    Color? menu,
    Color? overlay,
    Color? quranPageBackground,
    Color? quranPageAccent,
    bool? invertsQuranPage,
  }) =>
      AppColors(
        primary: primary ?? this.primary,
        onPrimary: onPrimary,
        accent: accent ?? this.accent,
        logo: logo,
        surface: surface ?? this.surface,
        surfaceContainer: surfaceContainer ?? this.surfaceContainer,
        textPrimary: textPrimary,
        textSecondary: textSecondary ?? this.textSecondary,
        label: label ?? this.label,
        stroke: stroke ?? this.stroke,
        strokeDarker: strokeDarker ?? this.strokeDarker,
        error: error ?? this.error,
        menu: menu ?? this.menu,
        overlay: overlay ?? this.overlay,
        onOverlay: onOverlay,
        quranPageBackground: quranPageBackground ?? this.quranPageBackground,
        quranPageAccent: quranPageAccent ?? this.quranPageAccent,
        invertsQuranPage: invertsQuranPage ?? this.invertsQuranPage,
      );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      accent: mix(accent, other.accent),
      logo: mix(logo, other.logo),
      surface: mix(surface, other.surface),
      surfaceContainer: mix(surfaceContainer, other.surfaceContainer),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      label: mix(label, other.label),
      stroke: mix(stroke, other.stroke),
      strokeDarker: mix(strokeDarker, other.strokeDarker),
      error: mix(error, other.error),
      menu: mix(menu, other.menu),
      overlay: mix(overlay, other.overlay),
      onOverlay: mix(onOverlay, other.onOverlay),
      quranPageBackground: mix(quranPageBackground, other.quranPageBackground),
      quranPageAccent: mix(quranPageAccent, other.quranPageAccent),
      invertsQuranPage: t < .5 ? invertsQuranPage : other.invertsQuranPage,
    );
  }
}

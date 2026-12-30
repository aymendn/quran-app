import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';
import 'package:quran_app/theme/colors.dart';

/// The theme the user can pick, for the app and the Quran page together. The
/// names are saved, so they must not change.
enum AppThemeOption {
  light(Brightness.light),
  sepia(Brightness.light),
  darkSepiaPages(Brightness.dark),
  darkWhitePages(Brightness.dark),
  softDark(Brightness.dark),
  dark(Brightness.dark);

  const AppThemeOption(this.brightness);

  final Brightness brightness;

  /// Whether the pages are yellow, as much as [warmthProvider] says.
  bool get hasYellowPages => this == sepia || this == darkSepiaPages;

  AppColors get colors => colorsWith(warmth: AppColors.defaultWarmth);

  /// [warmth] is for the themes that have [hasYellowPages].
  AppColors colorsWith({required double warmth}) => switch (this) {
        light => AppColors.light,
        sepia => AppColors.paper(warmth),
        darkSepiaPages => AppColors.darkPaper(warmth),
        darkWhitePages => AppColors.darkWhitePages,
        softDark => AppColors.softDark,
        dark => AppColors.dark,
      };
}

final themeProvider = NotifierProvider<ThemeController, AppThemeOption>(
  ThemeController.new,
);

class ThemeController extends Notifier<AppThemeOption> {
  @override
  AppThemeOption build() {
    final name = ref.read(sharedPreferencesProvider).getTheme();
    return AppThemeOption.values.asNameMap()[name] ?? AppThemeOption.light;
  }

  void choose(AppThemeOption option) {
    state = option;
    ref.read(sharedPreferencesProvider).setTheme(option.name);
  }
}

/// How yellow the pages of [AppThemeOption.hasYellowPages] are, from 0 to 1.
final warmthProvider =
    NotifierProvider<WarmthController, double>(WarmthController.new);

class WarmthController extends Notifier<double> {
  @override
  double build() =>
      (ref.read(sharedPreferencesProvider).getWarmth() ??
              AppColors.defaultWarmth)
          .clamp(0.0, 1.0);

  void set(double warmth) {
    state = warmth.clamp(0.0, 1.0);
    ref.read(sharedPreferencesProvider).setWarmth(state);
  }
}

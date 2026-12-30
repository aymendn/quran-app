import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';
import 'package:quran_app/theme/colors.dart';

/// The theme the user can pick, for the app and the Quran page together. The
/// names are saved, so they must not change.
enum AppThemeOption {
  light(Brightness.light),
  sepia(Brightness.light),
  darkWhitePages(Brightness.dark),
  dark(Brightness.dark);

  const AppThemeOption(this.brightness);

  final Brightness brightness;

  AppColors get colors => switch (this) {
        light => AppColors.light,
        sepia => AppColors.sepia,
        darkWhitePages => AppColors.darkWhitePages,
        dark => AppColors.dark,
      };

  /// [colors], with the paper as yellow as the user wants it.
  AppColors colorsWith({required double warmth}) =>
      this == sepia ? AppColors.paper(warmth) : colors;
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

/// How yellow the paper of [AppThemeOption.sepia] is, from 0 to 1.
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

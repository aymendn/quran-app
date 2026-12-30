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

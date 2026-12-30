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
  SharedPreferencesService get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppThemeOption build() {
    final options = AppThemeOption.values.asNameMap();
    if (!ref.watch(isThemeAutoProvider)) {
      return options[_prefs.getTheme()] ?? AppThemeOption.light;
    }
    final isDark = ref.watch(deviceBrightnessProvider) == Brightness.dark;
    return options[_prefs.getThemeFor(isDark: isDark)] ??
        (isDark ? AppThemeOption.dark : AppThemeOption.light);
  }

  /// While it follows the device, this is only for how the device is now.
  void choose(AppThemeOption option) {
    state = option;
    if (ref.read(isThemeAutoProvider)) {
      final isDark = ref.read(deviceBrightnessProvider) == Brightness.dark;
      _prefs.setThemeFor(option.name, isDark: isDark);
    } else {
      _prefs.setTheme(option.name);
    }
  }

  /// Follows the device, or stops at the theme of now.
  void setAuto(bool isAuto) {
    if (isAuto) {
      final isDark = state.brightness == Brightness.dark;
      _prefs.setThemeFor(state.name, isDark: isDark);
    } else {
      _prefs.setTheme(state.name);
    }
    ref.read(isThemeAutoProvider.notifier)._set(isAuto);
  }
}

/// Whether the theme changes when the device gets light or dark. See
/// [ThemeController.setAuto].
final isThemeAutoProvider =
    NotifierProvider<ThemeAutoController, bool>(ThemeAutoController.new);

class ThemeAutoController extends Notifier<bool> {
  @override
  bool build() => ref.read(sharedPreferencesProvider).isThemeAuto();

  void _set(bool isAuto) {
    ref.read(sharedPreferencesProvider).setThemeAuto(isAuto);
    state = isAuto;
  }
}

/// Whether the device is light or dark.
final deviceBrightnessProvider =
    NotifierProvider<DeviceBrightness, Brightness>(DeviceBrightness.new);

class DeviceBrightness extends Notifier<Brightness>
    with WidgetsBindingObserver {
  Brightness get _current =>
      WidgetsBinding.instance.platformDispatcher.platformBrightness;

  @override
  Brightness build() {
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() => WidgetsBinding.instance.removeObserver(this));
    return _current;
  }

  @override
  void didChangePlatformBrightness() => state = _current;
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

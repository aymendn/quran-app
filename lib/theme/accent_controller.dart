import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/debug/logger.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';
import 'package:quran_app/theme/colors.dart';

/// The color the user can pick. It only tints what [AppColors] calls primary
/// and accent; the rest stays black, white and gray.
enum AccentOption {
  emerald(AccentColors.emerald),
  blue(AccentColors.blue),
  orange(AccentColors.orange),
  monochrome(AccentColors.monochrome),

  /// The color of the device: Material You on Android, the accent color on
  /// desktop. See [systemAccentProvider].
  adaptive(null);

  const AccentOption(this.colors);

  final AccentColors? colors;
}

final accentOptionProvider =
    NotifierProvider<AccentController, AccentOption>(AccentController.new);

class AccentController extends Notifier<AccentOption> {
  @override
  AccentOption build() {
    final name = ref.read(sharedPreferencesProvider).getAccent();
    return AccentOption.values.asNameMap()[name] ?? AccentOption.emerald;
  }

  void choose(AccentOption option) {
    state = option;
    ref.read(sharedPreferencesProvider).setAccent(option.name);
  }
}

/// The colors to use now. Falls back to the default if the device has none.
final accentColorsProvider = Provider<AccentColors>((ref) {
  return ref.watch(accentOptionProvider).colors ??
      ref.watch(systemAccentProvider) ??
      AccentColors.emerald;
});

/// The colors of the device, or null where there are none, like on iOS.
final systemAccentProvider =
    NotifierProvider<SystemAccent, AccentColors?>(SystemAccent.new);

class SystemAccent extends Notifier<AccentColors?> {
  @override
  AccentColors? build() {
    // The wallpaper may change while the app is in the background
    final listener = AppLifecycleListener(onResume: load);
    ref.onDispose(listener.dispose);
    return null;
  }

  /// Call once before the first frame, so the colors don't change on screen.
  Future<void> load() async {
    try {
      final palette = await DynamicColorPlugin.getCorePalette();
      if (palette != null) {
        state = AccentColors(
          light: Color(palette.primary.get(40)),
          dark: Color(palette.primary.get(80)),
        );
        return;
      }
      final accent = await DynamicColorPlugin.getAccentColor();
      if (accent != null) state = AccentColors.fromSeed(accent);
    } catch (e, st) {
      logger.error('Could not read the system colors: $e', stackTrace: st);
    }
  }
}

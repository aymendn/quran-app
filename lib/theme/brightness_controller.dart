import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';

/// How bright the app is, compared to the rest of the device.
@immutable
class AppBrightness {
  const AppBrightness({required this.isAuto, required this.level});

  /// Leaves it to the device.
  final bool isAuto;

  /// What the user picked, kept while [isAuto] is on. 1 is as bright as the
  /// device.
  final double level;

  /// Darker, the page and the way back could not be seen.
  static const minLevel = .2;

  /// How much black goes over the app.
  double get dimming => isAuto ? 0 : 1 - level;
}

final appBrightnessProvider =
    NotifierProvider<BrightnessController, AppBrightness>(
  BrightnessController.new,
);

class BrightnessController extends Notifier<AppBrightness> {
  @override
  AppBrightness build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return AppBrightness(
      isAuto: prefs.isBrightnessAuto(),
      level: _clamp(prefs.getBrightness() ?? 1),
    );
  }

  static double _clamp(double level) =>
      level.clamp(AppBrightness.minLevel, 1.0);

  void setAuto({required bool isAuto}) {
    state = AppBrightness(isAuto: isAuto, level: state.level);
    ref.read(sharedPreferencesProvider).setBrightnessAuto(isAuto);
  }

  void setLevel(double level) {
    state = AppBrightness(isAuto: false, level: _clamp(level));
    ref.read(sharedPreferencesProvider)
      ..setBrightnessAuto(false)
      ..setBrightness(state.level);
  }
}

/// Darkens everything in the app, as [appBrightnessProvider] says.
class AppDimmer extends ConsumerWidget {
  const AppDimmer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: ref.watch(appBrightnessProvider).dimming),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 120),
      builder: (_, dimming, child) => DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: dimming),
        ),
        child: child,
      ),
      child: child,
    );
  }
}

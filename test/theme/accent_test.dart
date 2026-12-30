import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';
import 'package:quran_app/theme/accent_controller.dart';
import 'package:quran_app/theme/colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPreferencesService.init();
  });

  ProviderContainer launch() {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    return container;
  }

  test('is remembered', () {
    final container = launch();
    expect(container.read(accentColorsProvider), AccentColors.emerald);

    container.read(accentOptionProvider.notifier).choose(AccentOption.blue);
    expect(container.read(accentColorsProvider), AccentColors.blue);
    expect(launch().read(accentColorsProvider), AccentColors.blue);
  });

  test('adaptive falls back where the device has no colors', () {
    final container = launch();
    container.read(accentOptionProvider.notifier).choose(AccentOption.adaptive);
    expect(container.read(accentColorsProvider), AccentColors.emerald);
  });

  test('every color is readable on its background', () {
    double contrast(Color a, Color b) {
      final [low, high] = [a.computeLuminance(), b.computeLuminance()]..sort();
      return (high + .05) / (low + .05);
    }

    for (final option in AccentOption.values) {
      final colors = option.colors;
      if (colors == null) continue;
      expect(
        contrast(colors.light, AppColors.light.onPrimary),
        greaterThan(4.5),
        reason: option.name,
      );
      expect(
        contrast(colors.dark, AppColors.dark.surface),
        greaterThan(4.5),
        reason: option.name,
      );
    }
  });
}

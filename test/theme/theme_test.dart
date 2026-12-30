import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/common_widgets/page_color_filter.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';
import 'package:quran_app/theme/accent_controller.dart';
import 'package:quran_app/theme/colors.dart';
import 'package:quran_app/theme/theme.dart';
import 'package:quran_app/theme/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> launch([Map<String, Object>? saved]) async {
    if (saved != null) SharedPreferences.setMockInitialValues(saved);
    await SharedPreferencesService.init();
    final container = ProviderContainer();
    addTearDown(container.dispose);
    return container;
  }

  test('is remembered', () async {
    for (final option in AppThemeOption.values) {
      final container = await launch({});
      container.read(themeProvider.notifier).choose(option);
      expect((await launch()).read(themeProvider), option);
    }
  });

  test('keeps the choice made when there was only light and dark', () async {
    for (final (saved, option) in [
      (<String, Object>{}, AppThemeOption.light),
      ({'isDarkMode': false}, AppThemeOption.light),
      ({'isDarkMode': true}, AppThemeOption.dark),
      ({'isDarkMode': true, 'theme': 'sepia'}, AppThemeOption.sepia),
    ]) {
      expect((await launch(saved)).read(themeProvider), option);
    }
  });

  testWidgets('colors the page', (tester) async {
    Future<ColorFilter?> filter(AppThemeOption option) async {
      await tester.pumpWidget(MaterialApp(
        key: ValueKey(option),
        theme: AppTheme.build(option, AccentColors.emerald),
        home: const PageColorFilter(child: SizedBox()),
      ));
      final filtered = find.byType(ColorFiltered);
      return filtered.evaluate().isEmpty
          ? null
          : tester.widget<ColorFiltered>(filtered).colorFilter;
    }

    expect(await filter(AppThemeOption.light), isNull);
    expect(await filter(AppThemeOption.darkWhitePages), isNull);
    expect(
      await filter(AppThemeOption.sepia),
      ColorFilter.mode(
        AppColors.sepia.quranPageBackground,
        BlendMode.modulate,
      ),
    );
    expect(
      await filter(AppThemeOption.darkSepiaPages),
      await filter(AppThemeOption.sepia),
    );
    expect(await filter(AppThemeOption.dark), isNotNull);
    expect(
      await filter(AppThemeOption.softDark),
      isNot(await filter(AppThemeOption.dark)),
    );
  });

  test('text is readable, and marks can be seen on the page', () {
    double contrast(Color a, Color b) {
      final [low, high] = [a.computeLuminance(), b.computeLuminance()]..sort();
      return (high + .05) / (low + .05);
    }

    for (final option in AppThemeOption.values) {
      final colors = option.colors;
      for (final text in [
        colors.textPrimary,
        colors.textSecondary,
        colors.label,
        colors.error,
      ]) {
        expect(
          contrast(text, colors.surface),
          greaterThan(4.5),
          reason: option.name,
        );
      }
      for (final accent in AccentOption.values) {
        if (accent.colors == null) continue;
        final themed =
            AppTheme.build(option, accent.colors!).extension<AppColors>()!;
        expect(
          contrast(themed.quranPageAccent, themed.quranPageBackground),
          greaterThan(3),
          reason: '${option.name} ${accent.name}',
        );
      }
    }
  });
}

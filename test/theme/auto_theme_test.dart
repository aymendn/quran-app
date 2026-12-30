import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/features/settings/presentation/appearance/theme_mode_tile.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';
import 'package:quran_app/theme/colors.dart';
import 'package:quran_app/theme/theme.dart';
import 'package:quran_app/theme/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ProviderContainer container;

  setUpAll(() async {
    for (final locale in AppLocale.values) {
      await LocaleSettings.setLocale(locale);
    }
  });

  Future<void> start(Map<String, Object> saved) async {
    SharedPreferences.setMockInitialValues(saved);
    await SharedPreferencesService.init();
    container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(themeProvider, (_, _) {});
  }

  AppThemeOption theme() => container.read(themeProvider);
  void setAuto(bool isAuto) =>
      container.read(themeProvider.notifier).setAuto(isAuto);
  void choose(AppThemeOption option) =>
      container.read(themeProvider.notifier).choose(option);

  testWidgets('keeps a theme for each side of the device', (tester) async {
    final device = tester.platformDispatcher;
    addTearDown(device.clearPlatformBrightnessTestValue);
    device.platformBrightnessTestValue = Brightness.light;
    await start({'theme': 'sepia'});

    // Not before it is asked to
    expect(theme(), AppThemeOption.sepia);
    setAuto(true);
    expect(theme(), AppThemeOption.sepia);
    device.platformBrightnessTestValue = Brightness.dark;
    expect(theme(), AppThemeOption.dark);
    choose(AppThemeOption.darkWhitePages);
    device.platformBrightnessTestValue = Brightness.light;
    expect(theme(), AppThemeOption.sepia);
    device.platformBrightnessTestValue = Brightness.dark;
    expect(theme(), AppThemeOption.darkWhitePages);

    // What is on the screen stays
    setAuto(false);
    expect(theme(), AppThemeOption.darkWhitePages);
    device.platformBrightnessTestValue = Brightness.light;
    expect(theme(), AppThemeOption.darkWhitePages);
    await tester.pump(const Duration(milliseconds: 1));
  });

  for (final locale in AppLocale.values) {
    testWidgets('has a switch in $locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.reset);
      await start({});
      LocaleSettings.setLocaleSync(locale);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: TranslationProvider(
          child: MaterialApp(
            theme: AppTheme.build(AppThemeOption.light, AccentColors.emerald),
            home: Directionality(
              textDirection: locale == AppLocale.ar
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: const Material(child: ThemeModeTile()),
            ),
          ),
        ),
      ));
      await tester.tap(find.byType(ThemeModeTile));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(container.read(isThemeAutoProvider), isTrue);
      expect(find.text(t.autoTheme.light), findsOneWidget);
    });
  }
}

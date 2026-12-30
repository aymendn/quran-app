import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/features/settings/presentation/appearance/theme_mode_tile.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';
import 'package:quran_app/theme/accent_controller.dart';
import 'package:quran_app/theme/brightness_controller.dart';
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

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(1200, 800),
    AppLocale locale = AppLocale.en,
    Alignment button = Alignment.topRight,
  }) async {
    await tester.pumpWidget(const SizedBox());
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await SharedPreferencesService.init();
    LocaleSettings.setLocaleSync(locale);
    container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: TranslationProvider(
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            theme: AppTheme.build(
              ref.watch(themeProvider),
              AccentColors.emerald,
              warmth: ref.watch(warmthProvider),
            ),
            locale: locale.flutterLocale,
            supportedLocales: AppLocaleUtils.supportedLocales,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            builder: (_, child) => AppDimmer(child: child!),
            home: Scaffold(
              body: Align(
                alignment: button,
                child: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => showThemeSheet(context),
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Color dimming(WidgetTester tester) => (tester
          .widget<DecoratedBox>(
            find
                .descendant(
                  of: find.byType(AppDimmer),
                  matching: find.byType(DecoratedBox),
                )
                .first,
          )
          .decoration as BoxDecoration)
      .color!;

  testWidgets('opens at the button, and leaves the app as it is',
      (tester) async {
    await open(tester);
    final title = tester.getRect(find.text('Theme Mode'));
    final button = tester.getRect(find.text('open'));
    expect(title.top, greaterThan(button.bottom));
    expect(title.left, greaterThan(1200 - 340));
    for (final barrier
        in tester.widgetList<ModalBarrier>(find.byType(ModalBarrier))) {
      expect(barrier.color?.a ?? 0, 0);
    }

    // Stays open to try several
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(container.read(themeProvider), AppThemeOption.dark);
    expect(find.text('Theme Mode'), findsOneWidget);

    await tester.tapAt(const Offset(100, 400));
    await tester.pumpAndSettle();
    expect(find.text('Theme Mode'), findsNothing);
  });

  testWidgets('fits every window', (tester) async {
    for (final locale in AppLocale.values) {
      for (final size in const [
        Size(320, 520),
        Size(390, 844),
        Size(844, 390),
        Size(700, 900),
        Size(1200, 800),
      ]) {
        for (final button in [Alignment.topLeft, Alignment.bottomRight]) {
          await open(tester, size: size, locale: locale, button: button);
          container.read(themeProvider.notifier).choose(AppThemeOption.sepia);
          container.read(appBrightnessProvider.notifier).setLevel(.6);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$size');
          expect(find.byType(Slider), findsNWidgets(2));
          tester.view.physicalSize = Size(size.width - 20, size.height);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$size resized');
        }
      }
    }
  });

  testWidgets('the yellow of the paper can be changed', (tester) async {
    await open(tester);
    expect(find.byType(Slider), findsNothing);
    await tester.tap(find.text('Sepia'));
    await tester.pumpAndSettle();

    Color paper() => Theme.of(tester.element(find.text('open')))
        .extension<AppColors>()!
        .quranPageBackground;
    expect(paper(), AppColors.sepia.quranPageBackground);

    await tester.drag(find.byType(Slider), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(container.read(warmthProvider), 1);
    expect(paper().b, lessThan(AppColors.sepia.quranPageBackground.b));

    final next = ProviderContainer();
    addTearDown(next.dispose);
    expect(next.read(warmthProvider), 1);

    // The dark app has the same pages
    final yellow = paper();
    await tester.tap(find.text('Dark, Sepia Pages'));
    await tester.pumpAndSettle();
    expect(paper(), yellow);
    expect(
      Theme.of(tester.element(find.text('open'))).brightness,
      Brightness.dark,
    );
    await tester.drag(find.byType(Slider), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(container.read(warmthProvider), 0);
  });

  testWidgets('the brightness is of the device, or custom', (tester) async {
    await open(tester);
    expect(dimming(tester).a, 0);
    await tester.tap(find.text('Custom'));
    await tester.pumpAndSettle();
    expect(dimming(tester).a, 0);

    await tester.drag(find.byType(Slider), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(dimming(tester).a, closeTo(1 - AppBrightness.minLevel, .01));

    final next = ProviderContainer();
    addTearDown(next.dispose);
    expect(next.read(appBrightnessProvider).isAuto, isFalse);
    expect(next.read(appBrightnessProvider).level, AppBrightness.minLevel);

    await tester.tap(find.text('Auto'));
    await tester.pumpAndSettle();
    expect(dimming(tester).a, 0);
    expect(find.byType(Slider), findsNothing);
    expect(
      container.read(appBrightnessProvider).level,
      AppBrightness.minLevel,
    );
  });

  test('text and marks can be read on every paper', () {
    double contrast(Color a, Color b) {
      final [low, high] = [a.computeLuminance(), b.computeLuminance()]..sort();
      return (high + .05) / (low + .05);
    }

    for (var warmth = 0.0; warmth <= 1; warmth += .125) {
      final colors = AppColors.paper(warmth);
      for (final text in [
        colors.textPrimary,
        colors.textSecondary,
        colors.label,
        colors.error,
      ]) {
        expect(
          contrast(text, colors.surface),
          greaterThan(4.5),
          reason: '$warmth',
        );
      }
      for (final accent in AccentOption.values) {
        if (accent.colors case final accent?) {
          expect(
            contrast(accent.light, colors.quranPageBackground),
            greaterThan(3),
            reason: '$warmth',
          );
        }
      }
    }
  });
}

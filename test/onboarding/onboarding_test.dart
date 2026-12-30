import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/common_widgets/brand/brand_logo.dart';
import 'package:quran_app/common_widgets/brand/launch_reveal.dart';
import 'package:quran_app/common_widgets/brand/logo_shape.dart';
import 'package:quran_app/features/onboarding/presentation/onboarding/onboarding_screen.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';
import 'package:quran_app/theme/colors.dart';
import 'package:quran_app/theme/theme.dart';
import 'package:quran_app/theme/theme_controller.dart';
import 'package:quran_app/utils/io.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    for (final locale in AppLocale.values) {
      await LocaleSettings.setLocale(locale);
    }
    IO.supportFolderPath = '';
  });

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    AppLocale locale = AppLocale.ar,
    bool isStill = false,
  }) async {
    await tester.pumpWidget(const SizedBox());
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await SharedPreferencesService.init();
    LocaleSettings.setLocaleSync(locale);

    await tester.pumpWidget(ProviderScope(
      child: TranslationProvider(
        child: MaterialApp(
          theme: AppTheme.build(AppThemeOption.light, AccentColors.emerald),
          locale: locale.flutterLocale,
          supportedLocales: AppLocaleUtils.supportedLocales,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: isStill),
            child: LaunchReveal(child: child!),
          ),
          home: const OnboardingScreen(),
        ),
      ),
    ));
  }

  Finder cover() => find.descendant(
        of: find.byType(LaunchReveal),
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && '${w.painter}'.contains('_RevealPainter'),
        ),
      );

  for (final locale in AppLocale.values) {
    testWidgets('fits every window in ${locale.languageCode}', (tester) async {
      for (final size in const [
        Size(360, 520),
        Size(390, 844),
        Size(844, 390),
        Size(834, 1194),
        Size(1600, 1000),
      ]) {
        await open(tester, size: size, locale: locale);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$size');
        expect(find.byType(BrandLogo), findsOneWidget);
      }
    });
  }

  testWidgets('the launch animation goes away', (tester) async {
    await open(tester);
    expect(cover(), findsOneWidget);
    await tester.pump();
    await tester.pump(LaunchReveal.duration + const Duration(milliseconds: 20));
    await tester.pump();
    expect(cover(), findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('nothing moves if the system asks for it', (tester) async {
    await open(tester, isStill: true);
    expect(cover(), findsNothing);
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  test('the pen covers the whole letter', () {
    final pen = LogoShape.pen;
    const step = 1.0;
    final way = [
      for (var at = 0.0; at <= pen.length; at += step)
        pen.getTangentForOffset(at)!.position,
    ];
    for (var x = .5; x < LogoShape.size; x += 2) {
      for (var y = .5; y < LogoShape.size; y += 2) {
        final point = Offset(x, y);
        if (!LogoShape.qaf.contains(point) || LogoShape.eye.contains(point)) {
          continue;
        }
        expect(
          way.any((p) => (p - point).distance <= LogoShape.penWidth / 2 + .5),
          isTrue,
          reason: '$point',
        );
      }
    }
  });
}

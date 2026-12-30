import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:quran_app/common_widgets/brand/brand_logo.dart';
import 'package:quran_app/features/library/library_providers.dart';
import 'package:quran_app/features/settings/presentation/about/app_mark.dart';
import 'package:quran_app/features/settings/presentation/settings_screen.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';
import 'package:quran_app/theme/colors.dart';
import 'package:quran_app/theme/theme.dart';
import 'package:quran_app/theme/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    for (final locale in AppLocale.values) {
      await LocaleSettings.setLocale(locale);
    }
  });

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    AppLocale locale = AppLocale.en,
    bool isStill = false,
  }) async {
    await tester.pumpWidget(const SizedBox());
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    PackageInfo.setMockInitialValues(
      appName: 'Quran',
      packageName: 'quran',
      version: '1.2.3',
      buildNumber: '4',
      buildSignature: '',
    );
    SharedPreferences.setMockInitialValues({});
    await SharedPreferencesService.init();
    LocaleSettings.setLocaleSync(locale);
    await tester.pumpWidget(ProviderScope(
      overrides: [activeRiwayahProvider.overrideWithValue(null)],
      child: TranslationProvider(
        child: MaterialApp(
          theme: AppTheme.build(AppThemeOption.light, AccentColors.emerald),
          locale: locale.flutterLocale,
          supportedLocales: AppLocaleUtils.supportedLocales,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: isStill),
            child: child!,
          ),
          home: const SettingsScreen(),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  LogoWriting logo(WidgetTester tester) =>
      tester.widget<LogoWriting>(find.byType(LogoWriting));

  testWidgets('shows the version, and fits every window', (tester) async {
    for (final locale in AppLocale.values) {
      for (final size in const [
        Size(360, 520),
        Size(390, 844),
        Size(844, 390),
        Size(520, 560),
      ]) {
        await open(tester, size: size, locale: locale);
        expect(tester.takeException(), isNull, reason: '$size');
        expect(find.textContaining('1.2.3'), findsOneWidget);
      }
    }
  });

  testWidgets('has its color only under a mouse', (tester) async {
    await open(tester);
    expect(logo(tester).color, AppColors.light.strokeDarker);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byType(AppMark)));
    await tester.pumpAndSettle();
    expect(logo(tester).color, AppColors.light.logo);

    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(logo(tester).color, AppColors.light.strokeDarker);
  });

  testWidgets('a tap turns the page and writes the letter again',
      (tester) async {
    await open(tester);
    expect(logo(tester).written.value, 1);

    await tester.tap(find.byType(AppMark));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(logo(tester).written.value, LogoWriting.emptyPage);

    await tester.pump(const Duration(milliseconds: 1300));
    expect(logo(tester).written.value, 1);
    expect(logo(tester).color, AppColors.light.logo);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(logo(tester).color, AppColors.light.strokeDarker);
  });

  testWidgets('only the color changes if the system wants no motion',
      (tester) async {
    await open(tester, isStill: true);
    await tester.tap(find.byType(AppMark));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(logo(tester).written.value, 1);
    expect(logo(tester).color, AppColors.light.logo);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(logo(tester).color, AppColors.light.strokeDarker);
  });
}

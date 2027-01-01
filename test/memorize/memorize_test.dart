import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/features/home/presentation/home_screen.dart';
import 'package:quran_app/features/home/presentation/reader/mushaf_page.dart';
import 'package:quran_app/features/home/presentation/reader/mushaf_reader.dart';
import 'package:quran_app/features/home/presentation/reader/reader_mode.dart';
import 'package:quran_app/features/library/content_item.dart';
import 'package:quran_app/features/library/library_providers.dart';
import 'package:quran_app/features/memorize/presentation/memorize_bar.dart';
import 'package:quran_app/features/memorize/presentation/memorize_controller.dart';
import 'package:quran_app/features/search/data/quran_index_provider.dart';
import 'package:quran_app/features/search/domain/quran_index.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/layout/title_bar.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';
import 'package:quran_app/theme/colors.dart';
import 'package:quran_app/theme/theme.dart';
import 'package:quran_app/theme/theme_controller.dart';
import 'package:quran_app/utils/io.dart';
import 'package:shared_preferences/shared_preferences.dart';

const phone = Size(390, 844);
const phoneOnSide = Size(844, 390);
const desktop = Size(1600, 1000);

void main() {
  late ProviderContainer container;
  final index =
      QuranIndex.parse(File('assets/quran/hafs.txt').readAsStringSync());

  setUpAll(() async {
    for (final locale in AppLocale.values) {
      await LocaleSettings.setLocale(locale);
    }
  });

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('quran_app/title_bar'),
      (call) async => {'top': 52.0, 'left': 87.0},
    );
  });

  MemorizeState state() => container.read(memorizeProvider);
  int current() => container.read(currentPageProvider);

  Future<void> open(
    WidgetTester tester,
    Size size, {
    int page = 3,
    String riwayah = 'quran.hafs.high',
    int version = 1,
    AppLocale locale = AppLocale.en,
    bool isMemorizing = true,
  }) async {
    await tester.pumpWidget(const SizedBox());
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
    IO.supportFolderPath = Directory.systemTemp.path;
    SharedPreferences.setMockInitialValues({'pageNumber': page});
    await SharedPreferencesService.init();
    LocaleSettings.setLocaleSync(locale);

    final item = ContentItem.fromJson({
      'id': riwayah,
      'type': 'riwayah',
      'version': version,
      'content': {'directory': 'none', 'pageCount': 604},
    });
    container = ProviderContainer(overrides: [
      installedProvider.overrideWith(
        (ref, type) => type == ContentType.riwayah ? [item] : const [],
      ),
      quranIndexProvider.overrideWith((ref) => index),
    ]);
    addTearDown(container.dispose);

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: TranslationProvider(
        child: MaterialApp(
          theme: AppTheme.build(AppThemeOption.light, AccentColors.emerald),
          locale: locale.flutterLocale,
          supportedLocales: AppLocaleUtils.supportedLocales,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (_, child) => TitleBarHost(child: child!),
          home: const HomeScreen(),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    if (!isMemorizing) return;
    await tester.runAsync(container.read(memorizeProvider.notifier).start);
    await tester.pumpAndSettle();
    expect(state().isOn, isTrue);
  }

  Future<void> tapPage(WidgetTester tester) async {
    await tester.tapAt(tester.getCenter(find.byType(MushafReader)));
    await tester.pumpAndSettle();
  }

  testWidgets('starts from the controls of a phone', (tester) async {
    await open(tester, phone, isMemorizing: false);
    await tapPage(tester);
    await tester.runAsync(() async {
      await tester.tap(find.text(t.memorize.title));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
    expect(state().isOn, isTrue);
    expect(container.read(homeControllerProvider).isShowMenu, isFalse);

    // And ends with its own
    await tester.tap(find.byTooltip(t.memorize.stop));
    await tester.pumpAndSettle();
    expect(state().isOn, isFalse);
    expect(find.byTooltip(t.memorize.stop).hitTestable(), findsNothing);
    await tapPage(tester);
    expect(container.read(homeControllerProvider).isShowMenu, isTrue);
  });

  testWidgets('taps show the verses in order, then turn the page',
      (tester) async {
    await open(tester, phone);
    final count = state().partsOn(3).length;
    expect(count, 11);
    for (var i = 0; i < count; i++) {
      expect(state().shownOn(3), [for (var j = 0; j < i; j++) j]);
      await tapPage(tester);
    }
    expect(current(), 3);
    expect(state().isPageShown(3), isTrue);

    await tapPage(tester);
    expect(current(), 4);
    expect(state().shownOn(4), isEmpty);
    expect(state().isPageShown(3), isTrue);
  });

  testWidgets('goes over both pages of a spread', (tester) async {
    await open(tester, desktop);
    expect(container.read(visiblePagesProvider), [3, 4]);
    for (var i = 0; i < 12; i++) {
      await tapPage(tester);
    }
    expect(state().isPageShown(3), isTrue);
    expect(state().shownOn(4), [0]);

    await tester.tap(find.byTooltip(t.memorize.hideLast));
    await tester.tap(find.byTooltip(t.memorize.hideLast));
    await tester.pumpAndSettle();
    expect(state().shownOn(4), isEmpty);
    expect(state().shownOn(3).length, 10);
  });

  testWidgets('a long press shows or hides one verse', (tester) async {
    await open(tester, phone);
    final page = tester.getRect(
      find.byWidgetPredicate((w) => w is MushafPage && w.page == 3),
    );
    final piece = state().partsOn(3)[4].pieces.first.bounds.center;
    final place = page.topLeft + piece.scale(page.width, page.height);
    await tester.longPressAt(place);
    await tester.pumpAndSettle();
    expect(state().shownOn(3), [4]);
    // The next one is still the first
    await tapPage(tester);
    expect(state().shownOn(3), [4, 0]);
    await tester.longPressAt(place);
    await tester.pumpAndSettle();
    expect(state().shownOn(3), [0]);
  });

  testWidgets('shows lines too, and remembers the choice', (tester) async {
    await open(tester, phone);
    await tapPage(tester);
    await tester.tap(find.text(t.memorize.byLine));
    await tester.pumpAndSettle();
    expect(state().shownOn(3), isEmpty);
    expect(state().partsOn(3).length, 15);
    container.invalidate(memorizeProvider);
    expect(state().unit, MemorizeUnit.line);
  });

  testWidgets('shows and hides the whole page', (tester) async {
    await open(tester, phone);
    await tester.tap(find.byTooltip(t.memorize.showAll));
    await tester.pumpAndSettle();
    expect(state().isPageShown(3), isTrue);
    await tester.tap(find.byTooltip(t.memorize.hideAll));
    await tester.pumpAndSettle();
    expect(state().shownOn(3), isEmpty);
  });

  testWidgets('works with the keyboard', (tester) async {
    await open(tester, desktop);
    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    await press(LogicalKeyboardKey.space);
    await press(LogicalKeyboardKey.arrowDown);
    expect(state().shownOn(3), [0, 1]);
    await press(LogicalKeyboardKey.arrowUp);
    expect(state().shownOn(3), [0]);
    await press(LogicalKeyboardKey.escape);
    expect(state().isOn, isFalse);
  });

  testWidgets('keeps the next part in sight when the page scrolls',
      (tester) async {
    await open(tester, phoneOnSide);
    final page = find.byWidgetPredicate((w) => w is MushafPage && w.page == 3);
    for (var i = 0; i < 11; i++) {
      await tapPage(tester);
      final rect = tester.getRect(page);
      final part = state().partsOn(3)[i].bounds;
      final top = rect.top + part.top * rect.height;
      expect(top, inInclusiveRange(-1, phoneOnSide.height - 68), reason: '$i');
    }
    expect(current(), 3);
  });

  testWidgets('is only there when the lines are known', (tester) async {
    for (final (id, version) in [('quran.other', 1), ('quran.hafs.high', 2)]) {
      await open(
        tester,
        phone,
        riwayah: id,
        version: version,
        isMemorizing: false,
      );
      await tapPage(tester);
      expect(find.text(t.tafsir), findsOneWidget);
      expect(find.text(t.memorize.title), findsNothing);
    }
  });

  for (final locale in AppLocale.values) {
    testWidgets('fits every window in $locale', (tester) async {
      for (final size in const [
        Size(320, 568),
        phone,
        Size(568, 320),
        phoneOnSide,
        Size(834, 1194),
        desktop,
      ]) {
        await open(tester, size, locale: locale);
        expect(tester.takeException(), isNull, reason: '$size');
        expect(find.byType(MemorizeBar), findsOneWidget);
      }
    });
  }
}

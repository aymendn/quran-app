import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:page_flip_view/page_flip_view.dart';
import 'package:quran_app/features/home/data/quran_local_data_source.dart';
import 'package:quran_app/features/home/data/quran_repository.dart';
import 'package:quran_app/features/home/domain/verse_model.dart';
import 'package:quran_app/features/home/presentation/bookmark_controller.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/features/home/presentation/home_panel.dart';
import 'package:quran_app/features/home/presentation/home_screen.dart';
import 'package:quran_app/features/home/presentation/jump_controller.dart';
import 'package:quran_app/features/home/presentation/reader/mushaf_page.dart';
import 'package:quran_app/features/home/presentation/reader/mushaf_reader.dart';
import 'package:quran_app/features/home/presentation/reader/page_flip.dart';
import 'package:quran_app/features/home/presentation/reader/page_views.dart';
import 'package:quran_app/features/home/presentation/reader/reader_mode.dart';
import 'package:quran_app/features/home/presentation/widgets/bottom_menu_bar.dart';
import 'package:quran_app/features/home/presentation/widgets/home_toolbar.dart';
import 'package:quran_app/features/home/presentation/widgets/page_facts.dart';
import 'package:quran_app/features/index/presentation/chapter_card.dart';
import 'package:quran_app/features/index/presentation/index_screen.dart';
import 'package:quran_app/features/library/content_item.dart';
import 'package:quran_app/features/library/library_providers.dart';
import 'package:quran_app/features/search/data/quran_index_provider.dart';
import 'package:quran_app/features/search/domain/quran_index.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_controller.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_pane.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/layout/title_bar.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';
import 'package:quran_app/theme/colors.dart';
import 'package:quran_app/theme/theme.dart';
import 'package:quran_app/theme/theme_controller.dart';
import 'package:quran_app/utils/io.dart';
import 'package:quran_app/utils/quran_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

const phone = Size(390, 844);
const phoneOnSide = Size(844, 390);
const tablet = Size(834, 1194);
const tabletOnSide = Size(1194, 834);
const desktop = Size(1600, 1000);

class _Repository implements QuranRepository {
  @override
  Future<Verse> getVerseFromIndex(int index) async {
    final (sura, ayah) = QuranUtils.indexToChapterVerse(index + 1);
    return Verse(sura: sura, ayah: ayah, text: 'verse');
  }

  @override
  Future<List<TafsirText>> getTafirFromIndex(
    List<ContentItem> tafsirs,
    int index,
  ) async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late ProviderContainer container;
  final index =
      QuranIndex.parse(File('assets/quran/hafs.txt').readAsStringSync());

  setUpAll(() async {
    for (final locale in AppLocale.values) {
      await LocaleSettings.setLocale(locale);
    }
  });

  // The window buttons of a Mac
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('quran_app/title_bar'),
      (call) async => {'top': 52.0, 'left': 87.0},
    );
  });

  void resize(WidgetTester tester, Size size) =>
      tester.view.physicalSize = size;

  Future<void> open(
    WidgetTester tester,
    Size size, {
    int page = 77,
    int pageCount = 604,
    AppLocale locale = AppLocale.en,
    Map<String, Object> saved = const {},
  }) async {
    // Nothing stays from a window opened before
    await tester.pumpWidget(const SizedBox());
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    resize(tester, size);
    IO.supportFolderPath = Directory.systemTemp.path;
    SharedPreferences.setMockInitialValues({'pageNumber': page, ...saved});
    await SharedPreferencesService.init();
    LocaleSettings.setLocaleSync(locale);

    final riwayah = ContentItem.fromJson({
      'id': 'quran.hafs',
      'type': 'riwayah',
      'version': 1,
      'content': {'directory': 'none', 'pageCount': pageCount},
    });
    container = ProviderContainer(overrides: [
      installedProvider.overrideWith(
        (ref, type) => type == ContentType.riwayah ? [riwayah] : const [],
      ),
      quranIndexProvider.overrideWith((ref) => index),
      quranRepositoryProvider.overrideWithValue(_Repository()),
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
  }

  int current() => container.read(currentPageProvider);
  List<int> visible() => container.read(visiblePagesProvider);
  HomePanel? panel() => container.read(homePanelProvider).panel;
  Finder page(int page) =>
      find.byWidgetPredicate((w) => w is MushafPage && w.page == page);
  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  Future<void> letNoticeLeave(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
  }

  Future<void> openPanel(WidgetTester tester, HomePanel panel) async {
    toggleHomePanel(
      tester.element(find.byType(HomeScreen)),
      tester.element(find.byType(HomeScreen)) as WidgetRef,
      panel,
    );
    await tester.pumpAndSettle();
  }

  test('chooses how to show the pages', () {
    expect(ReaderMode.fit(phone), ReaderMode.page);
    expect(ReaderMode.fit(phoneOnSide), ReaderMode.scroll);
    expect(ReaderMode.fit(tablet), ReaderMode.page);
    expect(ReaderMode.fit(tabletOnSide), ReaderMode.spread);
    expect(ReaderMode.fit(desktop), ReaderMode.spread);
    expect(
      ReaderMode.fit(desktop, fit: PageFit.width),
      ReaderMode.scroll,
    );
    // Upright, a page already fills the width
    expect(ReaderMode.fit(tablet, fit: PageFit.width), ReaderMode.page);
  });

  test('pairs the pages like a printed mushaf', () {
    const spread = ReaderMode.spread;
    expect(spread.pagesIn(spread.viewOf(1), 604), [1, 2]);
    expect(spread.pagesIn(spread.viewOf(78), 604), [77, 78]);
    expect(spread.pagesIn(spread.viewOf(604), 604), [603, 604]);
    expect(spread.pagesIn(spread.viewOf(605), 605), [605]);
    expect(spread.viewCount(605), 303);
  });

  for (final locale in AppLocale.values) {
    testWidgets('odd pages are on the right in $locale', (tester) async {
      await open(tester, desktop, locale: locale);
      expect(visible(), [77, 78]);
      final right = tester.getRect(page(77));
      final left = tester.getRect(page(78));
      expect(left.right, moreOrLessEquals(right.left));

      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(visible(), [79, 80]);
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(visible(), [75, 76]);
    });

    testWidgets('a swipe to the right turns the page in $locale',
        (tester) async {
      for (final size in [phone, desktop]) {
        await open(tester, size, locale: locale);
        final before = visible().last;
        await tester.fling(find.byType(MushafReader), const Offset(300, 0), 1500);
        await tester.pumpAndSettle();
        expect(visible().first, before + 1);
      }
    });

    testWidgets('fits every window in $locale', (tester) async {
      await open(tester, phone, locale: locale);
      container.read(homeControllerProvider.notifier).toggleMenu();
      for (final open in [null, ...HomePanel.values]) {
        if (open != null) {
          container
              .read(homePanelProvider.notifier)
              .open(open, isDocked: false);
        }
        for (final size in [
          const Size(320, 568),
          phone,
          const Size(599, 800),
          const Size(600, 800),
          const Size(568, 320),
          phoneOnSide,
          tablet,
          const Size(999, 700),
          const Size(1000, 700),
          tabletOnSide,
          desktop,
          const Size(2560, 1400),
        ]) {
          resize(tester, size);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$size $open');
          expect(current(), 77, reason: '$size');
        }
      }
    });
  }

  testWidgets('keeps the page when the window changes', (tester) async {
    await open(tester, tablet, page: 78);
    expect(visible(), [78]);
    resize(tester, tabletOnSide);
    await tester.pumpAndSettle();
    expect((current(), visible().first), (78, 77));
    resize(tester, tablet);
    await tester.pumpAndSettle();
    expect(visible(), [78]);
    expect(page(78).hitTestable(), findsOneWidget);
  });

  testWidgets('keeps the page when turned in the middle of a swipe',
      (tester) async {
    await open(tester, tablet);
    final gesture =
        await tester.startGesture(tester.getCenter(find.byType(MushafReader)));
    await gesture.moveBy(const Offset(30, 0));
    await gesture.moveBy(const Offset(300, 0));
    await tester.pump();
    resize(tester, tabletOnSide);
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(visible(), [77, 78]);
    expect(page(77).hitTestable(), findsOneWidget);
  });

  testWidgets('keeps the page when a panel opens during a turn',
      (tester) async {
    await open(tester, desktop);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump(const Duration(milliseconds: 60));
    await openPanel(tester, HomePanel.contents);
    expect(visible(), [79, 80]);
    expect(page(79).hitTestable(), findsOneWidget);

    // And it still turns
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(visible(), [81, 82]);
    expect(page(81).hitTestable(), findsOneWidget);
  });

  testWidgets('the last page may stand alone', (tester) async {
    await open(tester, desktop, page: 605, pageCount: 605);
    expect(visible(), [605]);
    expect(
      tester.getRect(page(605)).left,
      moreOrLessEquals(desktop.width / 2),
    );
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(visible(), [605]);
  });

  testWidgets('a page scrolls down before it turns', (tester) async {
    await open(tester, phoneOnSide);
    expect(tester.getRect(page(77)).height, greaterThan(1000));
    await press(tester, LogicalKeyboardKey.space);
    expect(current(), 77);
    expect(tester.getRect(page(77)).top, lessThan(-100));
    for (var i = 0; i < 6; i++) {
      await press(tester, LogicalKeyboardKey.space);
    }
    expect(current(), greaterThan(77));
  });

  testWidgets('fast key presses all count', (tester) async {
    await open(tester, phone);
    for (var i = 0; i < 4; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump(const Duration(milliseconds: 60));
    }
    await tester.pumpAndSettle();
    expect(current(), 81);
    expect(page(81).hitTestable(), findsOneWidget);
  });

  testWidgets('the mouse wheel turns one page at a time', (tester) async {
    await open(tester, desktop);
    final mouse = TestPointer(1, PointerDeviceKind.mouse)
      ..hover(tester.getCenter(find.byType(MushafReader)));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 40)));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 40)));
    await tester.pumpAndSettle();
    expect(visible(), [79, 80]);
  });

  testWidgets('the paper has an edge, but not where the screen ends',
      (tester) async {
    for (final isFlipOn in [true, false]) {
      for (final (size, frames) in [(phone, 0), (tablet, 1), (desktop, 2)]) {
        await open(tester, size, saved: {'pageFlip': isFlipOn});
        expect(find.byType(PageFrame), findsNWidgets(frames));
      }
      // Bends only when the pages turn like paper
      final facing = tester.widgetList<FacingPage>(find.byType(FacingPage));
      expect(facing.map((page) => page.isCurved), everyElement(isFlipOn));
    }
  });

  group('page flip', () {
    final book = find.byType(PageFlipView);
    final slider = find.byType(PageView);

    testWidgets('is on for large screens only, until the user chooses',
        (tester) async {
      for (final size in [tablet, tabletOnSide, desktop]) {
        await open(tester, size);
        expect(book, findsOneWidget, reason: '$size');
      }
      for (final size in [phone, phoneOnSide]) {
        await open(tester, size);
        expect(slider, findsOneWidget, reason: '$size');
      }
      await open(tester, phone, saved: {'pageFlip': true});
      expect(book, findsOneWidget);
      await open(tester, desktop, saved: {'pageFlip': false});
      expect(slider, findsOneWidget);
    });

    testWidgets('can change while reading', (tester) async {
      await open(tester, desktop);
      await press(tester, LogicalKeyboardKey.arrowLeft);
      for (final (isOn, first) in [(false, 81), (true, 83)]) {
        container.read(pageFlipProvider.notifier).set(isOn);
        await tester.pumpAndSettle();
        expect(book, isOn ? findsOneWidget : findsNothing);
        expect(page(first - 2).hitTestable(), findsOneWidget);
        await press(tester, LogicalKeyboardKey.arrowLeft);
        expect(visible().first, first);
        expect(page(first).hitTestable(), findsOneWidget);
      }
    });

    testWidgets('follows a slow drag, and falls back if it is short',
        (tester) async {
      for (final size in [tablet, desktop]) {
        await open(tester, size);
        final start = visible();
        final width = tester.getSize(page(77)).width;
        Future<void> drag(double distance) async {
          await tester.timedDragFrom(
            tester.getCenter(book),
            Offset(distance, 20),
            const Duration(seconds: 4),
          );
          await tester.pumpAndSettle();
        }

        await drag(width * .3);
        expect(visible(), start);
        await drag(width * .6);
        expect(visible().first, start.last + 1);
        await drag(-width * .6);
        expect(visible(), start);
        expect(page(77).hitTestable(), findsOneWidget);
      }
    });

    testWidgets('a held edge lifts the page', (tester) async {
      await open(tester, desktop);
      final edge = tester.getRect(page(78)).bottomLeft + const Offset(20, -60);
      final gesture = await tester.startGesture(edge);
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      // The page under it shows
      expect(page(80), findsOneWidget);

      // Longer than it takes to open the menu of a verse
      await tester.pump(const Duration(seconds: 1));
      await gesture.moveBy(const Offset(500, -40));
      await tester.pumpAndSettle();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(visible(), [79, 80]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('stops at both ends', (tester) async {
      await open(tester, desktop, page: 1);
      await tester.fling(book, const Offset(-300, 0), 1500);
      await tester.pumpAndSettle();
      expect(visible(), [1, 2]);
      await open(tester, desktop, page: 605, pageCount: 605);
      await tester.fling(book, const Offset(300, 0), 1500);
      await tester.pumpAndSettle();
      expect(visible(), [605]);
      await tester.fling(book, const Offset(-300, 0), 1500);
      await tester.pumpAndSettle();
      expect(visible(), [603, 604]);
    });
  });

  testWidgets('a docked index stays open, and leaves room for one page',
      (tester) async {
    await open(tester, tabletOnSide);
    await openPanel(tester, HomePanel.contents);
    expect(visible(), [77]);
    expect(tester.getRect(page(77)).left, greaterThanOrEqualTo(360));

    await tester.tap(find.byType(ChapterCard).hitTestable().first);
    await tester.pumpAndSettle();
    expect(current(), isNot(77));
    expect(panel(), HomePanel.contents);
    await press(tester, LogicalKeyboardKey.escape);
    expect(panel(), isNull);
    await letNoticeLeave(tester);
  });

  testWidgets('over the page, the index closes after a choice',
      (tester) async {
    for (final size in [tablet, phoneOnSide]) {
      await open(tester, size);
      await openPanel(tester, HomePanel.contents);
      expect(find.byType(IndexScreen), findsOneWidget);
      await tester.tap(find.byType(ChapterCard).hitTestable().first);
      await tester.pumpAndSettle();
      expect(panel(), isNull);
      expect(find.byType(IndexScreen), findsNothing);
      await letNoticeLeave(tester);
    }
  });

  testWidgets('what was typed stays when the window changes', (tester) async {
    await open(tester, tabletOnSide);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '255');

    // The arrows are for the text now
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    expect(current(), 77);

    resize(tester, tablet);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, '255'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(current(), 78);
  });

  testWidgets('a docked tafsir follows the page, and leads back to it',
      (tester) async {
    await open(tester, tabletOnSide);
    await openPanel(tester, HomePanel.tafsir);
    TafsirState tafsir() => container.read(tafsirControllerProvider);
    expect(find.byType(TafsirPane), findsOneWidget);
    expect(tafsir().page, 77);

    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect((current(), tafsir().page), (78, 78));

    container.read(tafsirControllerProvider.notifier).goToVerse(0);
    await tester.pumpAndSettle();
    expect((current(), tafsir().page), (78, 1));
    await tester.tap(find.text(t.goToThisPage));
    await tester.pumpAndSettle();
    expect((current(), tafsir().index), (1, 0));
    // Nothing covers the notice, so it leaves by itself
    expect(container.read(jumpControllerProvider)?.from, 78);
    await letNoticeLeave(tester);
    expect(container.read(jumpControllerProvider), isNull);
  });

  group('the sidebar', () {
    Finder tab(String text) =>
        find.descendant(of: find.byType(TabBar), matching: find.text(text));

    for (final locale in AppLocale.values) {
      testWidgets('has the index and the tafsir in its tabs in $locale',
          (tester) async {
        await open(tester, desktop, locale: locale);
        final button = find.byTooltip(t.sidebar);
        expect(find.byTooltip(t.tafsir), findsNothing);
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(panel(), HomePanel.contents);

        await tester.tap(tab(t.juzAndQuarters));
        await tester.pumpAndSettle();
        await tester.tap(tab(t.tafsir));
        await tester.pumpAndSettle();
        expect(panel(), HomePanel.tafsir);
        expect(find.byType(TafsirPane), findsOneWidget);

        // Opens where it was left
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(panel(), isNull);
        expect(find.byType(IndexScreen), findsNothing);
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(panel(), HomePanel.tafsir);

        await tester.tap(tab(t.chapters));
        await tester.pumpAndSettle();
        expect(panel(), HomePanel.contents);
        expect(find.byType(TafsirPane), findsNothing);
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }

    testWidgets('keeps the verse of the tafsir between its tabs',
        (tester) async {
      await open(tester, desktop);
      await openPanel(tester, HomePanel.tafsir);
      int verse() => container.read(tafsirControllerProvider).index;
      final first = verse();
      container.read(tafsirControllerProvider.notifier).goToVerse(first + 3);
      await tester.pumpAndSettle();
      await tester.tap(tab(t.chapters));
      await tester.pumpAndSettle();
      await tester.tap(tab(t.tafsir));
      await tester.pumpAndSettle();
      expect(verse(), first + 3);

      // On another page, it starts there
      await tester.tap(tab(t.chapters));
      await tester.pumpAndSettle();
      await press(tester, LogicalKeyboardKey.arrowLeft);
      await tester.tap(tab(t.tafsir));
      await tester.pumpAndSettle();
      expect(container.read(tafsirControllerProvider).page, 79);
    });

    testWidgets('a search in the tafsir leads to the tafsir', (tester) async {
      await open(tester, desktop);
      await openPanel(tester, HomePanel.tafsir);
      await tester.tap(find.byType(TextField));
      await tester.enterText(find.byType(TextField), '2:255');
      await tester.pumpAndSettle();
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(current(), 42);
      expect(panel(), HomePanel.tafsir);
      expect(find.byType(TafsirPane), findsOneWidget);
      expect(container.read(tafsirControllerProvider).chapterVerse, (2, 255));
      expect(find.widgetWithText(TextField, '2:255'), findsNothing);
      await letNoticeLeave(tester);
    });

    testWidgets('a click on an example searches for it', (tester) async {
      await open(tester, desktop);
      await openPanel(tester, HomePanel.contents);
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      final press = await tester.startGesture(
        tester.getCenter(find.text('2:255')),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      await press.up();
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, '2:255'), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('the list of surahs follows the page', (tester) async {
      await open(tester, desktop, page: 1);
      await openPanel(tester, HomePanel.contents);
      container.read(homeControllerProvider.notifier).goToPage(585);
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate((w) => w is ChapterCard && w.isCurrent)
            .hitTestable(),
        findsOneWidget,
      );
    });
  });

  testWidgets('the panel only opens by itself beside the page',
      (tester) async {
    await open(tester, desktop, saved: {'panel': 'contents'});
    expect(find.byType(IndexScreen), findsOneWidget);
    await open(tester, phone, saved: {'panel': 'contents'});
    expect(find.byType(IndexScreen), findsNothing);
    expect(panel(), isNull);
  });

  testWidgets('a bookmark on either page counts as here', (tester) async {
    await open(tester, desktop, saved: {'bookmark': 78});
    expect(container.read(isBookmarkVisibleProvider), isTrue);
    container.read(bookmarkControllerProvider.notifier).toggle();
    expect(container.read(bookmarkControllerProvider), isNull);
    container.read(bookmarkControllerProvider.notifier).toggle();
    expect(container.read(bookmarkControllerProvider), 77);
  });

  group('controls', () {
    bool isMenuOpen() => container.read(homeControllerProvider).isShowMenu;
    final toolbar = find.byType(HomeToolbar);

    Future<void> tapPage(WidgetTester tester) async {
      await tester.tapAt(tester.getCenter(find.byType(MushafReader)));
      await tester.pumpAndSettle();
    }

    for (final locale in AppLocale.values) {
      testWidgets('a computer has a toolbar in $locale', (tester) async {
        await open(tester, desktop, locale: locale, saved: {'bookmark': 3});
        for (final size in [
          const Size(360, 520),
          const Size(700, 800),
          const Size(760, 600),
          const Size(800, 900),
          const Size(960, 700),
          desktop,
        ]) {
          resize(tester, size);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$size');
          expect(find.byType(BottomMenuBar), findsNothing);
          // Above the page, not over it
          expect(
            tester.getRect(find.byType(MushafReader)).top,
            greaterThanOrEqualTo(tester.getRect(toolbar).bottom),
          );
        }
        await tapPage(tester);
        expect(isMenuOpen(), isFalse);

        await tester.tap(find.byTooltip(t.nextPage).hitTestable().first);
        await tester.pumpAndSettle();
        expect(visible(), [79, 80]);
        // The buttons to turn the page are in the middle of the window
        expect(
          tester.getCenter(find.textContaining(t.pages([79, 80])).last).dx,
          moreOrLessEquals(desktop.width / 2, epsilon: 1),
        );
      }, variant: TargetPlatformVariant.desktop());
    }

    testWidgets('a mouse on a tablet brings the toolbar', (tester) async {
      await open(tester, tabletOnSide);
      await tapPage(tester);
      expect(isMenuOpen(), isTrue);
      expect(toolbar.hitTestable(), findsOneWidget);
      await tapPage(tester);
      expect(toolbar.hitTestable(), findsNothing);

      await tapPage(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(600, 400));
      await tester.pumpAndSettle();
      expect(isMenuOpen(), isFalse);
      expect(toolbar.hitTestable(), findsOneWidget);
      await mouse.removePointer();
      await tester.pumpAndSettle();
      expect(toolbar.hitTestable(), findsNothing);
    });

    testWidgets('a phone keeps its bars', (tester) async {
      for (final size in [phone, phoneOnSide]) {
        await open(tester, size);
        await tapPage(tester);
        expect(toolbar, findsNothing);
        expect(find.text(t.tafsir).hitTestable(), findsOneWidget);
      }
    });

    testWidgets('has shortcuts', (tester) async {
      await open(tester, desktop);
      Future<void> command(LogicalKeyboardKey key) async {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(key);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pumpAndSettle();
      }

      await command(LogicalKeyboardKey.keyI);
      expect(panel(), HomePanel.contents);
      await command(LogicalKeyboardKey.keyT);
      expect(panel(), HomePanel.tafsir);
      await command(LogicalKeyboardKey.keyT);
      expect(panel(), isNull);
      await command(LogicalKeyboardKey.keyD);
      expect(container.read(bookmarkControllerProvider), 77);
    });
  });
}

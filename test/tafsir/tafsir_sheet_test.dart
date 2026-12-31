import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/features/home/data/quran_local_data_source.dart';
import 'package:quran_app/features/home/data/quran_repository.dart';
import 'package:quran_app/features/home/domain/verse_model.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/features/home/presentation/jump_controller.dart';
import 'package:quran_app/features/library/content_item.dart';
import 'package:quran_app/features/library/library_providers.dart';
import 'package:quran_app/features/tafsir/presentation/single_tafsir_section.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_bottom_sheet.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_controller.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_page_strip.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/theme/colors.dart';
import 'package:quran_app/theme/theme.dart';
import 'package:quran_app/theme/theme_controller.dart';
import 'package:quran_app/utils/quran_utils.dart';

class _Home extends HomeController {
  @override
  HomeState build() => const HomeState(currentPage: 77);

  @override
  void goToPage(int page) => state = state.setCurrentPageWithJump(page);
}

class _Repository implements QuranRepository {
  final loaded = <int>[];

  @override
  Future<Verse> getVerseFromIndex(int index) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    loaded.add(index);
    final (sura, ayah) = QuranUtils.indexToChapterVerse(index + 1);
    return Verse(sura: sura, ayah: ayah, text: 'verse $sura:$ayah');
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
  setUpAll(() async {
    for (final locale in AppLocale.values) {
      await LocaleSettings.setLocale(locale);
    }
  });

  late _Repository repository;
  late ProviderContainer container;

  Future<void> open(WidgetTester tester, AppLocale locale) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    LocaleSettings.setLocaleSync(locale);
    repository = _Repository();
    container = ProviderContainer(
      overrides: [
        homeControllerProvider.overrideWith(_Home.new),
        quranRepositoryProvider.overrideWithValue(repository),
        installedProvider(ContentType.tafsir).overrideWithValue(const []),
      ],
    );
    addTearDown(container.dispose);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TranslationProvider(
          child: MaterialApp(
            theme: AppTheme.build(AppThemeOption.light, AccentColors.emerald),
            locale: locale.flutterLocale,
            supportedLocales: AppLocaleUtils.supportedLocales,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: Scaffold(
              body: TafsirBottomSheet(
                scrollController: scroll,
                bottomSheetOffset: .8,
              ),
            ),
          ),
        ),
      ),
    );
    // Lets the loading end, with its timers
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
  }

  Finder chip(int ayah) => find.descendant(
    of: find.byType(TafsirPageStrip),
    matching: find.text('$ayah'),
  );
  TafsirState tafsir() => container.read(tafsirControllerProvider);

  test('knows the page of every verse', () {
    var next = 0;
    for (var page = 1; page <= 604; page++) {
      final verses = QuranUtils.versesInPage(page);
      expect(verses.first, next, reason: 'page $page');
      expect(verses.every((i) => QuranUtils.pageOfVerse(i) == page), isTrue);
      next = verses.last + 1;
    }
    expect(next, 6236);
  });

  testWidgets('writes the tafsir right to left in English', (tester) async {
    LocaleSettings.setLocaleSync(AppLocale.en);
    const text = '﴿هو الذي يصوركم﴾ من كامل الخلق.';
    final tafsir = ContentItem.fromJson(const {
      'id': 'tafsir.sa3dy',
      'type': 'tafsir',
      'version': 1,
      'name': {'arabic': 'تفسير السعدي', 'english': "Tafsir Al-Sa'di"},
    });
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          theme: AppTheme.build(AppThemeOption.light, AccentColors.emerald),
          home: Scaffold(body: SingleTafsirSection(tafsir, text)),
        ),
      ),
    );
    expect(
      tester.widget<Text>(find.text(text)).textDirection,
      TextDirection.rtl,
    );
  });

  for (final locale in AppLocale.values) {
    testWidgets('lists the verses right to left in $locale', (tester) async {
      await open(tester, locale);
      expect(find.textContaining(t.youAreHere), findsOneWidget);
      expect(find.text(t.goToThisPage), findsNothing);
      expect(chip(6), findsOneWidget);
      expect(chip(7), findsNothing);
      expect(
        tester.getCenter(chip(1)).dx,
        greaterThan(tester.getCenter(chip(2)).dx),
      );
      // They share the full width
      expect(
        tester.getCenter(chip(1)).dx - tester.getCenter(chip(6)).dx,
        closeTo(368 / 6 * 5, 1),
      );
    });

    testWidgets('scrolls to the current verse in $locale', (tester) async {
      await open(tester, locale);
      // Ash-Shu'ara has the pages with the most verses
      final notifier = container.read(tafsirControllerProvider.notifier);
      final last = QuranUtils.versesInPage(376).last;
      unawaited(notifier.goToVerse(last));
      await tester.pumpAndSettle();
      final ayah = QuranUtils.indexToChapterVerse(last + 1).$2;
      expect(tester.getRect(chip(ayah)).left, greaterThanOrEqualTo(0));
      expect(tester.getRect(chip(ayah)).right, lessThanOrEqualTo(400));
    });
  }

  testWidgets('a tap on a verse shows it, already loaded', (tester) async {
    await open(tester, AppLocale.en);
    await tester.tap(chip(5));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();
    expect(tafsir().verseNumber, 5);
    expect(find.textContaining('verse 4:5'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('loads the next verse before it is needed', (tester) async {
    await open(tester, AppLocale.en);
    final first = tafsir().index;
    expect(repository.loaded, containsAll([first - 1, first, first + 1]));

    container.read(tafsirControllerProvider.notifier).next();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.textContaining('verse 4:2'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('goes to the page and keeps the verse', (tester) async {
    await open(tester, AppLocale.en);
    await tester.tap(chip(6));
    await tester.pumpAndSettle();
    container.read(tafsirControllerProvider.notifier).next();
    await tester.pumpAndSettle();
    expect((tafsir().page, tafsir().verseNumber), (78, 7));

    await tester.tap(find.text(t.goToThisPage));
    await tester.pumpAndSettle();
    expect(container.read(currentPageProvider), 78);
    expect(tafsir().verseNumber, 7);
    expect(find.text(t.goToThisPage), findsNothing);

    // The way back waits for the sheet to close
    await tester.pump(const Duration(seconds: 20));
    expect(container.read(jumpControllerProvider)?.from, 77);
    container.read(jumpControllerProvider.notifier).startTimer();
    await tester.pump(const Duration(seconds: 9));
    expect(container.read(jumpControllerProvider), isNull);
  });
}

import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
import 'package:quran_app/features/home/presentation/widgets/home_toolbar.dart';
import 'package:quran_app/features/library/content_item.dart';
import 'package:quran_app/features/library/library_providers.dart';
import 'package:quran_app/features/memorize/data/mushaf_lines_provider.dart';
import 'package:quran_app/features/memorize/domain/page_lines.dart';
import 'package:quran_app/features/search/data/quran_index_provider.dart';
import 'package:quran_app/features/search/domain/quran_index.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_controller.dart';
import 'package:quran_app/features/wird/wird_controller.dart';
import 'package:quran_app/features/wird/wird_widgets.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/layout/full_screen.dart';
import 'package:quran_app/layout/keep_awake.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';
import 'package:quran_app/theme/colors.dart';
import 'package:quran_app/theme/theme.dart';
import 'package:quran_app/theme/theme_controller.dart';
import 'package:quran_app/utils/io.dart';
import 'package:quran_app/utils/quran_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

const phone = Size(390, 844);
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

class _FullScreen extends FullScreen {
  @override
  bool build() => false;

  @override
  Future<void> toggle() async => state = !state;
}

void main() {
  late ProviderContainer container;
  late List<bool> awake;
  var today = DateTime(2026, 12, 30);
  final index =
      QuranIndex.parse(File('assets/quran/hafs.txt').readAsStringSync());
  final lines = MushafLines.parse(
    File('assets/quran/hafs_lines.txt').readAsStringSync(),
  );

  setUpAll(() async {
    for (final locale in AppLocale.values) {
      await LocaleSettings.setLocale(locale);
    }
  });

  Future<void> open(
    WidgetTester tester,
    Size size, {
    int page = 50,
    AppLocale locale = AppLocale.en,
    Map<String, Object> saved = const {},
  }) async {
    await tester.pumpWidget(const SizedBox());
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    IO.supportFolderPath = Directory.systemTemp.path;
    SharedPreferences.setMockInitialValues({'pageNumber': page, ...saved});
    await SharedPreferencesService.init();
    LocaleSettings.setLocaleSync(locale);
    awake = [];
    today = DateTime(2026, 12, 30);

    final riwayah = ContentItem.fromJson({
      'id': 'quran.hafs.high',
      'type': 'riwayah',
      'version': 1,
      'content': {'directory': 'none', 'pageCount': 604},
    });
    container = ProviderContainer(overrides: [
      installedProvider.overrideWith(
        (ref, type) => type == ContentType.riwayah ? [riwayah] : const [],
      ),
      quranIndexProvider.overrideWith((ref) => index),
      mushafLinesProvider.overrideWith((ref) => lines),
      quranRepositoryProvider.overrideWithValue(_Repository()),
      fullScreenProvider.overrideWith(_FullScreen.new),
      setAwakeProvider.overrideWithValue((value) async => awake.add(value)),
      todayProvider.overrideWithValue(() => today),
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
          home: const HomeScreen(),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  int current() => container.read(currentPageProvider);

  /// The middle of the first line of a verse on the screen.
  Offset verseOn(WidgetTester tester, int page, int verse) {
    final rect = tester.getRect(
      find.byWidgetPredicate((w) => w is MushafPage && w.page == page),
    );
    final center = lines.page(page).verses[verse].pieces.first.bounds.center;
    return rect.topLeft + center.scale(rect.width, rect.height);
  }

  Future<void> rightClick(WidgetTester tester, Offset at) async {
    await tester.tapAt(
      at,
      buttons: kSecondaryButton,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
  }

  List<String> copies(WidgetTester tester) {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    return copied;
  }

  group('the menu of a verse', () {
    for (final locale in AppLocale.values) {
      testWidgets('copies a held verse in $locale', (tester) async {
        final copied = copies(tester);
        // Aal Imran starts here
        await open(tester, phone, locale: locale);
        await tester.longPressAt(verseOn(tester, 50, 1));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text(t.bookmark), findsNothing);
        await tester.tap(find.text(t.copyAyah));
        await tester.pumpAndSettle();
        final text = index.verse(3, 2)!.text;
        expect(copied.single, '﴿$text﴾ [آل عمران: 2]');
        expect(find.text(t.copied), findsOneWidget);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      });
    }

    testWidgets('opens its tafsir', (tester) async {
      await open(tester, desktop);
      final verse = index.versesOn(50)[3];
      for (final i in [3, 2]) {
        await rightClick(tester, verseOn(tester, 50, i));
        await tester.tap(find.text(t.tafsir).last);
        await tester.pumpAndSettle();
        // The second time it is open already
        expect(container.read(homePanelProvider).panel, HomePanel.tafsir);
        expect(
          container.read(tafsirControllerProvider).index,
          index.verses.indexOf(verse) - (3 - i),
        );
      }
    });

    testWidgets('has the page too with the right button', (tester) async {
      final copied = copies(tester);
      await open(tester, desktop);
      // Above the text
      final page = tester.getRect(
        find.byWidgetPredicate((w) => w is MushafPage && w.page == 50),
      );
      await rightClick(tester, page.topCenter + const Offset(0, 5));
      expect(find.text(t.copyAyah), findsNothing);
      await tester.tap(find.text(t.copyPageNumber));
      await tester.pumpAndSettle();
      expect(copied, ['50']);
      await tester.pumpAndSettle(const Duration(seconds: 2));

      await rightClick(tester, verseOn(tester, 50, 0));
      expect(find.text(t.copyAyah), findsOneWidget);
      await tester.tap(find.text(t.bookmark));
      await tester.pumpAndSettle();
      expect(container.read(bookmarkControllerProvider), 50);
    });

    testWidgets('a tap still opens the bars', (tester) async {
      await open(tester, phone);
      await tester.tapAt(verseOn(tester, 50, 1));
      await tester.pumpAndSettle();
      expect(container.read(homeControllerProvider).isShowMenu, isTrue);
    });
  });

  for (final locale in AppLocale.values) {
    testWidgets('the slider goes from right to left in $locale',
        (tester) async {
      await open(tester, phone, locale: locale);
      container.read(homeControllerProvider.notifier).toggleMenu();
      await tester.pumpAndSettle();
      final slider = tester.getRect(find.byType(Slider));
      final drag =
          await tester.startGesture(Offset(slider.right - 40, slider.center.dy));
      await drag.moveTo(Offset(slider.left + 60, slider.center.dy));
      await tester.pump();
      // Only once it is let go
      expect(current(), 50);
      await drag.up();
      await tester.pumpAndSettle();
      expect(current(), greaterThan(450));
      expect(container.read(jumpControllerProvider)!.from, 50);
      await tester.tap(find.text(t.backToPage(n: 50)));
      await tester.pumpAndSettle();
      expect(current(), 50);
    });
  }

  testWidgets('full screen leaves only the pages', (tester) async {
    await open(tester, desktop);
    final toolbar = find.byType(HomeToolbar).hitTestable();
    expect(toolbar, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.f11);
    await tester.pumpAndSettle();
    expect(container.read(fullScreenProvider), isTrue);
    expect(toolbar, findsNothing);
    expect(tester.getRect(find.byType(MushafReader)).top, 0);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(800, 500));
    await mouse.moveTo(const Offset(800, 2));
    await tester.pumpAndSettle();
    expect(toolbar, findsOneWidget);
    await mouse.moveTo(const Offset(800, 40));
    await tester.pumpAndSettle();
    expect(toolbar, findsOneWidget);
    await mouse.moveTo(const Offset(800, 300));
    await tester.pumpAndSettle();
    expect(toolbar, findsNothing);
    await mouse.removePointer();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(container.read(fullScreenProvider), isFalse);
    expect(toolbar, findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  for (final locale in AppLocale.values) {
    testWidgets('a question mark lists the shortcuts in $locale',
        (tester) async {
      await open(tester, desktop, locale: locale);
      await tester.sendKeyEvent(LogicalKeyboardKey.slash, character: '?');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(t.shortcuts.title), findsWidgets);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text(t.shortcuts.title), findsNothing);
    }, variant: TargetPlatformVariant.desktop());
  }

  testWidgets('the screen stays on until nothing happens for a while',
      (tester) async {
    await open(tester, phone);
    expect(awake, [true]);
    await tester.pump(const Duration(minutes: 9));
    await tester.tapAt(const Offset(200, 400));
    await tester.pump(const Duration(minutes: 9));
    expect(awake, [true]);
    await tester.pump(const Duration(minutes: 2));
    expect(awake, [true, false]);
    await tester.tapAt(const Offset(200, 400));
    await tester.pumpAndSettle();
    expect(awake, [true, false, true]);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    expect(awake.last, isFalse);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(awake.last, isTrue);
    await tester.pumpWidget(const SizedBox());
    expect(awake.last, isFalse);
  });

  group('the daily wird', () {
    WirdState wird() => container.read(wirdProvider);

    testWidgets('counts the pages that were read', (tester) async {
      await open(tester, phone, saved: {'wirdDays': 30});
      expect(wird().goal, 21);
      await tester.pump(const Duration(seconds: 11));
      expect(wird().read, {50});

      // Passing by does not count, nor does the same page again
      final home = container.read(homeControllerProvider.notifier);
      for (final (page, seconds) in [(51, 3), (52, 11), (50, 11)]) {
        home.setCurrentPage(page);
        await tester.pump(Duration(seconds: seconds));
      }
      expect(wird().read, {50, 52});

      home.toggleMenu();
      await tester.pumpAndSettle();
      expect(find.text(t.wird.progress(n: 2, goal: 21)), findsOneWidget);

      today = DateTime(2026, 12, 31);
      home.setCurrentPage(53);
      await tester.pump(const Duration(seconds: 11));
      expect(wird().read, {53});
    });

    testWidgets('stays quiet without a goal', (tester) async {
      await open(tester, phone);
      await tester.pump(const Duration(seconds: 11));
      expect(wird().read, isEmpty);
      container.read(homeControllerProvider.notifier).toggleMenu();
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(WirdLine)).height, 0);
    });

    for (final locale in AppLocale.values) {
      testWidgets('fits in $locale', (tester) async {
        await open(
          tester,
          const Size(320, 568),
          locale: locale,
          saved: {'wirdDays': 30, 'bookmark': 3},
        );
        container.read(homeControllerProvider.notifier).toggleMenu();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.byType(WirdLine));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.text(t.wird.finishIn(n: 60)));
        await tester.pumpAndSettle();
        expect(wird().goal, 11);
      });
    }
  });
}

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/features/home/data/quran_data.dart';
import 'package:quran_app/features/home/domain/chapter_model.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/features/home/presentation/jump_controller.dart';
import 'package:quran_app/features/home/presentation/reader/reader_mode.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_provider.dart';
import 'package:quran_app/utils/constants.dart';
import 'package:quran_app/utils/quran_utils.dart';

final tafsirControllerProvider =
    NotifierProvider.autoDispose<TafsirController, TafsirState>(
  TafsirController.new,
);

/// Where the tafsir opens next, in place of the first verse of the page.
final tafsirStartProvider = Provider((ref) => TafsirStart());

class TafsirStart {
  int? index;

  /// The last verse that was read. It opens there again on the same page.
  int? last;

  /// Only counts once.
  int? take() {
    final taken = index;
    index = null;
    return taken;
  }
}

class TafsirController extends Notifier<TafsirState> {
  late PageController pageController;

  /// How many verses to load on each side of the current one.
  static const _ahead = 2;

  /// Keeps the verses around the current one loaded, so they show at once.
  final _loaded = <int, ProviderSubscription<Object?>>{};
  int _lastRequest = 0;

  @override
  TafsirState build() {
    // Not watched: going to another page must not lose the verse being read
    final currentPage = ref.read(currentPageProvider);
    final start = ref.read(tafsirStartProvider);
    final last = start.last;
    final isLastHere = last != null &&
        ref.read(visiblePagesProvider).contains(QuranUtils.pageOfVerse(last));
    final startingIndex = start.take() ??
        (isLastHere ? last : QuranUtils.firstVerseInPage(currentPage));
    start.last = startingIndex;
    pageController = PageController(initialPage: startingIndex);
    ref.onDispose(pageController.dispose);
    _loadAround(startingIndex);
    return TafsirState(startingIndex);
  }

  void onPageChanged(int index) {
    state = TafsirState(index);
    ref.read(tafsirStartProvider).last = index;
    _loadAround(index);
  }

  void _loadAround(int index) {
    final first = max(0, index - _ahead);
    final last = min(Constants.versesCount - 1, index + _ahead);
    for (var i = first; i <= last; i++) {
      _load(i);
    }
    _loaded.removeWhere((i, subscription) {
      final isFar = i < first || i > last;
      if (isFar) subscription.close();
      return isFar;
    });
  }

  void _load(int index) {
    _loaded[index] ??= ref.listen(verseTafsirProvider(index), (_, _) {});
  }

  /// Shows any verse. It is loaded first, unless that takes too long.
  Future<void> goToVerse(int index) async {
    final request = ++_lastRequest;
    if (index == state.index) return;
    if ((index - state.index).abs() == 1) {
      return index > state.index ? next() : previous();
    }

    _load(index);
    try {
      await ref
          .read(verseTafsirProvider(index).future)
          .timeout(const Duration(milliseconds: 300));
    } catch (_) {
      // The page of the verse shows the error, or that it is loading
    }
    if (ref.mounted && request == _lastRequest) {
      pageController.jumpToPage(index);
    }
  }

  /// Opens the page of the verse. If the tafsir covers it, the notice waits.
  void goToPage({required String label, bool isCovered = true}) {
    ref
        .read(jumpControllerProvider.notifier)
        .goTo(state.page, label: label, hold: isCovered);
  }

  void next() {
    pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void previous() {
    pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }
}

class TafsirState {
  final int index;

  TafsirState(this.index);

  /// The page where the verse starts.
  int get page => QuranUtils.pageOfVerse(index);

  (int, int) get chapterVerse {
    return QuranUtils.indexToChapterVerse(index + 1);
  }

  int get chapterNumber {
    return chapterVerse.$1;
  }

  ChapterModel get chapter {
    return QuranData.chapters[chapterNumber - 1];
  }

  int get verseNumber {
    return chapterVerse.$2;
  }
}

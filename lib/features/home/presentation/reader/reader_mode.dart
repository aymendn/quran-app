import 'dart:math';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/features/library/library_providers.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';

/// How the pages are shown.
enum ReaderMode {
  /// One whole page.
  page,

  /// Two facing pages, like an open mushaf: odd pages are on the right.
  spread,

  /// One page over the full width, which scrolls down.
  scroll;

  static const _minHeight = 480.0;
  static const _minSpreadWidth = 800.0;
  static const _minSpreadRatio = 1.1;

  /// The best one for the [space] left for the pages.
  factory ReaderMode.fit(Size space, {PageFit fit = PageFit.page}) {
    final isWide = space.width > space.height;
    if (isWide && (space.height < _minHeight || fit == PageFit.width)) {
      return scroll;
    }
    if (space.width >= _minSpreadWidth &&
        space.width >= space.height * _minSpreadRatio) {
      return spread;
    }
    return page;
  }

  int get pagesPerView => this == spread ? 2 : 1;

  /// Views count from 0, pages from 1.
  int viewOf(int page) => (page - 1) ~/ pagesPerView;

  int viewCount(int pageCount) => (pageCount / pagesPerView).ceil();

  /// In reading order. The last view may have one page only.
  List<int> pagesIn(int view, int pageCount) {
    final first = view * pagesPerView + 1;
    final last = min(first + pagesPerView - 1, pageCount);
    return [for (var page = first; page <= last; page++) page];
  }
}

/// What the reader prefers when the space is wider than a page.
enum PageFit {
  /// Whole pages, two if they fit.
  page,

  /// One large page that scrolls.
  width,
}

final pageFitProvider = NotifierProvider<PageFitController, PageFit>(
  PageFitController.new,
);

class PageFitController extends Notifier<PageFit> {
  SharedPreferencesService get _prefs => ref.read(sharedPreferencesProvider);

  @override
  PageFit build() =>
      PageFit.values.asNameMap()[_prefs.getPageFit()] ?? PageFit.page;

  void toggle() {
    state = state == PageFit.page ? PageFit.width : PageFit.page;
    _prefs.setPageFit(state.name);
  }
}

/// How the pages are shown now. The reader sets it from its size.
final readerModeProvider = NotifierProvider<ReaderModeHolder, ReaderMode>(
  ReaderModeHolder.new,
);

class ReaderModeHolder extends Notifier<ReaderMode> {
  @override
  ReaderMode build() => ReaderMode.page;

  void set(ReaderMode mode) => state = mode;
}

/// The pages on the screen, in reading order.
final visiblePagesProvider = Provider<List<int>>((ref) {
  final page = ref.watch(currentPageProvider);
  final mode = ref.watch(readerModeProvider);
  if (mode.pagesPerView == 1) return [page];
  final count = ref.watch(activeRiwayahProvider)?.pageCount ?? page + 1;
  return mode.pagesIn(mode.viewOf(page), count);
});

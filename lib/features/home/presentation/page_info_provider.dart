import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/features/home/presentation/reader/reader_mode.dart';
import 'package:quran_app/features/search/data/quran_index_provider.dart';
import 'package:quran_app/features/search/domain/quran_index.dart';

/// What is on a page, in the numbering of the riwayah.
class PageInfo {
  const PageInfo._({
    required this.first,
    required this.last,
    required this.quarter,
  });

  /// Null if no verse starts on [page], or up to [lastPage].
  static PageInfo? of(QuranIndex index, int page, {int? lastPage}) {
    final verses = [
      for (var i = page; i <= (lastPage ?? page); i++) ...index.versesOn(i),
    ];
    if (verses.isEmpty) return null;
    return PageInfo._(
      first: verses.first,
      last: verses.last,
      quarter: index.quarterAt(page),
    );
  }

  final IndexedVerse first;
  final IndexedVerse last;

  /// Read at the top of the page, from 0.
  final int quarter;

  int get juz => quarter ~/ QuranIndex.quartersInJuz + 1;
  int get hizb => quarter ~/ QuranIndex.quartersInHizb + 1;

  /// How many quarters of the [hizb] came before, 0 to 3.
  int get part => quarter % QuranIndex.quartersInHizb;

  bool get hasManySurahs => first.surah != last.surah;
}

/// About the pages on the screen. Null until the index is loaded.
final pageInfoProvider = Provider<PageInfo?>((ref) {
  final pages = ref.watch(visiblePagesProvider);
  final index = ref.watch(quranIndexProvider).value;
  if (index == null) return null;
  return PageInfo.of(index, pages.first, lastPage: pages.last);
});

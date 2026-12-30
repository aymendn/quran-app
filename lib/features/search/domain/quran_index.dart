import 'package:quran_app/features/search/domain/search_text.dart';

/// Every verse of a riwayah with its place in the mushaf, and where the
/// quarters start. Hafs and Warsh number the verses differently, and don't
/// always start the quarters at the same verse.
class QuranIndex {
  QuranIndex._(this.verses, this.quarters)
      : _firstOfSurah = [
          for (final (i, verse) in verses.indexed)
            if (verse.ayah == 1) i,
          verses.length,
        ];

  /// Reads a file made by `tool/build_quran_index.py`.
  factory QuranIndex.parse(String source) {
    final verses = <IndexedVerse>[];
    final quarters = <IndexedVerse>[];
    for (final line in source.split('\n')) {
      if (line.isEmpty) continue;
      final [surah, ayah, page, quarter, text, search] = line.split('\t');
      final verse = IndexedVerse(
        surah: int.parse(surah),
        ayah: int.parse(ayah),
        page: int.parse(page),
        text: text,
        search: search,
      );
      verses.add(verse);
      if (quarter.isNotEmpty) quarters.add(verse);
    }
    return QuranIndex._(verses, quarters);
  }

  static const juzCount = 30;
  static const quartersInJuz = 8;
  static const quartersInHizb = 4;

  final List<IndexedVerse> verses;

  /// The first verse of each of the 240 quarters.
  final List<IndexedVerse> quarters;
  final List<int> _firstOfSurah;

  int get pageCount => verses.last.page;
  int get hizbCount => quarters.length ~/ quartersInHizb;

  int ayahCount(int surah) => _firstOfSurah[surah] - _firstOfSurah[surah - 1];

  IndexedVerse? verse(int surah, int ayah) {
    if (surah < 1 || surah >= _firstOfSurah.length) return null;
    if (ayah < 1 || ayah > ayahCount(surah)) return null;
    return verses[_firstOfSurah[surah - 1] + ayah - 1];
  }

  Iterable<IndexedVerse> surah(int surah) =>
      verses.getRange(_firstOfSurah[surah - 1], _firstOfSurah[surah]);

  IndexedVerse juz(int juz) => quarters[(juz - 1) * quartersInJuz];
  IndexedVerse hizb(int hizb) => quarters[(hizb - 1) * quartersInHizb];

  /// The verses that start on [page].
  List<IndexedVerse> versesOn(int page) =>
      verses.where((verse) => verse.page == page).toList();

  /// The first verse that starts on [page], or before it if none does.
  IndexedVerse firstOnPage(int page) =>
      verses.where((verse) => verse.page >= page).firstOrNull ?? verses.last;

  /// Which of the [quarters] is being read at the top of [page], from 0.
  int quarterAt(int page) {
    final first = firstOnPage(page);
    return quarters.lastIndexWhere((verse) =>
        verse.surah < first.surah ||
        verse.surah == first.surah && verse.ayah <= first.ayah);
  }
}

class IndexedVerse {
  IndexedVerse({
    required this.surah,
    required this.ayah,
    required this.page,
    required this.text,
    required String search,
  })  : _search = search,
        plain = search.replaceAll('_', ' '),
        loose = loosenArabic(search.replaceAll('_', ''));

  final int surah;
  final int ayah;
  final int page;

  /// As written in the mushaf.
  final String text;

  /// One item for each word of [text]. `_` joins words that the mushaf writes
  /// as one, like يا_ايها.
  final String _search;

  /// Without vowels, see [normalizeArabic].
  final String plain;

  /// See [loosenArabic].
  final String loose;

  List<String> get words => text.split(' ');
  List<String> get plainWords => _search.split(' ');
  List<String> get looseWords => loose.split(' ');
}

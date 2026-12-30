import 'package:quran_app/features/home/data/quran_data.dart';
import 'package:quran_app/features/home/domain/chapter_model.dart';
import 'package:quran_app/features/search/domain/quran_index.dart';
import 'package:quran_app/features/search/domain/search_text.dart';
import 'package:quran_app/features/search/domain/surah_names.dart';

enum PlaceType { surah, ayah, page, juz, hizb, famous }

/// Somewhere to go directly, like a page or a juz.
class Place {
  const Place(this.type, this.number, this.verse, {this.name});

  final PlaceType type;
  final int number;

  /// Where it starts.
  final IndexedVerse verse;

  /// Of a famous verse.
  final ({String arabic, String english})? name;

  ChapterModel get chapter => QuranData.chapters[verse.surah - 1];
}

class SearchResults {
  const SearchResults({
    this.places = const [],
    this.surahs = const [],
    this.verses = const [],
    this.missingAyah,
  });

  static const empty = SearchResults();

  final List<Place> places;

  /// Best match first.
  final List<ChapterModel> surahs;

  /// Best match first, then in the order of the mushaf.
  final List<VerseMatch> verses;

  /// The surah that was asked for an ayah it doesn't have.
  final ChapterModel? missingAyah;

  bool get isEmpty => places.isEmpty && surahs.isEmpty && verses.isEmpty;
}

class VerseMatch {
  const VerseMatch(this.verse, this._query, {required this._loose});

  final IndexedVerse verse;
  final List<String> _query;
  final bool _loose;

  /// Which of the words of the verse to highlight.
  Set<int> get highlights {
    // A word of the mushaf can hold two typed ones, like يا_ايها
    final words = <(String, int)>[
      for (final (i, word)
          in (_loose ? verse.looseWords : verse.plainWords).indexed)
        for (final part in word.split('_')) (part, i),
    ];

    final phrase = <int>{};
    for (var i = 0; i + _query.length <= words.length; i++) {
      final found = _query.indexed.every((typed) {
        final word = words[i + typed.$1].$1;
        return typed.$1 == _query.length - 1
            ? word.startsWith(typed.$2)
            : word == typed.$2;
      });
      if (found) {
        phrase.addAll([for (var j = 0; j < _query.length; j++) words[i + j].$2]);
      }
    }
    if (phrase.isNotEmpty) return phrase;

    Set<int> where(bool Function(String word) test) => {
          for (final (word, i) in words)
            if (test(word)) i,
        };
    return {
      for (final typed in _query)
        ...[
          where((word) => word == typed),
          where((word) => word.startsWith(typed)),
          where((word) => word.contains(typed)),
        ].firstWhere((found) => found.isNotEmpty, orElse: () => const {}),
    };
  }
}

/// Finds surahs, verses, pages, juz and hizb from whatever is typed.
class QuranSearch {
  QuranSearch(this.index);

  final QuranIndex index;
  static final _surahs = [
    for (final chapter in QuranData.chapters) SurahNames(chapter),
  ];

  /// [currentSurah] is the one being read, to go to one of its verses by number.
  SearchResults search(String query, {int? currentSurah}) {
    final text = westernDigits(query).trim();
    if (text.isEmpty) return SearchResults.empty;

    if (RegExp(r'\d').hasMatch(text)) return _byNumber(text, currentSurah);

    return SearchResults(
      places: [..._famous(text), ?_juzByName(text)],
      surahs: _findSurahs(text).map((match) => match.chapter).toList(),
      verses: _findVerses(text),
    );
  }

  // NUMBERS

  static final _numberOnly = RegExp(r'^\d+$');
  static final _reference = RegExp(r'^(\d+)[\s:/.,،\-]+(\d+)$');
  static final _named = RegExp(r'^(\D+?)[\s:/.,،\-]*(\d+)$');

  static const _kinds = {
    PlaceType.page: ['صفحه', 'الصفحه', 'ص', 'page', 'p', 'pg'],
    PlaceType.juz: ['جزء', 'جز', 'الجز', 'juz', 'juzz', 'part', 'j'],
    PlaceType.hizb: ['حزب', 'الحزب', 'hizb', 'h'],
    PlaceType.surah: ['سوره', 'السوره', 'surah', 'sura', 'surat', 'chapter'],
    PlaceType.ayah: ['ايه', 'الايه', 'ayah', 'aya', 'ayat', 'verse', 'v'],
  };

  SearchResults _byNumber(String text, int? currentSurah) {
    if (_numberOnly.hasMatch(text)) {
      final number = int.tryParse(text) ?? 0;
      return SearchResults(places: [
        ?_place(PlaceType.surah, number),
        ?_place(PlaceType.page, number),
        ?_place(PlaceType.juz, number),
        ?_place(PlaceType.hizb, number),
        if (currentSurah != null) ?_ayah(currentSurah, number),
      ]);
    }

    if (_reference.firstMatch(text) case final match?) {
      return _ayahOf(
        [int.tryParse(match[1]!) ?? 0],
        int.tryParse(match[2]!) ?? 0,
      );
    }

    final match = _named.firstMatch(text);
    if (match == null) return SearchResults.empty;
    final name = match[1]!.trim();
    final number = int.tryParse(match[2]!) ?? 0;

    final kind = _kindOf(name);
    if (kind == PlaceType.ayah) {
      return currentSurah == null
          ? SearchResults.empty
          : _ayahOf([currentSurah], number);
    }
    if (kind != null) {
      return SearchResults(places: [?_place(kind, number)]);
    }

    // البقرة آية 255
    final ayahWord = RegExp(
      r'\s+(آية|اية|أية|الآية|الاية|ayah?|ayat|verse|v)$',
      caseSensitive: false,
    );
    final matches = _findSurahs(name.replaceFirst(ayahWord, ''));
    if (matches.isEmpty) return SearchResults.empty;
    final best = matches.first.score;
    return _ayahOf(
      [
        for (final match in matches)
          if (match.score == best) match.chapter.id,
      ].take(4).toList(),
      number,
    );
  }

  static PlaceType? _kindOf(String word) {
    final arabic = normalizeArabic(word);
    final typed = arabic.isEmpty
        ? word.toLowerCase().replaceAll(RegExp('[^a-z]'), '')
        : arabic;
    for (final MapEntry(:key, :value) in _kinds.entries) {
      if (value.any(
        (name) => name == typed || arabic == normalizeArabic(name) && arabic != '',
      )) {
        return key;
      }
    }
    return null;
  }

  SearchResults _ayahOf(List<int> surahs, int number) {
    final places = [for (final surah in surahs) ?_ayah(surah, number)];
    final surah = surahs.first;
    final known = surah >= 1 && surah <= QuranData.chapters.length;
    return SearchResults(
      places: places,
      missingAyah:
          places.isEmpty && known ? QuranData.chapters[surah - 1] : null,
    );
  }

  Place? _ayah(int surah, int number) => switch (index.verse(surah, number)) {
        final verse? => Place(PlaceType.ayah, number, verse),
        null => null,
      };

  Place? _place(PlaceType type, int number) {
    final (count, start) = switch (type) {
      PlaceType.surah => (
          QuranData.chapters.length,
          (int n) => index.verse(n, 1)!,
        ),
      PlaceType.page => (index.pageCount, index.firstOnPage),
      PlaceType.juz => (QuranIndex.juzCount, index.juz),
      PlaceType.hizb => (index.hizbCount, index.hizb),
      _ => (0, index.juz),
    };
    if (number < 1 || number > count) return null;
    return Place(type, number, start(number));
  }

  // NAMES

  List<({ChapterModel chapter, int score})> _findSurahs(String text) {
    List<({ChapterModel chapter, int score})> find(
      int? Function(SurahNames names) match,
    ) {
      final found = [
        for (final names in _surahs)
          if (match(names) case final score?)
            (chapter: names.chapter, score: score),
      ];
      // List.sort may reorder equal items
      found.sort((a, b) => a.score != b.score
          ? a.score - b.score
          : a.chapter.id - b.chapter.id);
      return found;
    }

    final found = find((names) => names.match(text));
    if (found.isNotEmpty) return found;
    return find((names) => names.matchConsonants(text));
  }

  Iterable<Place> _famous(String text) sync* {
    final arabic = normalizeArabic(text);
    final latin = normalizeLatin(text);
    if (arabic.length < 5 && latin.length < 5) return;

    for (final famous in famousVerses) {
      final name = normalizeArabic(famous.arabic);
      final found = arabic.isNotEmpty
          ? name.startsWith(arabic) || name.split(' ').last == arabic
          : famous.names.any((name) => normalizeLatin(name).startsWith(latin));
      if (!found) continue;

      final verse = index
          .surah(famous.surah)
          .where((verse) => verse.plain.startsWith(famous.start))
          .firstOrNull;
      if (verse != null) {
        yield Place(
          PlaceType.famous,
          verse.ayah,
          verse,
          name: (arabic: famous.arabic, english: famous.english),
        );
      }
    }
  }

  /// جزء عم, جزء تبارك: by the first words of the juz.
  Place? _juzByName(String text) {
    final match =
        RegExp('^(?:ال)?جز (.+)').firstMatch(normalizeArabic(text));
    if (match == null) return null;
    for (var juz = 1; juz <= QuranIndex.juzCount; juz++) {
      if (index.juz(juz).plain.startsWith(match[1]!)) {
        return _place(PlaceType.juz, juz);
      }
    }
    return null;
  }

  // TEXT

  List<VerseMatch> _findVerses(String text) {
    final query = normalizeArabic(text);
    if (query.replaceAll(' ', '').length < 2) return const [];

    final found = _rank(query, (verse) => verse.plain);
    if (found.isNotEmpty) return _matches(found, query, loose: false);

    final loose = loosenArabic(query);
    if (loose.replaceAll(' ', '').length < 2) return const [];
    return _matches(_rank(loose, (verse) => verse.loose), loose, loose: true);
  }

  List<VerseMatch> _matches(
    List<IndexedVerse> verses,
    String query, {
    required bool loose,
  }) {
    final words = query.split(' ');
    return [for (final verse in verses) VerseMatch(verse, words, loose: loose)];
  }

  List<IndexedVerse> _rank(
    String query,
    String Function(IndexedVerse verse) textOf,
  ) {
    final words = query.split(' ');
    final groups = List.generate(6, (_) => <IndexedVerse>[]);
    for (final verse in index.verses) {
      final text = ' ${textOf(verse)} ';
      if (!words.every(text.contains)) continue;

      final group = text.length == query.length + 2 && text.contains(query)
          ? 0 // the whole verse
          : text.startsWith(' $query ')
              ? 1 // its first words
              : text.contains(' $query ')
                  ? 2 // the exact words
                  : text.contains(' $query')
                      ? 3 // the last word is not finished
                      : words.every((word) => text.contains(' $word '))
                          ? 4 // the same words in another order
                          : 5; // parts of words
      groups[group].add(verse);
    }
    return [for (final group in groups) ...group];
  }
}

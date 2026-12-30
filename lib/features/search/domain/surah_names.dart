import 'package:quran_app/features/home/domain/chapter_model.dart';
import 'package:quran_app/features/search/domain/search_text.dart';

/// Other names people use for a surah.
const _otherNames = {
  1: ['أم الكتاب', 'السبع المثاني', 'الحمد'],
  9: ['براءة'],
  17: ['بني إسرائيل'],
  32: ['الم السجدة'],
  40: ['المؤمن'],
  41: ['حم السجدة'],
  47: ['القتال'],
  67: ['تبارك'],
  76: ['الدهر', 'هل أتى'],
  78: ['عم', 'عم يتساءلون'],
  94: ['الانشراح'],
  96: ['اقرأ'],
  98: ['لم يكن'],
  99: ['الزلزال'],
  111: ['تبت', 'اللهب'],
  112: ['التوحيد', 'قل هو الله أحد'],
};

/// Verses known by a name. Found by their first words, because their numbers
/// depend on the riwayah.
const famousVerses = [
  (
    arabic: 'آية الكرسي',
    english: 'Ayat al-Kursi',
    names: ['ayat al kursi', 'ayatul kursi', 'throne verse'],
    surah: 2,
    start: 'الله لا اله الا هو الحي القيوم',
  ),
  (
    arabic: 'آية الدين',
    english: 'Ayat ad-Dayn',
    names: ['ayat ad dayn', 'verse of debt'],
    surah: 2,
    start: 'يا ايها الذين امنوا اذا تداينتم',
  ),
  (
    arabic: 'خواتيم البقرة',
    english: 'End of Al-Baqarah',
    names: ['end of al baqarah', 'last verses of baqarah'],
    surah: 2,
    start: 'امن الرسول',
  ),
  (
    arabic: 'آية النور',
    english: 'Ayat an-Nur',
    names: ['ayat an nur', 'verse of light'],
    surah: 24,
    start: 'الله نور السماوات',
  ),
];

/// The names of a surah, ready to be compared with what was typed.
class SurahNames {
  SurahNames(this.chapter)
      : _arabic = [
          for (final name in [
            chapter.arabicName,
            ...?_otherNames[chapter.id],
          ])
            normalizeArabic(name),
        ],
        _latin = normalizeLatin(chapter.simpleName),
        _meaning = [
          normalizeLatin(chapter.englishNameTranslation),
          for (final word in chapter.englishNameTranslation.split(' '))
            if (word.length > 3) normalizeLatin(word),
        ];

  final ChapterModel chapter;
  final List<String> _arabic;
  final String _latin;
  final List<String> _meaning;

  /// How well [query] matches, 0 being the best, or null if it doesn't.
  int? match(String query) {
    final arabic = normalizeArabic(query)
        .replaceFirst(RegExp('^سوره? ?(?=.)'), '');
    if (arabic.isNotEmpty) return _matchArabic(arabic);

    final latin = normalizeLatin(query);
    if (latin.isEmpty) return null;
    if (_latin == latin) return 0;
    if (_latin.startsWith(latin)) return 1;
    if (_meaning.any((word) => word.startsWith(latin))) return 2;
    if (latin.length > 2 && _latin.contains(latin)) return 3;
    return null;
  }

  int? _matchArabic(String query) {
    int? best;
    for (final name in _arabic) {
      final bare = _withoutArticle(name);
      final score = name == query || bare == query
          ? 0
          : name.startsWith(query) || bare.startsWith(query)
              ? 1
              : query.length > 1 && name.contains(query)
                  ? 3
                  : null;
      if (score != null && (best == null || score < best)) best = score;
    }
    return best;
  }

  /// A second try for Latin letters, when nothing else matches.
  int? matchConsonants(String query) {
    final typed = latinConsonants(normalizeLatin(query));
    if (typed.length < 2) return null;
    final name = latinConsonants(_latin);
    if (name == typed) return 0;
    return name.startsWith(typed) ? 1 : null;
  }

  static String _withoutArticle(String name) =>
      name.startsWith('ال') && name.length > 3 ? name.substring(2) : name;
}

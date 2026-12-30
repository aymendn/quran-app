import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/features/home/data/quran_data.dart';
import 'package:quran_app/features/search/domain/quran_index.dart';
import 'package:quran_app/features/search/domain/quran_search.dart';
import 'package:quran_app/features/search/domain/search_text.dart';

QuranIndex load(String name) =>
    QuranIndex.parse(File('assets/quran/$name.txt').readAsStringSync());

void main() {
  final hafs = load('hafs');
  final warsh = load('warsh');
  final search = QuranSearch(hafs);

  String ref(IndexedVerse verse) => '${verse.surah}:${verse.ayah}';
  List<String> verses(String query, [QuranSearch? inSearch]) => [
        for (final match in (inSearch ?? search).search(query).verses)
          ref(match.verse),
      ];
  List<int> surahs(String query) =>
      [for (final chapter in search.search(query).surahs) chapter.id];
  List<String> places(String query, {int? currentSurah}) => [
        for (final place
            in search.search(query, currentSurah: currentSurah).places)
          '${place.type.name} ${place.number} p${place.verse.page}',
      ];
  String highlighted(String query, [QuranSearch? inSearch]) {
    final match = (inSearch ?? search).search(query).verses.first;
    final words = match.verse.words;
    return match.highlights.map((i) => words[i]).join(' ');
  }

  group('index', () {
    test('has every verse and page of both riwayahs', () {
      expect(hafs.verses, hasLength(6236));
      expect(warsh.verses, hasLength(6214));
      for (final index in [hafs, warsh]) {
        expect(index.quarters, hasLength(240));
        expect({for (final verse in index.verses) verse.page}, hasLength(604));
        for (final verse in index.verses) {
          expect(verse.words.length, verse.plainWords.length,
              reason: ref(verse));
        }
      }
      for (final chapter in QuranData.chapters) {
        expect(hafs.ayahCount(chapter.id), chapter.numberOfAyahs);
        expect(hafs.verse(chapter.id, 1)!.page, chapter.firstPage);
        expect(warsh.verse(chapter.id, 1)!.page, chapter.firstPage);
      }
    });

    test('knows where the quarters start', () {
      expect(ref(hafs.juz(2)), '2:142');
      expect(ref(warsh.juz(2)), '2:141');
      expect(ref(hafs.juz(30)), '78:1');
      expect(ref(hafs.hizb(60)), '87:1');
      expect(hafs.quarterAt(1), 0);
      expect(hafs.quarterAt(604), 239);
    });
  });

  group('numbers', () {
    test('a number is a surah, a page, a juz and a hizb', () {
      expect(places('18'),
          ['surah 18 p293', 'page 18 p18', 'juz 18 p342', 'hizb 18 p173']);
      expect(places('١٨'), places('18'));
      expect(places('300', currentSurah: 2), ['page 300 p300']);
      expect(places('255', currentSurah: 2), ['page 255 p255', 'ayah 255 p42']);
      expect(places('0'), isEmpty);
      expect(places('99999999999999999999'), isEmpty);
    });

    test('with a word before it', () {
      for (final query in ['صفحة 50', 'ص50', 'page 50', 'p50', 'صفحة ٥٠']) {
        expect(places(query), ['page 50 p50'], reason: query);
      }
      for (final query in ['جزء 30', 'الجزء ٣٠', 'juz 30']) {
        expect(places(query), ['juz 30 p582'], reason: query);
      }
      expect(places('حزب 60'), ['hizb 60 p591']);
      expect(places('سورة 18'), ['surah 18 p293']);
      expect(places('آية 10', currentSurah: 18), ['ayah 10 p294']);
    });

    test('an ayah of a surah', () {
      for (final query in [
        '2:255',
        '2 255',
        '٢:٢٥٥',
        'البقرة 255',
        'البقره ٢٥٥',
        'بقرة 255',
        'سورة البقرة آية 255',
        'baqarah 255',
        'al-baqara 255',
        'Al Baqarah ayah 255',
      ]) {
        expect(places(query), ['ayah 255 p42'], reason: query);
      }
      final missing = search.search('البقرة 300');
      expect(missing.places, isEmpty);
      expect(missing.missingAyah!.id, 2);
      expect(search.search('200:1').missingAyah, isNull);
    });
  });

  group('names', () {
    test('Arabic', () {
      expect(surahs('الكهف'), [18]);
      expect(surahs('كهف'), [18]);
      expect(surahs('سورة الكهف'), [18]);
      expect(surahs('ٱلۡكَهۡف'), [18]);
      expect(surahs('يس').first, 36);
      expect(surahs('ق').first, 50);
      expect(surahs('نور').first, 24);
      expect(surahs('براءة').first, 9);
      expect(surahs('ال عمران'), [3]);
    });

    test('Latin, however it is spelled', () {
      for (final MapEntry(:key, :value) in {
        'kahf': 18,
        'Al-Kahf': 18,
        'yaseen': 36,
        'yasin': 36,
        'yacine': 36,
        'fatiha': 1,
        'fateha': 1,
        'El Baqara': 2,
        'moulk': 67,
        'youssef': 12,
        'the cow': 2,
        'cave': 18,
      }.entries) {
        expect(surahs(key), isNotEmpty, reason: key);
        expect(surahs(key).first, value, reason: key);
      }
    });

    test('famous verses and juz', () {
      expect(places('آية الكرسي'), ['famous 255 p42']);
      expect(places('ayat al kursi'), ['famous 255 p42']);
      expect(places('الكرسي'), ['famous 255 p42']);
      expect(QuranSearch(warsh).search('آية الكرسي').places.single.number, 253);
      expect(places('جزء عم'), ['juz 30 p582']);
      expect(places('جزء تبارك'), ['juz 29 p562']);
    });
  });

  group('text', () {
    test('ignores vowels, hamza and spelling', () {
      expect(verses('الله لا إله إلا هو الحي القيوم'), ['3:2', '2:255']);
      expect(verses('ٱلۡحَمۡدُ لِلَّهِ رَبِّ ٱلۡعَٰلَمِينَ').first, '1:2');
      expect(verses('يأيها الناس اتقوا ربكم'), contains('4:1'));
      expect(verses('يا ايها الناس اتقوا ربكم'), contains('4:1'));
      expect(verses('السموات'), isNotEmpty);
      expect(verses('الرحمان علي العرش استوي').first, '20:5');
      expect(verses('اقيموا ٱلصَّلَوٰةَ'), isNotEmpty);
    });

    test('puts the best matches first', () {
      final found = verses('الرحمن');
      // the whole verse, then those that start with it
      expect(found.take(3), ['55:1', '1:3', '20:5']);
      expect(found.toSet(), hasLength(found.length));

      // the words in another order still find the verse
      expect(verses('القيوم الحي').toSet(), {'2:255', '3:2'});
    });

    test('does not take the basmalah for the first verse of every surah', () {
      expect(verses('بسم الله الرحمن الرحيم'), ['1:1', '27:30']);
    });

    test('finds nothing for nonsense', () {
      expect(search.search('زظزظ').isEmpty, isTrue);
      expect(search.search('xqzw').isEmpty, isTrue);
      expect(search.search('!?').isEmpty, isTrue);
      expect(search.search('   ').isEmpty, isTrue);
      expect(search.search('؟ 5 ؟').isEmpty, isTrue);
    });

    test('highlights the words of the mushaf', () {
      expect(normalizeArabic(highlighted('الحي القيوم')), 'الحي القيوم');
      expect(normalizeArabic(highlighted('يا ايها الناس')), 'يايها الناس');
      expect(normalizeArabic(highlighted('الرحمان')), 'الرحمن');
    });

    test('works with Warsh spelling and numbers', () {
      final inWarsh = QuranSearch(warsh);
      expect(verses('ملك يوم الدين', inWarsh), ['1:3']);
      expect(verses('مالك يوم الدين', inWarsh), ['1:3']);
      expect(verses('الذين يؤمنون بالغيب', inWarsh).first, '2:2');
      expect(normalizeArabic(highlighted('يؤمنون بالغيب', inWarsh)),
          'يومنون بالغيب');
    });

    test('is fast enough to run on every letter', () {
      final watch = Stopwatch()..start();
      for (final query in ['ال', 'الل', 'الله', 'الله ل', 'زظزظ']) {
        search.search(query);
      }
      expect(watch.elapsedMilliseconds / 5, lessThan(60));
    });
  });
}

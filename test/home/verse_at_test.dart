import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/features/home/presentation/reader/verse_at.dart';
import 'package:quran_app/features/memorize/domain/page_lines.dart';
import 'package:quran_app/features/search/domain/quran_index.dart';

void main() {
  String read(String name) => File('assets/quran/$name.txt').readAsStringSync();
  final hafs = QuranIndex.parse(read('hafs'));
  final warsh = QuranIndex.parse(read('warsh'));

  for (final (name, index) in [('hafs', hafs), ('warsh', warsh)]) {
    test('finds every verse of $name where it is written', () {
      final lines = MushafLines.parse(read('${name}_lines'));
      final found = <IndexedVerse>{};
      for (var page = 1; page <= 604; page++) {
        IndexedVerse? last;
        for (final part in lines.page(page).verses) {
          for (final piece in part.pieces) {
            final match = verseAt(
              piece.bounds.center,
              page: page,
              lines: lines.page(page),
              index: index,
            )!;
            expect(match.part, part, reason: 'page $page');
            last = match.verse;
            found.add(match.verse);
          }
        }
        expect(last, index.versesOn(page).last, reason: 'page $page');
      }
      expect(found.length, index.verses.length);
    });
  }

  test('finds nothing outside of the text', () {
    final page = MushafLines.parse(read('hafs_lines')).page(1);
    expect(
      verseAt(const Offset(.5, .02), page: 1, lines: page, index: hafs),
      isNull,
    );
  });

  test('finds the verses of Warsh in Hafs', () {
    (int, int) place(int surah, int ayah) {
      final match = hafs.verses[hafsIndexOf(
        warsh.verse(surah, ayah)!,
        index: warsh,
        hafs: hafs,
      )];
      return (match.surah, match.ayah);
    }

    expect(place(1, 1), (1, 2));
    expect(place(1, 7), (1, 7));
    // Warsh joins the first two
    expect(place(2, 1), (2, 1));
    expect(place(2, 2), (2, 3));
    expect(place(27, 34), (27, 33));
    expect(place(114, 1), (114, 1));

    // Letters that differ between the two are left out
    String plain(String word) =>
        word.replaceAll(RegExp('[_اويىءئؤأإآةه]'), '');
    var others = 0;
    for (final verse in warsh.verses) {
      final match =
          hafs.verses[hafsIndexOf(verse, index: warsh, hafs: hafs)];
      expect(match.surah, verse.surah);
      final words = match.plainWords.map(plain).toSet();
      if (!verse.plainWords.take(3).map(plain).any(words.contains)) others++;
    }
    expect(others, lessThan(5));
  });

  test('a verse of Hafs is itself', () {
    expect(hafsIndexOf(hafs.verses[300], index: hafs, hafs: hafs), 300);
  });
}

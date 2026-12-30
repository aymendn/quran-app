import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/features/memorize/domain/page_lines.dart';
import 'package:quran_app/features/search/domain/quran_index.dart';

void main() {
  // The verses that go on to the next page, by the page they start on
  const split = {
    'hafs': <int>[],
    'warsh': [85, 317, 354, 355],
  };

  for (final MapEntry(key: riwayah, value: splitOn) in split.entries) {
    group(riwayah, () {
      final lines = MushafLines.parse(
        File('assets/quran/${riwayah}_lines.txt').readAsStringSync(),
      );
      final index = QuranIndex.parse(
        File('assets/quran/$riwayah.txt').readAsStringSync(),
      );

      test('every page has its verses', () {
        expect(lines.pageCount, 604);
        for (var page = 1; page <= 604; page++) {
          expect(
            lines.page(page).verses.length,
            index.versesOn(page).length + (splitOn.contains(page - 1) ? 1 : 0),
            reason: 'page $page',
          );
        }
      });

      test('the verses and the lines cover the same text', () {
        for (var page = 1; page <= 604; page++) {
          final PageLines(:verses, lines: rows) = lines.page(page);
          expect(rows.length, inInclusiveRange(6, 15), reason: 'page $page');
          expect(
            verses.expand((verse) => verse.pieces).toList(),
            rows.expand((row) => row.pieces).toList(),
            reason: 'page $page',
          );
        }
      });

      test('the pieces are on the page and don\'t overlap', () {
        for (var page = 1; page <= 604; page++) {
          for (final row in lines.page(page).lines) {
            for (final (i, piece) in row.pieces.indexed) {
              final Rect(:left, :right, :top, :bottom) = piece.bounds;
              expect(left, greaterThanOrEqualTo(0), reason: 'page $page');
              expect(right, lessThanOrEqualTo(1), reason: 'page $page');
              expect(bottom - top, inInclusiveRange(.03, .1),
                  reason: 'page $page');
              if (i == 0) continue;
              expect(right, lessThan(row.pieces[i - 1].left),
                  reason: 'page $page');
            }
          }
        }
      });
    });
  }

  test('fits images with a border', () {
    final source = File('assets/quran/warsh_lines.txt').readAsStringSync();
    final plain = MushafLines.parse(source).page(3).verses.first.pieces.first;
    final bordered = MushafLines.parse(source, scaleX: .9, shiftX: .05)
        .page(3)
        .verses
        .first
        .pieces
        .first;
    expect(bordered.left, moreOrLessEquals(plain.left * .9 + .05));
    expect(bordered.bounds.top, plain.bounds.top);
  });
}

import 'dart:math';
import 'dart:ui';

import 'package:quran_app/features/memorize/domain/page_lines.dart';
import 'package:quran_app/features/search/domain/quran_index.dart';

typedef VerseOnPage = ({IndexedVerse verse, PagePart part});

/// The verse at [point] of a page, which goes from 0 to 1. A little beside it
/// is fine, as on the marker at its end.
VerseOnPage? verseAt(
  Offset point, {
  required int page,
  required PageLines lines,
  required QuranIndex index,
}) {
  const reach = .07;
  var nearest = reach;
  int? found;
  for (final (i, part) in lines.verses.indexed) {
    for (final piece in part.pieces) {
      final bounds = piece.bounds;
      if (point.dy < bounds.top || point.dy >= bounds.bottom) continue;
      final distance = point.dx < bounds.left
          ? bounds.left - point.dx
          : point.dx > bounds.right
              ? point.dx - bounds.right
              : 0.0;
      // The marker belongs to the verse before it, which is found first
      if (distance < nearest) (nearest, found) = (distance, i);
    }
  }
  if (found == null) return null;

  final verses = index.versesOn(page);
  // The end of a verse from the page before comes first
  final carried = lines.verses.length - verses.length;
  final verse = found < carried
      ? index.verses.lastWhere((verse) => verse.page < page)
      : verses[found - carried];
  return (verse: verse, part: lines.verses[found]);
}

/// Where [verse] is in [hafs], counted from 0 over the whole Quran. The tafsirs
/// count like this. Other riwayat split the verses differently, but have the
/// same words within one or two, so the place of its first words is enough.
int hafsIndexOf(
  IndexedVerse verse, {
  required QuranIndex index,
  required QuranIndex hafs,
}) {
  if (identical(index, hafs)) return index.verses.indexOf(verse);
  int count(IndexedVerse verse) => verse.plainWords.length;

  int total(Iterable<IndexedVerse> verses) =>
      verses.fold(0, (sum, verse) => sum + count(verse));

  final surah = index.surah(verse.surah);
  var words = total(surah.takeWhile((other) => other.ayah < verse.ayah));
  // What only Hafs has: the basmalah of Al-Fatihah, or a word written as two.
  // Without it, the first word could still be in the verse before.
  if (verse.surah == 1 || verse.ayah > 1) {
    words += max(0, total(hafs.surah(verse.surah)) - total(surah));
  }

  late IndexedVerse match;
  for (final other in hafs.surah(verse.surah)) {
    match = other;
    words -= count(other);
    if (words < 0) break;
  }
  return hafs.verses.indexOf(match);
}

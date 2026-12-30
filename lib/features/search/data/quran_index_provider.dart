import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/assets/fonts.gen.dart';
import 'package:quran_app/features/library/library_providers.dart';
import 'package:quran_app/features/search/domain/quran_index.dart';
import 'package:quran_app/features/search/domain/quran_search.dart';

final _numberingProvider = Provider<String>(
  (ref) => ref.watch(activeRiwayahProvider)?.numbering ?? 'hafs',
);

/// The font for the text in [quranIndexProvider]. Each riwayah has signs that
/// the font of the other can't draw.
final quranFontProvider = Provider<String>(
  (ref) => switch (ref.watch(_numberingProvider)) {
    'warsh' => FontFamily.uthmanicWarsh,
    _ => FontFamily.uthmanicHafs,
  },
);

/// The index of the riwayah being read.
final quranIndexProvider = FutureProvider<QuranIndex>((ref) async {
  final numbering = ref.watch(_numberingProvider);
  final source = await rootBundle.loadString(
    'assets/quran/$numbering.txt',
    cache: false,
  );
  return compute(QuranIndex.parse, source);
});

final quranSearchProvider = FutureProvider<QuranSearch>((ref) async {
  return QuranSearch(await ref.watch(quranIndexProvider.future));
});

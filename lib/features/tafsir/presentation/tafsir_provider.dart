import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/features/home/data/quran_local_data_source.dart';
import 'package:quran_app/features/home/data/quran_repository.dart';
import 'package:quran_app/features/home/domain/verse_model.dart';
import 'package:quran_app/features/library/content_item.dart';
import 'package:quran_app/features/library/library_providers.dart';

typedef VerseTafsir = ({Verse verse, List<TafsirText> tafsirs});

/// A verse and its tafsirs, from the index of the verse. They load together, so
/// that one doesn't push the other when it arrives.
final verseTafsirProvider =
    FutureProvider.autoDispose.family<VerseTafsir, int>((ref, index) async {
  final repository = ref.watch(quranRepositoryProvider);
  final installed = ref.watch(installedProvider(ContentType.tafsir));
  return (
    verse: await repository.getVerseFromIndex(index),
    tafsirs: await repository.getTafirFromIndex(installed, index),
  );
});

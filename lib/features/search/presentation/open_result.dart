import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/data/quran_data.dart';
import 'package:quran_app/features/home/domain/chapter_model.dart';
import 'package:quran_app/features/home/presentation/home_panel.dart';
import 'package:quran_app/features/home/presentation/jump_controller.dart';
import 'package:quran_app/features/home/presentation/reader/verse_at.dart';
import 'package:quran_app/features/search/data/quran_index_provider.dart';
import 'package:quran_app/features/search/domain/quran_index.dart';
import 'package:quran_app/features/search/domain/quran_search.dart';
import 'package:quran_app/features/search/presentation/search_controller.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/layout/pane_host.dart';

extension VerseName on IndexedVerse {
  /// `Al-Baqarah, ayah 255`
  String name(BuildContext context) => context.t.surahAyah(
        surah: QuranData.chapters[surah - 1].name(context),
        n: ayah,
      );
}

extension PlaceTitle on Place {
  String title(BuildContext context) => switch (type) {
        PlaceType.surah => chapter.name(context),
        PlaceType.ayah => verse.name(context),
        PlaceType.page => context.t.pageNumber(n: number),
        PlaceType.juz => context.t.juzNumber(n: number),
        PlaceType.hizb => context.t.hizbNumber(n: number),
        PlaceType.famous => context.isArabic ? name!.arabic : name!.english,
      };

  /// A page is itself, even when no verse starts on it.
  int get page => type == PlaceType.page ? number : verse.page;
}

void openPlace(BuildContext context, WidgetRef ref, Place place) {
  _open(
    context,
    ref,
    place.page,
    place.type == PlaceType.famous
        ? place.verse.name(context)
        : place.title(context),
    place.verse,
  );
}

void openChapter(BuildContext context, WidgetRef ref, ChapterModel chapter) {
  _open(context, ref, chapter.firstPage, chapter.name(context));
}

void openVerse(BuildContext context, WidgetRef ref, IndexedVerse verse) {
  _open(context, ref, verse.page, verse.name(context), verse);
}

void _open(
  BuildContext context,
  WidgetRef ref,
  int page,
  String label, [
  IndexedVerse? verse,
]) {
  ref.read(recentSearchesProvider.notifier).add(ref.read(searchQueryProvider));
  ref.read(jumpControllerProvider.notifier).goTo(page, label: label);

  final pane = Pane.maybeOf(context);
  if (pane == null) {
    context.pop();
  } else if (!pane.isDocked) {
    pane.close();
  } else if (verse != null && verse.page == page) {
    _showTafsir(context, ref, verse);
  }
}

/// If the search began in the tafsir, it goes back there, at the verse found.
Future<void> _showTafsir(
  BuildContext context,
  WidgetRef ref,
  IndexedVerse verse,
) async {
  bool isInTafsir() => ref.read(homePanelProvider).panel == HomePanel.tafsir;
  if (!isInTafsir()) return;
  final (index, hafs) = await (
    ref.read(quranIndexProvider.future),
    ref.read(hafsIndexProvider.future),
  ).wait;
  if (!context.mounted || !isInTafsir()) return;
  openTafsirAt(context, ref, hafsIndexOf(verse, index: index, hafs: hafs));
}

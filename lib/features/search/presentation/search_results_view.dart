import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/common_widgets/async_value_builder.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/data/quran_data.dart';
import 'package:quran_app/features/index/presentation/chapter_card.dart';
import 'package:quran_app/features/search/data/quran_index_provider.dart';
import 'package:quran_app/features/search/domain/quran_search.dart';
import 'package:quran_app/features/search/presentation/open_result.dart';
import 'package:quran_app/features/search/presentation/search_controller.dart';
import 'package:quran_app/features/search/presentation/section_header.dart';
import 'package:quran_app/features/search/presentation/verse_result_tile.dart';
import 'package:quran_app/i18n/strings.g.dart';

/// Places to go to first, then surahs, then the verses.
class SearchResultsView extends ConsumerWidget {
  const SearchResultsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(searchResultsProvider);
    if (results.value case final results?) {
      // A new search starts again from the top, with nothing filtered
      return _Results(results, key: ValueKey(ref.watch(searchQueryProvider)));
    }
    return AsyncValueBuilder(
      value: results,
      onRefresh: () => ref.invalidate(quranIndexProvider),
      data: (_) => const SizedBox.shrink(),
    );
  }
}

class _Results extends HookWidget {
  const _Results(this.results, {super.key});

  /// More surahs than this are hidden when there are verses below them.
  static const _maxSurahs = 3;

  final SearchResults results;

  @override
  Widget build(BuildContext context) {
    final showAllSurahs = useState(false);
    final onlySurah = useState<int?>(null);

    if (results.isEmpty) return _NoResults(results);

    final SearchResults(:places, :surahs, :verses) = results;
    final hideSurahs = !showAllSurahs.value &&
        verses.isNotEmpty &&
        surahs.length > _maxSurahs + 1;
    final shownVerses = onlySurah.value == null
        ? verses
        : (verses
            .where((match) => match.verse.surah == onlySurah.value)
            .toList()
          ..sort((a, b) => a.verse.ayah - b.verse.ayah));

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        if (places.isNotEmpty)
          SliverMainAxisGroup(
            slivers: [
              PinnedHeaderSliver(child: SectionHeader(context.t.goTo)),
              SliverList.list(
                children: [for (final place in places) _PlaceTile(place)],
              ),
            ],
          ),
        if (surahs.isNotEmpty)
          SliverMainAxisGroup(
            slivers: [
              PinnedHeaderSliver(
                child: SectionHeader(
                  context.t.chapters,
                  count: surahs.length,
                ),
              ),
              SliverList.list(
                children: [
                  for (final chapter
                      in hideSurahs ? surahs.take(_maxSurahs) : surahs)
                    ChapterCard(chapter),
                  if (hideSurahs)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: TextButton(
                          onPressed: () => showAllSurahs.value = true,
                          child: Text(
                            context.t.showAllSurahs(n: surahs.length),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        if (verses.isNotEmpty)
          SliverMainAxisGroup(
            slivers: [
              PinnedHeaderSliver(
                child: ColoredBox(
                  color: context.colors.surface,
                  child: Column(
                    children: [
                      SectionHeader(context.t.verses, count: verses.length),
                      _SurahFilter(
                        verses,
                        selected: onlySurah.value,
                        onSelected: (surah) => onlySurah.value = surah,
                      ),
                    ],
                  ),
                ),
              ),
              SliverList.builder(
                itemCount: shownVerses.length,
                itemBuilder: (context, index) =>
                    VerseResultTile(shownVerses[index]),
              ),
            ],
          ),
        SliverPadding(
          padding: EdgeInsets.only(bottom: 24 + context.padding.bottom),
        ),
      ],
    );
  }
}

class _PlaceTile extends ConsumerWidget {
  const _PlaceTile(this.place);

  final Place place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      onTap: () => openPlace(context, ref, place),
      minLeadingWidth: 40,
      leading: Icon(
        switch (place.type) {
          PlaceType.surah => Symbols.menu_book_rounded,
          PlaceType.ayah => Symbols.notes_rounded,
          PlaceType.page => Symbols.description_rounded,
          PlaceType.juz => Symbols.clock_loader_10_rounded,
          PlaceType.hizb => Symbols.clock_loader_20_rounded,
          PlaceType.famous => Symbols.star_rounded,
        },
        color: context.colors.textSecondary,
      ),
      title: Text(place.title(context)),
      subtitle: switch (place.type) {
        PlaceType.surah => Text(context.t.surahNumber(n: place.number)),
        PlaceType.ayah => Text(
            place.verse.text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: ref.watch(quranFontProvider),
              fontSize: 17,
            ),
          ),
        _ => Text(place.verse.name(context)),
      },
      // the title already says it
      trailing: place.type == PlaceType.page
          ? null
          : Text(context.t.pageNumber(n: place.page)),
    );
  }
}

/// How many verses were found in each surah. Shows only one of them on tap.
class _SurahFilter extends StatelessWidget {
  const _SurahFilter(
    this.verses, {
    required this.selected,
    required this.onSelected,
  });

  static const _minVerses = 6;

  final List<VerseMatch> verses;
  final int? selected;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    final counts = <int, int>{};
    for (final match in verses) {
      counts.update(match.verse.surah, (n) => n + 1, ifAbsent: () => 1);
    }
    if (verses.length < _minVerses || counts.length < 2) {
      return const SizedBox.shrink();
    }
    final surahs = counts.keys.toList()..sort();

    Widget chip(int? surah, String label) {
      final isSelected = surah == selected;
      return ChoiceChip(
        selected: isSelected,
        onSelected: (_) => onSelected(isSelected ? null : surah),
        showCheckmark: false,
        label: Text(label),
        labelStyle: context.textTheme.bodySmall?.copyWith(
          color: isSelected ? context.colors.surface : null,
        ),
        backgroundColor: context.colors.surface,
        selectedColor: context.colors.textPrimary,
        side: BorderSide(
          color: isSelected
              ? context.colors.textPrimary
              : context.colors.strokeDarker,
        ),
        shape: const StadiumBorder(),
      );
    }

    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
        itemCount: surahs.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) return chip(null, context.t.all);
          final surah = surahs[index - 1];
          final name = QuranData.chapters[surah - 1].name(context);
          return chip(surah, '$name ${counts[surah]}');
        },
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults(this.results);

  final SearchResults results;

  @override
  Widget build(BuildContext context) {
    final chapter = results.missingAyah;
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.symmetric(vertical: 48),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 48),
          child: Column(
            children: [
              Text(
                context.t.noResults,
                style: context.textTheme.titleSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              if (chapter == null)
                Text(
                  context.t.noResultsHint,
                  style: context.textTheme.labelSmall,
                  textAlign: TextAlign.center,
                )
              else
                AyahCountText(
                  chapter,
                  (count) => context.t.missingAyah(
                    surah: chapter.name(context),
                    n: count,
                  ),
                ),
            ],
          ),
        ),
        if (chapter != null) ...[
          const SizedBox(height: 16),
          ChapterCard(chapter),
        ],
      ],
    );
  }
}

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:quran_app/common_widgets/async_value_builder.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/features/index/presentation/quarter_mark.dart';
import 'package:quran_app/features/search/data/quran_index_provider.dart';
import 'package:quran_app/features/search/domain/quran_index.dart';
import 'package:quran_app/features/search/presentation/open_result.dart';
import 'package:quran_app/hooks/use_keep_in_sight.dart';
import 'package:quran_app/i18n/strings.g.dart';

/// The 30 juz with their quarters, opened at the one being read.
class JuzView extends ConsumerWidget {
  const JuzView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(quranIndexProvider);
    if (index.value case final index?) return _JuzList(index);
    return AsyncValueBuilder(
      value: index,
      onRefresh: () => ref.invalidate(quranIndexProvider),
      data: (_) => const SizedBox.shrink(),
    );
  }
}

class _JuzList extends HookConsumerWidget {
  const _JuzList(this.index);

  final QuranIndex index;

  static const _headerHeight = 52.0;
  static const _rowHeight = 72.0;
  static const _itemsInJuz = QuranIndex.quartersInJuz + 1;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scaler = MediaQuery.textScalerOf(context);
    final headerHeight = scaler.scale(_headerHeight);
    final rowHeight = scaler.scale(_rowHeight);
    final juzHeight = headerHeight + QuranIndex.quartersInJuz * rowHeight;

    // It stays open beside the page on large screens
    final current = index.quarterAt(ref.watch(currentPageProvider));
    final currentJuz = current ~/ QuranIndex.quartersInJuz;
    final currentRow = current % QuranIndex.quartersInJuz;

    final controller = useScrollController(
      initialScrollOffset: currentJuz * juzHeight +
          (currentRow > 2 ? headerHeight + (currentRow - 2) * rowHeight : 0),
    );
    useKeepInSight(
      controller,
      row: current,
      offset: currentJuz * juzHeight + headerHeight + currentRow * rowHeight,
      extent: rowHeight,
    );
    final visibleJuz = useState(currentJuz);
    useEffect(() {
      void update() {
        // the juz that fills the top of the list
        final offset = controller.offset + rowHeight;
        visibleJuz.value =
            (offset ~/ juzHeight).clamp(0, QuranIndex.juzCount - 1);
      }

      controller.addListener(update);
      return () => controller.removeListener(update);
    }, [controller, juzHeight]);

    void goTo(int juz) {
      final position = controller.position;
      controller.animateTo(
        min(juz * juzHeight, position.maxScrollExtent),
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }

    return Column(
      children: [
        _JuzStrip(selected: visibleJuz.value, onSelected: goTo),
        Expanded(
          child: ListView.builder(
            controller: controller,
            itemCount: QuranIndex.juzCount * _itemsInJuz,
            itemExtentBuilder: (item, _) =>
                item % _itemsInJuz == 0 ? headerHeight : rowHeight,
            itemBuilder: (context, item) {
              final juz = item ~/ _itemsInJuz;
              final row = item % _itemsInJuz - 1;
              if (row < 0) return _JuzHeader(juz + 1, index.juz(juz + 1));

              final quarter = juz * QuranIndex.quartersInJuz + row;
              return _QuarterTile(
                quarter: quarter,
                verse: index.quarters[quarter],
                isCurrent: quarter == current,
              );
            },
          ),
        ),
      ],
    );
  }
}

/// The numbers of the juz, to jump between them.
class _JuzStrip extends StatelessWidget {
  const _JuzStrip({required this.selected, required this.onSelected});

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => _JuzNumbers(
        width: constraints.maxWidth,
        selected: selected,
        onSelected: onSelected,
      ),
    );
  }
}

class _JuzNumbers extends HookWidget {
  const _JuzNumbers({
    required this.width,
    required this.selected,
    required this.onSelected,
  });

  final double width;

  final int selected;
  final ValueChanged<int> onSelected;

  static const _itemWidth = 48.0;

  @override
  Widget build(BuildContext context) {
    double offsetOf(int juz) => (juz * _itemWidth - (width - _itemWidth) / 2)
        .clamp(0, max(0, QuranIndex.juzCount * _itemWidth + 16 - width));

    final controller =
        useScrollController(initialScrollOffset: offsetOf(selected));
    useEffect(() {
      if (controller.hasClients) {
        controller.animateTo(
          offsetOf(selected),
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
      return null;
    }, [selected]);

    return Container(
      height: 56,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.colors.stroke)),
      ),
      child: ListView.builder(
        controller: controller,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemExtent: _itemWidth,
        itemCount: QuranIndex.juzCount,
        itemBuilder: (context, juz) {
          final isSelected = juz == selected;
          return Semantics(
            button: true,
            selected: isSelected,
            label: context.t.juzNumber(n: juz + 1),
            excludeSemantics: true,
            onTap: () => onSelected(juz),
            child: InkResponse(
              onTap: () => onSelected(juz),
              radius: 24,
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected
                        ? context.colors.textPrimary
                        : context.colors.textPrimary.withValues(alpha: 0),
                  ),
                  child: Text(
                    '${juz + 1}',
                    textScaler: TextScaler.noScaling,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: isSelected
                          ? context.colors.surface
                          : context.colors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _JuzHeader extends StatelessWidget {
  const _JuzHeader(this.juz, this.start);

  final int juz;
  final IndexedVerse start;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: AlignmentDirectional.bottomStart,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Text(
        context.t.juzNumber(n: juz),
        style: context.textTheme.titleSmall,
      ),
    );
  }
}

class _QuarterTile extends ConsumerWidget {
  const _QuarterTile({
    required this.quarter,
    required this.verse,
    required this.isCurrent,
  });

  /// From 0.
  final int quarter;
  final IndexedVerse verse;
  final bool isCurrent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hizb = quarter ~/ QuranIndex.quartersInHizb + 1;
    final part = quarter % QuranIndex.quartersInHizb;
    final names = context.t.quarterOfHizb;
    final name = switch (part) {
      0 => names.first(n: hizb),
      1 => names.second(n: hizb),
      2 => names.third(n: hizb),
      _ => names.fourth(n: hizb),
    };

    return Material(
      color: isCurrent ? context.colors.surfaceContainer : Colors.transparent,
      child: InkWell(
        onTap: () => openVerse(context, ref, verse),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Semantics(
                label: name,
                child: QuarterMark(hizb: hizb, part: part),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      verse.words.take(10).join(' '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: ref.watch(quranFontProvider),
                        fontSize: 19,
                        height: 1.6,
                        color: context.colors.textPrimary,
                      ),
                    ),
                    Text(
                      verse.name(context),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.theme.listTileTheme.subtitleTextStyle,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                context.t.pageNumber(n: verse.page),
                style: context.theme.listTileTheme.leadingAndTrailingTextStyle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

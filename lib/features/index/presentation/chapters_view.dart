import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:quran_app/features/home/data/quran_data.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/features/index/presentation/chapter_card.dart';
import 'package:quran_app/hooks/use_keep_in_sight.dart';

/// All the surahs, opened at the one being read.
class ChaptersView extends HookConsumerWidget {
  const ChaptersView({super.key});

  static const _rowHeight = 68.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(currentPageProvider);
    final current =
        QuranData.chapters.lastIndexWhere((c) => c.firstPage <= page);

    final rowHeight = MediaQuery.textScalerOf(context).scale(_rowHeight);
    final controller = useScrollController(
      initialScrollOffset: ((current - 2) * rowHeight).clamp(0, double.infinity),
    );
    useKeepInSight(
      controller,
      row: current,
      offset: current * rowHeight,
      extent: rowHeight,
    );
    return ListView.builder(
      controller: controller,
      itemExtent: rowHeight,
      itemCount: QuranData.chapters.length,
      itemBuilder: (context, index) => ChapterCard(
        QuranData.chapters[index],
        isCurrent: index == current,
      ),
    );
  }
}

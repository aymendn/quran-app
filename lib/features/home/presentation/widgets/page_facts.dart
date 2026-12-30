import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:quran_app/features/home/data/quran_data.dart';
import 'package:quran_app/features/home/presentation/page_info_provider.dart';
import 'package:quran_app/features/home/presentation/reader/reader_mode.dart';
import 'package:quran_app/features/index/presentation/quarter_mark.dart';
import 'package:quran_app/i18n/strings.g.dart';

extension PageInfoText on PageInfo {
  /// The first and the last surah, if there are several.
  String surahNames(BuildContext context) {
    String name(int surah) => QuranData.chapters[surah - 1].name(context);
    final start = name(first.surah);
    return hasManySurahs ? '$start – ${name(last.surah)}' : start;
  }

  /// With the surah, `112:1`, if there are several.
  String ayahs(Translations t) => t.fromTo(
        from: hasManySurahs ? '${first.surah}:${first.ayah}' : first.ayah,
        to: hasManySurahs ? '${last.surah}:${last.ayah}' : last.ayah,
      );
}

extension PagesText on Translations {
  String pages(List<int> pages) => pages.length == 1
      ? '${pages.single}'
      : fromTo(from: pages.first, to: pages.last);
}

enum PageFact { ayahs, page, juz, hizb }

/// The ayahs, page, juz and hizb on the screen, in one line.
class PageFacts extends ConsumerWidget {
  const PageFacts({
    super.key,
    required this.color,
    this.fontSize = 13,
    this.spacing = 16,
    this.facts = const {
      PageFact.ayahs,
      PageFact.page,
      PageFact.juz,
      PageFact.hizb,
    },
  });

  final Color color;
  final double fontSize;
  final double spacing;
  final Set<PageFact> facts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final info = ref.watch(pageInfoProvider);
    final pages = ref.watch(visiblePagesProvider);

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        spacing: spacing,
        children: [
          if (info != null && facts.contains(PageFact.ayahs))
            _fact(t.verses, info.ayahs(t)),
          if (facts.contains(PageFact.page)) _fact(t.page, t.pages(pages)),
          if (info != null && facts.contains(PageFact.juz))
            _fact(t.juz, '${info.juz}'),
          if (info != null && facts.contains(PageFact.hizb))
            Row(
              spacing: 6,
              children: [
                _fact(t.hizb, '${info.hizb}'),
                QuarterPie(
                  part: info.part,
                  size: fontSize - 2,
                  fill: color,
                  outline: color.withValues(alpha: .6),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _fact(String label, String value) => Text.rich(
        TextSpan(
          text: '$label ',
          style: TextStyle(color: color.withValues(alpha: .6)),
          children: [
            TextSpan(
              text: value,
              style: TextStyle(color: color, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        style: TextStyle(fontSize: fontSize, height: 1.5),
      );
}

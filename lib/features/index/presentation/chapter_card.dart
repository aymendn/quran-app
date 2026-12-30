import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/domain/chapter_model.dart';
import 'package:quran_app/features/search/data/quran_index_provider.dart';
import 'package:quran_app/features/search/presentation/open_result.dart';
import 'package:quran_app/i18n/strings.g.dart';

class ChapterCard extends ConsumerWidget {
  const ChapterCard(this.chapter, {super.key, this.isCurrent = false});

  final ChapterModel chapter;

  /// Whether it is the one being read.
  final bool isCurrent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      onTap: () => openChapter(context, ref, chapter),
      tileColor: isCurrent ? context.colors.surfaceContainer : null,
      minLeadingWidth: 40,
      leading: SizedBox(
        width: 40,
        child: Text(
          '${chapter.id}',
          textAlign: TextAlign.center,
          style: context.textTheme.bodyMedium?.copyWith(
            color: isCurrent ? null : context.colors.label,
          ),
        ),
      ),
      title: Text(
        chapter.name(context),
        style: TextStyle(fontWeight: isCurrent ? FontWeight.w600 : null),
      ),
      subtitle: AyahCountText(
        chapter,
        (count) => '${chapter.revelationEnum.text(context)}  '
            '${context.t.verseCount(n: count)}',
        style: const TextStyle(),
      ),
      trailing: Text(context.t.pageNumber(n: chapter.firstPage)),
    );
  }
}

/// A text with the number of verses, which depends on the riwayah.
class AyahCountText extends ConsumerWidget {
  const AyahCountText(this.chapter, this.text, {super.key, this.style});

  final ChapterModel chapter;
  final String Function(int count) text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(quranIndexProvider).value;
    return Text(
      text(index?.ayahCount(chapter.id) ?? chapter.numberOfAyahs),
      style: style ?? context.textTheme.labelSmall,
    );
  }
}

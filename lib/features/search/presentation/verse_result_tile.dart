import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/search/data/quran_index_provider.dart';
import 'package:quran_app/features/search/domain/quran_search.dart';
import 'package:quran_app/features/search/presentation/open_result.dart';
import 'package:quran_app/i18n/strings.g.dart';

class VerseResultTile extends ConsumerWidget {
  const VerseResultTile(this.match, {super.key});

  final VerseMatch match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final verse = match.verse;

    return InkWell(
      onTap: () => openVerse(context, ref, verse),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: context.colors.stroke)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text.rich(
              TextSpan(children: _words(context)),
              textDirection: TextDirection.rtl,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: ref.watch(quranFontProvider),
                fontSize: 21,
                height: 1.8,
                color: context.colors.label,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    verse.name(context),
                    style: context.textTheme.bodySmall,
                  ),
                ),
                Text(
                  context.t.pageNumber(n: verse.page),
                  style: context.textTheme.labelSmall
                      ?.copyWith(color: context.colors.label),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// The found words stand out. A long verse starts shortly before them.
  List<TextSpan> _words(BuildContext context) {
    const wordsBefore = 4;
    final words = match.verse.words;
    final highlights = match.highlights;
    final first = highlights.isEmpty
        ? 0
        : highlights.reduce((a, b) => a < b ? a : b);
    final start = first > wordsBefore * 2 ? first - wordsBefore : 0;

    return [
      if (start > 0) const TextSpan(text: '… '),
      for (var i = start; i < words.length; i++)
        TextSpan(
          text: i == words.length - 1 ? words[i] : '${words[i]} ',
          style: highlights.contains(i)
              ? TextStyle(color: context.colors.textPrimary)
              : null,
        ),
    ];
  }
}

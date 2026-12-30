import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/search/presentation/search_controller.dart';
import 'package:quran_app/features/search/presentation/section_header.dart';
import 'package:quran_app/i18n/strings.g.dart';

/// Shown before anything is typed: the last searches, and what can be typed.
class SearchStartView extends ConsumerWidget {
  const SearchStartView({super.key, required this.onSearch});

  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentSearchesProvider);
    final examples = context.isArabic
        ? const ['آية الكرسي', 'الكهف 10', 'جزء عم', 'صفحة 255', 'رب اشرح لي']
        : const ['Ayat al-Kursi', 'Al-Kahf 10', 'Juz 30', '2:255', 'رب اشرح لي'];

    return ListView(
      children: [
        if (recent.isNotEmpty) ...[
          SectionHeader(
            context.t.recentSearches,
            trailing: TextButton(
              onPressed: ref.read(recentSearchesProvider.notifier).clear,
              child: Text(
                context.t.clear,
                style: context.textTheme.labelSmall,
              ),
            ),
          ),
          for (final query in recent)
            ListTile(
              onTap: () => onSearch(query),
              leading: Icon(
                Symbols.history_rounded,
                color: context.colors.label,
              ),
              title: Text(query, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
        ],
        SectionHeader(context.t.searchExamples),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final example in examples)
                ActionChip(
                  onPressed: () => onSearch(example),
                  label: Text(example),
                  labelStyle: context.textTheme.bodySmall,
                  backgroundColor: context.colors.surface,
                  side: BorderSide(color: context.colors.strokeDarker),
                  shape: const StadiumBorder(),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

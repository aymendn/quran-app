import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/presentation/reader/reader_mode.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_controller.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/layout/pane_host.dart';

/// Says on which page the verse is. If it is not the page behind the sheet, a
/// button opens it.
class TafsirBottomSheetAppBar extends ConsumerWidget {
  const TafsirBottomSheetAppBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tafsir = ref.watch(tafsirControllerProvider);
    final page = tafsir.page;
    final isHere = ref.watch(visiblePagesProvider).contains(page);
    final pane = Pane.maybeOf(context);
    final t = context.t;

    return AppBar(
      centerTitle: true,
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(t.tafsir, style: const TextStyle(fontSize: 16, height: 1.3)),
          Text(
            isHere
                ? '${t.pageNumber(n: page)} · ${t.youAreHere}'
                : t.pageNumber(n: page),
            style: TextStyle(
              fontSize: 12,
              height: 1.3,
              fontWeight: FontWeight.w400,
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ),
      leading: CloseButton(onPressed: pane?.close),
      actions: [
        if (!isHere)
          TextButton(
            onPressed: () =>
                ref.read(tafsirControllerProvider.notifier).goToPage(
                      label: t.surahAyah(
                        surah: tafsir.chapter.name(context),
                        n: tafsir.verseNumber,
                      ),
                      isCovered: !(pane?.isDocked ?? false),
                    ),
            style: TextButton.styleFrom(
              foregroundColor: context.colors.accent,
              textStyle: TextStyle(
                fontFamily: context.textTheme.bodyMedium?.fontFamily,
                fontSize: 14,
              ),
            ),
            child: Text(t.goToThisPage),
          ),
        const SizedBox(width: 4),
      ],
    );
  }
}

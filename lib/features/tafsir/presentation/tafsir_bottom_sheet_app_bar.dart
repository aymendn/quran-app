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
      leading: const CloseButton(),
      actions: [
        if (!isHere) const _GoToPageButton(),
        const SizedBox(width: 4),
      ],
    );
  }
}

/// The same for the sidebar, where the tab is the title. It only takes room
/// when the verse is on another page.
class TafsirPageNotice extends ConsumerWidget {
  const TafsirPageNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(tafsirControllerProvider).page;
    final isHere = ref.watch(visiblePagesProvider).contains(page);
    if (isHere) return const SizedBox(height: 10);
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              context.t.pageNumber(n: page),
              style: TextStyle(
                fontSize: 13,
                color: context.colors.textSecondary,
              ),
            ),
          ),
          const _GoToPageButton(),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

class _GoToPageButton extends ConsumerWidget {
  const _GoToPageButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tafsir = ref.watch(tafsirControllerProvider);
    final pane = Pane.maybeOf(context);
    final t = context.t;

    return TextButton(
      onPressed: () => ref.read(tafsirControllerProvider.notifier).goToPage(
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
    );
  }
}

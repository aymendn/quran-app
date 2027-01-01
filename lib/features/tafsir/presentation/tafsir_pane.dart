import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/features/home/presentation/reader/reader_mode.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_bottom_sheet.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_controller.dart';
import 'package:quran_app/layout/pane_host.dart';
import 'package:quran_app/utils/quran_utils.dart';

/// The tafsir in the sidebar. While both are in sight, it goes along when the
/// page is turned.
class TafsirPane extends ConsumerWidget {
  const TafsirPane({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDocked = Pane.maybeOf(context)?.isDocked ?? false;
    ref.listen(visiblePagesProvider, (_, pages) {
      if (!isDocked) return;
      if (pages.contains(ref.read(tafsirControllerProvider).page)) return;
      ref
          .read(tafsirControllerProvider.notifier)
          .goToVerse(QuranUtils.firstVerseInPage(pages.first));
    });

    return const SafeArea(
      child: TafsirBottomSheet(bottomSheetOffset: 1, isInSidebar: true),
    );
  }
}

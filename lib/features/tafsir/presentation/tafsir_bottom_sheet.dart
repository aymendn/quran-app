import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_bottom_sheet_app_bar.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_bottom_sheet_bottom_bar.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_content.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_page_strip.dart';

/// The one of the bottom sheet, if the tafsir is in one.
final scrollControllerProvider = Provider<ScrollController?>((ref) => null);

class TafsirBottomSheet extends ConsumerWidget {
  const TafsirBottomSheet({
    super.key,
    this.scrollController,
    required this.bottomSheetOffset,
    this.isInSidebar = false,
  });

  /// Null outside of a bottom sheet.
  final ScrollController? scrollController;
  final double bottomSheetOffset;

  /// Under a tab, which already is the title.
  final bool isInSidebar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final opacity = (bottomSheetOffset * 1.5).clamp(0.0, 1.0);

    return Column(
      children: [
        if (isInSidebar)
          const TafsirPageNotice()
        else
          Container(
            height: 56,
            constraints: BoxConstraints(maxHeight: 80 * bottomSheetOffset),
            color: context.theme.colorScheme.surface,
            child: Opacity(
              opacity: opacity,
              child: const TafsirBottomSheetAppBar(),
            ),
          ),
        Container(
          height: TafsirPageStrip.height,
          constraints: BoxConstraints(
            maxHeight: TafsirPageStrip.height * 1.4 * bottomSheetOffset,
          ),
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: context.theme.colorScheme.surface,
            border: Border(
              bottom: BorderSide(
                color: context.theme.colorScheme.onSurface.withValues(alpha: .1),
              ),
            ),
          ),
          child: OverflowBox(
            alignment: Alignment.topCenter,
            minHeight: TafsirPageStrip.height,
            maxHeight: TafsirPageStrip.height,
            child: Opacity(opacity: opacity, child: const TafsirPageStrip()),
          ),
        ),
        Expanded(
          child: ProviderScope(
            overrides: [
              scrollControllerProvider.overrideWithValue(scrollController),
            ],
            child: const TafsirContent(),
          ),
        ),
        Container(
          height: 56,
          constraints: BoxConstraints(maxHeight: 80 * bottomSheetOffset),
          decoration: BoxDecoration(
            color: context.theme.colorScheme.surface,
            border: Border(
              top: BorderSide(
                color: context.theme.colorScheme.onSurface.withValues(alpha: .1),
              ),
            ),
          ),
          child: Opacity(
            opacity: opacity,
            child: const TafsirBottomSheetBottomBar(),
          ),
        ),
      ],
    );
  }
}

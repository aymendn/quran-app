import 'package:bottom_sheet/bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/presentation/bookmark_controller.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/features/home/presentation/jump_controller.dart';
import 'package:quran_app/features/home/presentation/widgets/reading_bar.dart';
import 'package:quran_app/features/home/presentation/widgets/saved_place.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_bottom_sheet.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/router/routes.dart';

/// The main actions while reading.
class BottomMenuBar extends ConsumerWidget {
  const BottomMenuBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBookmarked =
        ref.watch(bookmarkControllerProvider) == ref.watch(currentPageProvider);

    Future<void> openTafsir() async {
      await showFlexibleBottomSheet(
        minHeight: 0.2,
        initHeight: 0.8,
        maxHeight: 1,
        context: context,
        barrierColor: Colors.black.withValues(alpha: 0.4),
        bottomSheetBorderRadius: const BorderRadius.vertical(
          top: Radius.circular(8),
        ),
        bottomSheetColor: context.theme.scaffoldBackgroundColor,
        builder: (context, scrollController, bottomSheetOffset) {
          return TafsirBottomSheet(
            scrollController: scrollController,
            bottomSheetOffset: bottomSheetOffset,
          );
        },
        anchors: [0, 0.8, 1],
        isSafeArea: true,
      );
      // The sheet covered the notice
      if (context.mounted) {
        ref.read(jumpControllerProvider.notifier).startTimer();
      }
    }

    return ReadingBar.bottom(
      builder: (context, motion) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BarEntrance(motion: motion, order: 0, child: const SavedPlace()),
            Row(
              children: [
                for (final (order, button) in [
                  _BarButton(
                    icon: Symbols.format_list_bulleted_rounded,
                    label: context.t.index,
                    onTap: () => context.goNamed(Routes.index_.name),
                  ),
                  _BarButton(
                    icon: Symbols.menu_book_rounded,
                    label: context.t.tafsir,
                    onTap: openTafsir,
                  ),
                  _BarButton(
                    icon: Symbols.bookmark_rounded,
                    label: isBookmarked ? context.t.saved : context.t.bookmark,
                    isOn: isBookmarked,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      ref.read(bookmarkControllerProvider.notifier).toggle();
                    },
                  ),
                ].indexed)
                  Expanded(
                    child: BarEntrance(
                      motion: motion,
                      order: order,
                      child: button,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// An icon over its name, like in a navigation bar.
class _BarButton extends StatelessWidget {
  const _BarButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isOn,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// For a button that switches something on and off.
  final bool? isOn;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.onOverlay;
    final isOn = this.isOn ?? false;

    return Semantics(
      button: true,
      toggled: this.isOn,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: color.withValues(alpha: .12),
        highlightColor: color.withValues(alpha: .08),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(end: isOn ? 1 : 0),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 280),
                curve: Curves.easeOut,
                // Swells a little while it fills
                builder: (_, fill, _) => Transform.scale(
                  scale: 1 + .5 * fill * (1 - fill),
                  child: Icon(icon, fill: fill, size: 24, color: color),
                ),
              ),
              const SizedBox(height: 7),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

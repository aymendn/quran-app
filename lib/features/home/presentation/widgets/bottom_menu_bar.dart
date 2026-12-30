import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/presentation/bookmark_controller.dart';
import 'package:quran_app/features/home/presentation/home_panel.dart';
import 'package:quran_app/features/home/presentation/widgets/page_slider.dart';
import 'package:quran_app/features/home/presentation/widgets/reading_bar.dart';
import 'package:quran_app/features/home/presentation/widgets/saved_place.dart';
import 'package:quran_app/features/memorize/data/mushaf_lines_provider.dart';
import 'package:quran_app/features/memorize/presentation/memorize_controller.dart';
import 'package:quran_app/features/wird/wird_widgets.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/layout/window_layout.dart';

/// The main actions while reading.
class BottomMenuBar extends ConsumerWidget {
  const BottomMenuBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBookmarked = ref.watch(isBookmarkVisibleProvider);

    final isSlim = WindowLayout.of(context).isShort;

    return ReadingBar.bottom(
      builder: (context, motion) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BarEntrance(
              motion: motion,
              order: 0,
              // A phone on its side has no height to spare
              child: isSlim
                  ? const SavedPlace()
                  : const PageSlider(
                      above: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [SavedPlace(), WirdLine()],
                      ),
                    ),
            ),
            Row(
              children: [
                for (final (order, button) in [
                  _BarButton(
                    icon: Symbols.format_list_bulleted_rounded,
                    label: context.t.index,
                    isSlim: isSlim,
                    onTap: () =>
                        toggleHomePanel(context, ref, HomePanel.contents),
                  ),
                  _BarButton(
                    icon: Symbols.menu_book_rounded,
                    label: context.t.tafsir,
                    isSlim: isSlim,
                    onTap: () =>
                        toggleHomePanel(context, ref, HomePanel.tafsir),
                  ),
                  _BarButton(
                    icon: Symbols.bookmark_rounded,
                    label: isBookmarked ? context.t.saved : context.t.bookmark,
                    isOn: isBookmarked,
                    isSlim: isSlim,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      ref.read(bookmarkControllerProvider.notifier).toggle();
                    },
                  ),
                  if (ref.watch(hasMushafLinesProvider))
                    _BarButton(
                      icon: Symbols.visibility_off_rounded,
                      label: context.t.memorize.title,
                      isSlim: isSlim,
                      onTap: ref.read(memorizeProvider.notifier).start,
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
    this.isSlim = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// For a button that switches something on and off.
  final bool? isOn;

  /// Puts the name beside the icon, for windows with little height.
  final bool isSlim;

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
          child: Flex(
            direction: isSlim ? Axis.horizontal : Axis.vertical,
            mainAxisAlignment: MainAxisAlignment.center,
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
              const SizedBox.square(dimension: 7),
              Flexible(
                flex: isSlim ? 1 : 0,
                child: Text(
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}

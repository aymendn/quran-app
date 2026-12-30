import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/presentation/reader/reader_mode.dart';
import 'package:quran_app/features/memorize/presentation/memorize_controller.dart';
import 'package:quran_app/i18n/strings.g.dart';

/// The controls while memorizing. They float over the foot of the page, where
/// there is no text.
class MemorizeBar extends ConsumerWidget {
  const MemorizeBar({super.key});

  /// With the space below it.
  static const height = 68.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final colors = context.colors;
    final isOn = ref.watch(memorizeProvider.select((state) => state.isOn));
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 280);

    return IgnorePointer(
      ignoring: !isOn,
      child: ExcludeSemantics(
        excluding: !isOn,
        child: AnimatedSlide(
          offset: Offset(0, isOn ? 0 : .6),
          duration: duration,
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: isOn ? 1 : 0,
            duration: duration,
            curve: Curves.easeOut,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                const _Hint(),
                Material(
                  color: colors.overlay,
                  borderRadius: BorderRadius.circular(26),
                  clipBehavior: Clip.antiAlias,
                  child: IconButtonTheme(
                    data: IconButtonThemeData(
                      style: IconButton.styleFrom(
                        foregroundColor: colors.onOverlay,
                        disabledForegroundColor:
                            colors.onOverlay.withValues(alpha: .35),
                        iconSize: 22,
                        padding: EdgeInsets.zero,
                        fixedSize: const Size.square(44),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const _BackButton(),
                          const _ShowAllButton(),
                          const SizedBox(width: 4),
                          const Flexible(child: _UnitSwitch()),
                          const SizedBox(width: 4),
                          IconButton(
                            icon: const Icon(Symbols.close_rounded),
                            tooltip: t.memorize.stop,
                            onPressed: ref.read(memorizeProvider.notifier).stop,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// How it works, until the first tap.
class _Hint extends ConsumerWidget {
  const _Hint();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isShown = ref.watch(
      memorizeProvider.select((state) => state.isOn && !state.hasStarted),
    );
    final unit = ref.watch(memorizeProvider.select((state) => state.unit));
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: isShown ? 1 : 0,
        duration: const Duration(milliseconds: 200),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.overlay,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(
              switch (unit) {
                MemorizeUnit.verse => context.t.memorize.verseHint,
                MemorizeUnit.line => context.t.memorize.lineHint,
              },
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.colors.onOverlay,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BackButton extends ConsumerWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pages = ref.watch(visiblePagesProvider);
    final canHide = ref.watch(
      memorizeProvider.select(
        (state) => pages.any((page) => state.shownOn(page).isNotEmpty),
      ),
    );
    return IconButton(
      icon: const Icon(Symbols.undo_rounded),
      tooltip: context.t.memorize.hideLast,
      onPressed:
          canHide ? ref.read(memorizeProvider.notifier).hideLast : null,
    );
  }
}

class _ShowAllButton extends ConsumerWidget {
  const _ShowAllButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pages = ref.watch(visiblePagesProvider);
    final isShown = ref.watch(
      memorizeProvider.select((state) => pages.every(state.isPageShown)),
    );
    return IconButton(
      icon: Icon(
        isShown ? Symbols.visibility_off_rounded : Symbols.visibility_rounded,
      ),
      tooltip:
          isShown ? context.t.memorize.hideAll : context.t.memorize.showAll,
      onPressed: ref.read(memorizeProvider.notifier).toggleAll,
    );
  }
}

/// Chooses between verses and lines.
class _UnitSwitch extends ConsumerWidget {
  const _UnitSwitch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(memorizeProvider.select((state) => state.unit));
    final color = context.colors.onOverlay;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final unit in MemorizeUnit.values)
          Flexible(
            child: Semantics(
              button: true,
              selected: unit == selected,
              child: InkWell(
                onTap: () => ref.read(memorizeProvider.notifier).setUnit(unit),
                borderRadius: BorderRadius.circular(18),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: unit == selected ? .16 : 0),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  // As wide as the text
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      switch (unit) {
                        MemorizeUnit.verse => context.t.memorize.byVerse,
                        MemorizeUnit.line => context.t.memorize.byLine,
                      },
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: color.withValues(alpha: unit == selected ? 1 : .7),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/presentation/bookmark_controller.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/features/home/presentation/home_panel.dart';
import 'package:quran_app/features/home/presentation/page_info_provider.dart';
import 'package:quran_app/features/home/presentation/reader/reader_mode.dart';
import 'package:quran_app/features/home/presentation/widgets/page_facts.dart';
import 'package:quran_app/features/home/presentation/widgets/saved_place.dart';
import 'package:quran_app/features/home/presentation/widgets/switch_theme_mode_button.dart';
import 'package:quran_app/features/memorize/data/mushaf_lines_provider.dart';
import 'package:quran_app/features/memorize/presentation/memorize_controller.dart';
import 'package:quran_app/features/wird/wird_widgets.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/layout/title_bar.dart';
import 'package:quran_app/layout/window_layout.dart';
import 'package:quran_app/router/routes.dart';

/// The controls for large windows: a plain bar in the colors of the app, above
/// the page. On a Mac it is also the title bar of the window.
class HomeToolbar extends ConsumerWidget {
  const HomeToolbar({super.key, required this.onTurn, this.isTouch = false});

  /// Turns the pages, forwards if positive.
  final ValueChanged<int> onTurn;

  /// Makes the buttons larger, for fingers.
  final bool isTouch;

  static const _height = 52.0;
  static const _touchHeight = 60.0;

  /// From these widths on, there is room for the page buttons in the middle,
  /// and for the saved place and the theme.
  static const _pagerWidth = 760.0;
  static const _fullWidth = 960.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final titleBar = TitleBar.of(context);
    // The title bar is part of the toolbar, a status bar goes above it
    final top = titleBar == null ? MediaQuery.paddingOf(context).top : 0.0;

    return TooltipTheme(
      data: TooltipTheme.of(context)
          .copyWith(waitDuration: const Duration(milliseconds: 500)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(bottom: BorderSide(color: colors.stroke)),
        ),
        child: Padding(
          padding: EdgeInsets.only(top: top),
          child: SizedBox(
            height: isTouch ? _touchHeight : _height,
            child: Stack(
              children: [
                // The empty parts of a title bar zoom the window
                if (titleBar != null)
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onDoubleTap: titleBar.zoom,
                    ),
                  ),
                Positioned.fill(
                  child: IconButtonTheme(
                    data: IconButtonThemeData(style: _buttonStyle(context)),
                    child: Material(
                      type: MaterialType.transparency,
                      child: LayoutBuilder(
                        builder: (context, constraints) =>
                            _content(context, ref, constraints.maxWidth),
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

  ButtonStyle _buttonStyle(BuildContext context) {
    final colors = context.colors;
    return IconButton.styleFrom(
      foregroundColor: colors.textPrimary,
      disabledForegroundColor: colors.strokeDarker,
      iconSize: isTouch ? 24 : 20,
      padding: EdgeInsets.zero,
      fixedSize: Size.square(isTouch ? 44 : 34),
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ).copyWith(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? colors.textPrimary.withValues(alpha: .09)
            : Colors.transparent,
      ),
    );
  }

  Widget _content(BuildContext context, WidgetRef ref, double width) {
    final hasPager = width >= _pagerWidth;
    final isFull = width >= _fullWidth;
    // Inside of the two sides, so the pager is in the middle of the window
    final titleBar = TitleBar.of(context);
    final (start, end) = context.isLtr
        ? (titleBar?.left ?? 0.0, titleBar?.right ?? 0.0)
        : (titleBar?.right ?? 0.0, titleBar?.left ?? 0.0);

    return IconTheme.merge(
      data: const IconThemeData(weight: 350, grade: 0, opticalSize: 24),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  SizedBox(width: start),
                  const _SidebarButton(),
                  const SizedBox(width: 10),
                  Expanded(child: _Title(isShort: !hasPager)),
                ],
              ),
            ),
            if (hasPager) _Pager(onTurn: onTurn),
            _Side(
              isExpanded: hasPager,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: 2,
                children: [
                  if (isFull) const Flexible(child: SavedPlace.compact()),
                  if (isFull) const WirdButton(),
                  const _BookmarkButton(),
                  _Action(
                    icon: Symbols.search_rounded,
                    label: context.t.search,
                    shortcut: 'F',
                    onPressed: () => openSearch(context, ref),
                  ),
                  // Otherwise it is in the sidebar
                  if (WindowLayout.of(context).isCompact)
                    _Action(
                      icon: Symbols.menu_book_rounded,
                      label: context.t.tafsir,
                      shortcut: 'T',
                      onPressed: () =>
                          toggleHomePanel(context, ref, HomePanel.tafsir),
                    ),
                  if (ref.watch(hasMushafLinesProvider)) const _MemorizeButton(),
                  const _FitButton(),
                  if (isFull) const SwitchThemeModeButton(),
                  _Action(
                    icon: Symbols.settings_rounded,
                    label: context.t.settings,
                    shortcut: ',',
                    onPressed: () => context.goNamed(Routes.settings.name),
                  ),
                  if (end > 0) SizedBox(width: end - 2),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({required this.isExpanded, required this.child});

  final bool isExpanded;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      isExpanded ? Expanded(child: child) : child;
}

/// The surah, with the rest in small below.
class _Title extends ConsumerWidget {
  const _Title({required this.isShort});

  /// Only says the page and the juz.
  final bool isShort;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(pageInfoProvider);
    return IgnorePointer(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            info?.surahNames(context) ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: context.colors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
          PageFacts(
            color: context.colors.textPrimary,
            fontSize: 12,
            spacing: 12,
            facts: isShort
                ? const {PageFact.page, PageFact.juz}
                : const {PageFact.ayahs, PageFact.juz, PageFact.hizb},
          ),
        ],
      ),
    );
  }
}

/// The page, between the buttons to turn it. The next one is on the left, like
/// in the mushaf.
class _Pager extends ConsumerWidget {
  const _Pager({required this.onTurn});

  final ValueChanged<int> onTurn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final pages = ref.watch(visiblePagesProvider);

    Widget button(IconData icon, String label, int views) => IconButton(
          tooltip: label,
          onPressed: () => onTurn(views),
          icon: Icon(icon, textDirection: TextDirection.ltr),
        );

    return Row(
      textDirection: TextDirection.ltr,
      mainAxisSize: MainAxisSize.min,
      children: [
        button(Symbols.chevron_left_rounded, t.nextPage, 1),
        SizedBox(
          width: 132,
          child: Text(
            '${t.page} ${t.pages(pages)}',
            textAlign: TextAlign.center,
            textDirection: context.direction,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: context.colors.textPrimary,
              fontSize: 13,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        button(Symbols.chevron_right_rounded, t.previousPage, -1),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.shortcut,
    this.isOn,
    this.onColor,
    this.isMirrored = false,
  });

  final IconData icon;

  /// Turns the icon around, for a side of the window.
  final bool isMirrored;
  final String label;
  final VoidCallback onPressed;

  /// The key to press with command or control.
  final String? shortcut;

  /// For a button that switches something on and off.
  final bool? isOn;

  /// Marks it when it is on, in place of a background.
  final Color? onColor;

  @override
  Widget build(BuildContext context) {
    final isOn = this.isOn ?? false;
    final command =
        defaultTargetPlatform == TargetPlatform.macOS ? '⌘' : 'Ctrl ';
    return IconButton(
      icon: Transform.flip(
        flipX: isMirrored,
        child: Icon(icon, fill: isOn ? 1 : 0, color: isOn ? onColor : null),
      ),
      isSelected: isOn && onColor == null,
      // Keeps its order in Arabic
      tooltip:
          shortcut == null ? label : '$label  \u2066$command$shortcut\u2069',
      onPressed: onPressed,
    );
  }
}

class _SidebarButton extends ConsumerWidget {
  const _SidebarButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _Action(
      icon: Symbols.dock_to_right_rounded,
      isMirrored: !context.isLtr,
      label: context.t.sidebar,
      isOn: ref.watch(homePanelProvider.select((home) => home.panel != null)),
      onPressed: () => toggleSidebar(context, ref),
    );
  }
}

class _BookmarkButton extends ConsumerWidget {
  const _BookmarkButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSaved = ref.watch(isBookmarkVisibleProvider);
    return _Action(
      icon: Symbols.bookmark_rounded,
      label: isSaved ? context.t.saved : context.t.bookmark,
      shortcut: 'D',
      isOn: isSaved,
      onColor: context.colors.accent,
      onPressed: ref.read(bookmarkControllerProvider.notifier).toggle,
    );
  }
}

class _MemorizeButton extends ConsumerWidget {
  const _MemorizeButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _Action(
      icon: Symbols.visibility_off_rounded,
      label: context.t.memorize.title,
      shortcut: 'R',
      isOn: ref.watch(memorizeProvider.select((state) => state.isOn)),
      onPressed: ref.read(memorizeProvider.notifier).toggle,
    );
  }
}

/// Switches between whole pages and a larger one, if there is a choice.
class _FitButton extends ConsumerWidget {
  const _FitButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(readerModeProvider);
    if (mode == ReaderMode.page) return const SizedBox.shrink();
    final isLarge = mode == ReaderMode.scroll;
    return _Action(
      icon: isLarge ? Symbols.auto_stories_rounded : Symbols.zoom_in_rounded,
      label: isLarge ? context.t.fitPages : context.t.fitWidth,
      onPressed: ref.read(pageFitProvider.notifier).toggle,
    );
  }
}

/// A [HomeToolbar] that comes and goes with a tap on the page.
class SlidingHomeToolbar extends ConsumerWidget {
  const SlidingHomeToolbar({super.key, required this.onTurn});

  final ValueChanged<int> onTurn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isShown =
        ref.watch(homeControllerProvider.select((home) => home.isShowMenu));
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 260);
    return ExcludeSemantics(
      excluding: !isShown,
      child: IgnorePointer(
        ignoring: !isShown,
        child: ClipRect(
          child: AnimatedSlide(
            offset: Offset(0, isShown ? 0 : -1),
            duration: duration,
            curve: Curves.easeOutCubic,
            child: HomeToolbar(onTurn: onTurn, isTouch: true),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/features/home/presentation/home_controls.dart';
import 'package:quran_app/features/home/presentation/home_panel.dart';
import 'package:quran_app/features/home/presentation/home_shortcuts.dart';
import 'package:quran_app/features/home/presentation/reader/mushaf_reader.dart';
import 'package:quran_app/features/home/presentation/widgets/bottom_menu_bar.dart';
import 'package:quran_app/features/home/presentation/widgets/full_screen_toolbar.dart';
import 'package:quran_app/features/home/presentation/widgets/home_toolbar.dart';
import 'package:quran_app/features/home/presentation/widgets/jump_notice.dart';
import 'package:quran_app/features/home/presentation/widgets/top_menu_bar.dart';
import 'package:quran_app/features/index/presentation/index_screen.dart';
import 'package:quran_app/features/memorize/presentation/memorize_bar.dart';
import 'package:quran_app/features/memorize/presentation/memorize_controller.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_pane.dart';
import 'package:quran_app/features/wird/wird_tracker.dart';
import 'package:quran_app/layout/full_screen.dart';
import 'package:quran_app/layout/keep_awake.dart';
import 'package:quran_app/layout/pane_host.dart';
import 'package:quran_app/layout/window_layout.dart';

/// The reading screen. The window and the mouse decide where the controls and
/// the panel go, and the [MushafReader] how many pages fit in what is left.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _reader = GlobalKey<MushafReaderState>();
  bool? _canRestorePanel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The panel of last time only opens by itself beside the page, not over it
    if (_canRestorePanel != null) return;
    _canRestorePanel = WindowLayout.of(context).canDock;
    if (_canRestorePanel!) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(homePanelProvider.notifier).close();
      setState(() => _canRestorePanel = true);
    });
  }

  void _turn(int views) => _reader.currentState?.turn(views);

  @override
  Widget build(BuildContext context) {
    final layout = WindowLayout.of(context);
    final controls = HomeControls.of(context, ref);
    final hasToolbar = controls == HomeControls.toolbar;
    final isFullScreen = hasToolbar && ref.watch(fullScreenProvider);
    if (hasToolbar && ref.read(homeControllerProvider).isShowMenu) {
      // Nothing is left to open with a tap
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(homeControllerProvider.notifier).closeMenu();
      });
    }
    final (:panel, :searches) = ref.watch(homePanelProvider);
    final isPanelOpen = panel != null && _canRestorePanel!;
    final closePanel = ref.read(homePanelProvider.notifier).close;

    return PopScope(
      canPop: !isPanelOpen || layout.canDock,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) closePanel();
      },
      child: Scaffold(
        backgroundColor: context.colors.quranPageBackground,
        // The keyboard of the search box must not resize the page
        resizeToAvoidBottomInset: false,
        body: HomeShortcuts(
          reader: _reader,
          child: KeepAwake(
            child: WirdTracker(
              child: Column(
                children: [
                  if (hasToolbar && !isFullScreen) HomeToolbar(onTurn: _turn),
                  Expanded(
                    // The panel keeps its state when the toolbar comes or goes
                    key: const ValueKey('content'),
                    child: MediaQuery.removePadding(
                      context: context,
                      removeTop: hasToolbar,
                      child: FullScreenToolbar(
                        isFullScreen: isFullScreen,
                        onTurn: _turn,
                        child: PaneHost(
                          isDocked: layout.canDock,
                          onClose: closePanel,
                          pane: !isPanelOpen
                              ? null
                              : switch (panel) {
                                  HomePanel.contents =>
                                    IndexScreen(searches: searches),
                                  HomePanel.tafsir => const TafsirPane(),
                                },
                          body: _ReadingArea(
                            reader: _reader,
                            controls: controls,
                            onTurn: _turn,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The pages, with the controls that lie over them.
class _ReadingArea extends ConsumerWidget {
  const _ReadingArea({
    required this.reader,
    required this.controls,
    required this.onTurn,
  });

  final GlobalKey<MushafReaderState> reader;
  final HomeControls controls;
  final ValueChanged<int> onTurn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMenuOpen =
        ref.watch(homeControllerProvider.select((home) => home.isShowMenu));
    final isMemorizing =
        ref.watch(memorizeProvider.select((state) => state.isOn));
    final hasBars = controls == HomeControls.bars;
    final hasToolbar = controls == HomeControls.toolbar;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _overlayStyle(context, isMenuOpen: isMenuOpen),
      child: ColoredBox(
        color: hasToolbar
            ? context.colors.surfaceContainer
            : context.colors.quranPageBackground,
        child: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: MushafReader(
                key: reader,
                onTap: isMemorizing
                    ? () => reader.currentState?.recite()
                    : hasToolbar
                    ? null
                    : ref.read(homeControllerProvider.notifier).toggleMenu,
              ),
            ),
            if (hasBars) ...const [
              Positioned(bottom: 0, left: 0, right: 0, child: BottomMenuBar()),
              Positioned(top: 0, left: 0, right: 0, child: TopMenuBar()),
            ],
            if (controls == HomeControls.slidingToolbar)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SlidingHomeToolbar(onTurn: onTurn),
              ),
            const Positioned(
              bottom: 0,
              left: 16,
              right: 16,
              child: SafeArea(
                top: false,
                minimum: EdgeInsets.only(bottom: 12),
                child: MemorizeBar(),
              ),
            ),
            Positioned(
              bottom: isMemorizing ? 16 + MemorizeBar.height : 16,
              left: 16,
              right: 16,
              child: const JumpNotice(),
            ),
          ],
        ),
      ),
    );
  }

  /// The style for what is behind the status bar: the bars, the toolbar or the
  /// page, which may be white in a dark app.
  SystemUiOverlayStyle _overlayStyle(
    BuildContext context, {
    required bool isMenuOpen,
  }) {
    final colors = context.colors;
    if (isMenuOpen && controls == HomeControls.bars) {
      // The bars are dark in every theme
      return SystemUiOverlayStyle.light.copyWith(
        systemNavigationBarColor: colors.overlay,
      );
    }
    final style = context.theme.appBarTheme.systemOverlayStyle ??
        SystemUiOverlayStyle.dark;
    if (controls == HomeControls.toolbar) return style;

    final isPageDark = colors.invertsQuranPage;
    final onPage = isPageDark ? Brightness.light : Brightness.dark;
    final page = style.copyWith(
      statusBarBrightness: isPageDark ? Brightness.dark : Brightness.light,
      statusBarIconBrightness: onPage,
      systemNavigationBarColor: colors.quranPageBackground,
      systemNavigationBarIconBrightness: onPage,
    );
    // The sliding toolbar only covers the top
    return isMenuOpen
        ? page.copyWith(
            statusBarBrightness: style.statusBarBrightness,
            statusBarIconBrightness: style.statusBarIconBrightness,
          )
        : page;
  }
}

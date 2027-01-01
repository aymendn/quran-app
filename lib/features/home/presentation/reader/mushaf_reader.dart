import 'dart:async';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:page_flip_view/page_flip_view.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/features/home/presentation/reader/mushaf_page.dart';
import 'package:quran_app/features/home/presentation/reader/page_arrows.dart';
import 'package:quran_app/features/home/presentation/reader/page_flip.dart';
import 'package:quran_app/features/home/presentation/reader/page_views.dart';
import 'package:quran_app/features/home/presentation/reader/reader_mode.dart';
import 'package:quran_app/features/library/content_item.dart';
import 'package:quran_app/features/library/library_providers.dart';
import 'package:quran_app/features/memorize/presentation/memorize_bar.dart';
import 'package:quran_app/features/memorize/presentation/memorize_controller.dart';

/// The pages of the mushaf. It chooses how to show them from the space it gets,
/// so it works in any layout.
///
/// It follows [currentPageProvider], which stays right when the mode changes.
class MushafReader extends ConsumerStatefulWidget {
  const MushafReader({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  ConsumerState<MushafReader> createState() => MushafReaderState();
}

class MushafReaderState extends ConsumerState<MushafReader> {
  static const _turnDuration = Duration(milliseconds: 320);

  ReaderMode? _mode;
  late PageController _pages;

  /// Used instead of [_pages] when the pages turn like paper.
  PageFlipController? _flip;

  /// The view on the screen, or the one it is moving to.
  late int _view;

  /// Counts the turns that were not made by hand. While one runs, the pages
  /// passed on the way are not reported.
  int _turns = 0;
  bool _isTurning = false;
  double? _width;

  /// For [ReaderMode.scroll], one for each page that is built.
  final _scrolls = <int, ScrollController>{};
  DateTime _lastWheelTurn = DateTime(0);

  int get _page => ref.read(currentPageProvider);
  int get _pageCount => ref.read(activeRiwayahProvider)?.pageCount ?? 0;

  @override
  void dispose() {
    if (_mode != null) _pages.dispose();
    super.dispose();
  }

  void _setMode(ReaderMode mode, {required bool isFlipOn}) {
    // A page that scrolls down can't be folded
    final isFlipping = isFlipOn && mode != ReaderMode.scroll;
    if (mode == _mode && isFlipping == (_flip != null)) return;
    if (_mode != null) {
      final old = _pages;
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
    _mode = mode;
    _turns++;
    _isTurning = false;
    _view = mode.viewOf(_page);
    _pages = PageController(initialPage: _view);
    _flip = isFlipping
        ? PageFlipController(initialPage: _view * mode.pagesPerView)
        : null;
    // Others can't be told while building
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(readerModeProvider.notifier).set(_mode!);
    });
  }

  /// Follows a change of the current page that comes from outside.
  void _follow(int page) {
    final view = _mode!.viewOf(page);
    if (view == _view) return;
    if (_flip case final flip?) {
      _view = view;
      flip.turnTo(
        view * _mode!.pagesPerView,
        animate: !MediaQuery.disableAnimationsOf(context),
      );
      return;
    }
    if (!_pages.hasClients) return;
    final isNext = (view - _view).abs() == 1;
    _view = view;
    if (isNext && !MediaQuery.disableAnimationsOf(context)) {
      unawaited(_animate(view));
    } else {
      _pages.jumpToPage(view);
    }
  }

  Future<void> _animate(int view) async {
    final turn = ++_turns;
    _isTurning = true;
    await _pages.animateToPage(
      view,
      duration: _turnDuration,
      curve: Curves.easeOutCubic,
    );
    if (!mounted || turn != _turns) return;
    _isTurning = false;
    // A finger may have stopped it on the way
    if (_pages.hasClients) _report(_pages.page!.round());
  }

  /// A turn aims at a distance that is wrong once the width changes, so it ends
  /// at once.
  void _setWidth(double width) {
    final isNew = _width != null && width != _width;
    _width = width;
    if (!isNew || !_isTurning) return;
    final turn = ++_turns;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || turn != _turns) return;
      if (_pages.hasClients) _pages.jumpToPage(_view);
      _isTurning = false;
    });
  }

  void _report(int view) {
    if (_isTurning || view == _view) return;
    _view = view;
    ref
        .read(homeControllerProvider.notifier)
        .setCurrentPage(view * _mode!.pagesPerView + 1);
  }

  /// Turns the pages, forwards if [views] is positive.
  void turn(int views) {
    final mode = _mode!;
    final last = mode.viewCount(_pageCount) - 1;
    final view = (_view + views).clamp(0, max(0, last)).toInt();
    if (view == _view) return;
    ref
        .read(homeControllerProvider.notifier)
        .setCurrentPage(view * mode.pagesPerView + 1);
  }

  /// Goes down the page if it scrolls, and turns it at its end.
  void advance(int direction) {
    final scroll = _scrolls[_view];
    if (_mode == ReaderMode.scroll && scroll != null && scroll.hasClients) {
      final position = scroll.position;
      final isAtEnd = direction > 0
          ? position.pixels >= position.maxScrollExtent - 1
          : position.pixels <= position.minScrollExtent + 1;
      if (!isAtEnd) {
        final target =
            position.pixels + direction * position.viewportDimension * .85;
        unawaited(position.animateTo(
          target.clamp(position.minScrollExtent, position.maxScrollExtent),
          duration: _turnDuration,
          curve: Curves.easeOutCubic,
        ));
        return;
      }
    }
    turn(direction);
  }

  /// Shows the next hidden part, or turns the page if there is none.
  void recite() {
    final next = ref.read(memorizeProvider.notifier).showNext();
    if (next == null) return turn(1);
    final scroll = _scrolls[_view];
    if (_mode != ReaderMode.scroll || scroll == null || !scroll.hasClients) {
      return;
    }

    // Keeps it in sight, above the controls
    final position = scroll.position;
    final height = position.maxScrollExtent + position.viewportDimension;
    final room = position.viewportDimension - MemorizeBar.height;
    final top = next.part.bounds.top * height;
    final bottom = next.part.bounds.bottom * height;
    if (top >= position.pixels && bottom <= position.pixels + room) return;
    final target = min(top - 12, position.maxScrollExtent);
    unawaited(position.animateTo(
      max(target, position.minScrollExtent),
      duration: _turnDuration,
      curve: Curves.easeOutCubic,
    ));
  }

  /// A mouse wheel turns whole pages.
  void _onWheel(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || _mode == ReaderMode.scroll) return;
    final delta = event.scrollDelta;
    final isVertical = delta.dy.abs() > delta.dx.abs();
    // Sideways, a PageView follows it by itself
    if (!isVertical && _flip == null) return;
    // The next page is on the left
    final distance = isVertical ? delta.dy : -delta.dx;
    if (distance.abs() < 4) return;
    final now = DateTime.now();
    if (now.difference(_lastWheelTurn) < _turnDuration) return;
    _lastWheelTurn = now;
    turn(distance.sign.toInt());
  }

  @override
  Widget build(BuildContext context) {
    final riwayah = ref.watch(activeRiwayahProvider);
    final fit = ref.watch(pageFitProvider);
    final isFlipOn = isPageFlipOn(context, ref);
    ref.listen(currentPageProvider, (_, page) {
      if (_mode != null) _follow(page);
    });
    if (riwayah == null) return const SizedBox.expand();

    return LayoutBuilder(
      builder: (context, constraints) {
        _setMode(
          ReaderMode.fit(constraints.biggest, fit: fit),
          isFlipOn: isFlipOn,
        );
        _setWidth(constraints.maxWidth);
        final mode = _mode!;

        return PageArrows(
          onTurn: turn,
          child: Listener(
            onPointerSignal: _onWheel,
            child: GestureDetector(
              onTap: widget.onTap,
              child: _flip == null
                  ? _buildSlider(riwayah, mode)
                  : _buildBook(
                      riwayah,
                      mode,
                      hasFrame: mode == ReaderMode.spread ||
                          SinglePage.hasFrameIn(constraints.biggest),
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSlider(ContentItem riwayah, ReaderMode mode) {
    return ScrollConfiguration(
      behavior: const _DragBehavior(),
      child: PageView.builder(
        key: ValueKey(mode),
        controller: _pages,
        // The next page is always on the left
        reverse: context.isLtr,
        // Builds the pages on both sides, so they are ready
        allowImplicitScrolling: true,
        itemCount: mode.viewCount(riwayah.pageCount),
        onPageChanged: _report,
        itemBuilder: (_, view) => _buildView(riwayah, mode, view),
      ),
    );
  }

  /// Here the pages turn like paper.
  Widget _buildBook(
    ContentItem riwayah,
    ReaderMode mode, {
    required bool hasFrame,
  }) {
    final isSpread = mode == ReaderMode.spread;
    return PageFlipView(
      key: ValueKey(mode),
      controller: _flip!,
      // The next page is always on the left
      reverse: true,
      spread: isSpread,
      coverAlone: false,
      paperColor: context.colors.quranPageBackground,
      isDark: context.colors.invertsQuranPage,
      pageRadius: !hasFrame
          ? BorderRadius.zero
          : isSpread
              ? const BorderRadius.horizontal(right: PageFrame.radius)
              : const BorderRadius.all(PageFrame.radius),
      pageSize: isSpread ? PageSpread.pageSizeIn : SinglePage.sizeIn,
      itemCount: riwayah.pageCount,
      onPageChanged: (index) => _report(mode.viewOf(index + 1)),
      itemBuilder: (_, index) {
        if (isSpread) {
          return FacingPage(
            riwayah: riwayah,
            page: index + 1,
            isCurved: true,
          );
        }
        final page = MushafPage(riwayah: riwayah, page: index + 1);
        return hasFrame ? PageFrame(child: page) : page;
      },
    );
  }

  Widget _buildView(ContentItem riwayah, ReaderMode mode, int view) {
    final pages = mode.pagesIn(view, riwayah.pageCount);
    return switch (mode) {
      ReaderMode.page => SinglePage(riwayah: riwayah, page: pages.single),
      ReaderMode.spread => PageSpread(riwayah: riwayah, pages: pages),
      ReaderMode.scroll => _OwnedScroll(
          view: view,
          controllers: _scrolls,
          builder: (controller) => ScrollPage(
            riwayah: riwayah,
            page: pages.single,
            controller: controller,
          ),
        ),
    };
  }
}

/// Keeps a scroll controller in [controllers] as long as the page is built.
class _OwnedScroll extends StatefulWidget {
  const _OwnedScroll({
    required this.view,
    required this.controllers,
    required this.builder,
  });

  final int view;
  final Map<int, ScrollController> controllers;
  final Widget Function(ScrollController controller) builder;

  @override
  State<_OwnedScroll> createState() => _OwnedScrollState();
}

class _OwnedScrollState extends State<_OwnedScroll> {
  final _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    widget.controllers[widget.view] = _controller;
  }

  @override
  void dispose() {
    if (widget.controllers[widget.view] == _controller) {
      widget.controllers.remove(widget.view);
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_controller);
}

/// Pages can be dragged with a mouse too.
class _DragBehavior extends MaterialScrollBehavior {
  const _DragBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}

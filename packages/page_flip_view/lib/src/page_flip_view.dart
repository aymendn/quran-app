import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'page_fold.dart';
import 'page_fold_flap_painter.dart';
import 'page_fold_under_painter.dart';
import 'page_spread.dart';
import 'page_turn.dart';
import 'path_clipper.dart';

/// Turns the pages of a [PageFlipView] from outside.
class PageFlipController {
  PageFlipController({this.initialPage = 0});

  /// Zero based.
  final int initialPage;

  _PageFlipViewState? _state;

  /// Shows [page]. The paper only turns if it is the next one or the previous,
  /// and if [animate] is set. This does not call [PageFlipView.onPageChanged].
  void turnTo(int page, {bool animate = true}) =>
      _state?._turnTo(page, animate: animate);
}

/// A book whose pages turn with a diagonal curl that follows the finger.
///
/// It fills its space, with the book in the middle:
/// * a drag anywhere lifts the corner nearest to it, which follows the finger;
/// * holding the outer edge of the book lifts the page there;
/// * letting go past the middle, or a fling, finishes the turn. Otherwise the
///   page falls back.
class PageFlipView extends StatefulWidget {
  const PageFlipView({
    super.key,
    required this.controller,
    required this.itemCount,
    required this.itemBuilder,
    required this.pageSize,
    this.onPageChanged,
    this.paperColor = const Color(0xFFFFFFFF),
    this.isDark = false,
    this.pageRadius = BorderRadius.zero,
    this.backsideOpacity = 0.12,
    this.flipDuration = const Duration(milliseconds: 550),
    this.followFactor = 0.35,
    this.spread = false,
    this.coverAlone = true,
    this.reverse = false,
  });

  final PageFlipController controller;
  final int itemCount;

  /// Only the pages on the screen and their neighbours are built. They are not
  /// built again while the paper moves.
  final IndexedWidgetBuilder itemBuilder;

  /// The size of one page in the given space.
  final Size Function(Size space) pageSize;

  /// Called when the user turned a page, as soon as it is let go. In a [spread]
  /// it gets the first page of the two.
  final ValueChanged<int>? onPageChanged;

  /// The back of a page, if it is not in a [spread].
  final Color paperColor;

  /// Whether the pages are dark.
  final bool isDark;

  /// The corners of a sheet whose spine is on the left. The pages have to be
  /// rounded too; this is for the paper that moves.
  final BorderRadius pageRadius;

  /// How much of a page shows through its back, from 0 to 1.
  final double backsideOpacity;

  /// For a whole turn. What is left after a drag takes its part of it.
  final Duration flipDuration;

  /// How quickly the paper catches up with the finger each frame, from 0 to 1.
  final double followFactor;

  /// Shows two pages side by side.
  final bool spread;

  /// In a [spread], whether the first page stands alone, like a cover.
  final bool coverAlone;

  /// For books that are read from right to left: the next page is on the left.
  /// What is on the pages is not mirrored.
  final bool reverse;

  @override
  State<PageFlipView> createState() => _PageFlipViewState();
}

/// Everything here is laid out from left to right, and mirrored at the end if
/// the book is in [PageFlipView.reverse].
class _PageFlipViewState extends State<PageFlipView>
    with TickerProviderStateMixin {
  static const _holdDelay = Duration(milliseconds: 200);
  static const _flingVelocity = 250.0;

  /// How far the corner rises when its edge is held.
  static const _lift = Offset(44, 26);

  late final AnimationController _motion = AnimationController(vsync: this)
    ..addListener(_onMotionTick)
    ..addStatusListener(_onMotionStatus);
  late final Ticker _follow = createTicker(_onFollowTick);

  /// The page on the screen, or the one it is turning to.
  late int _page = _clampPage(widget.controller.initialPage);

  /// The paper that moves now.
  PageTurn? _turn;
  bool _isDragging = false;

  Size _space = Size.zero;
  Size _pageSize = Size.zero;

  /// Where the corner of the paper is, and where the finger wants it.
  Offset _shown = Offset.zero;
  Offset _target = Offset.zero;

  double _dragStartY = 0;
  double _startY = 0;
  Offset _moved = Offset.zero;
  Offset _held = Offset.zero;
  Duration _lastTick = Duration.zero;
  Offset Function(double t)? _path;

  final Map<int, GlobalKey> _pageKeys = {};
  final Map<int, Widget> _builtPages = {};
  final Set<int> _placedPages = {};

  PageSpread get _layout => PageSpread(coverAlone: widget.coverAlone);

  Size get _bookSize =>
      Size(_pageSize.width * (widget.spread ? 2 : 1), _pageSize.height);

  bool _valid(int index) => index >= 0 && index < widget.itemCount;

  int _clampPage(int page) =>
      page.clamp(0, math.max(0, widget.itemCount - 1)).toInt();

  /// Counts sheets: one page, or a spread.
  int _sheetOf(int page) => widget.spread ? _layout.spreadOf(page) : page;

  int _firstPageOf(int sheet) {
    if (!widget.spread) return sheet;
    final left = _layout.leftOf(sheet);
    return _valid(left) ? left : _layout.rightOf(sheet);
  }

  @override
  void initState() {
    super.initState();
    widget.controller._state = this;
  }

  @override
  void didUpdateWidget(PageFlipView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      if (oldWidget.controller._state == this) {
        oldWidget.controller._state = null;
      }
      widget.controller._state = this;
    }
    _page = _clampPage(_page);
    if (oldWidget.spread != widget.spread ||
        oldWidget.itemCount != widget.itemCount) {
      _land();
    }
    _builtPages.clear();
  }

  @override
  void dispose() {
    if (widget.controller._state == this) widget.controller._state = null;
    _follow.dispose();
    _motion.dispose();
    super.dispose();
  }

  /// Ends any turn at once, on [_page].
  void _land() {
    _follow.stop();
    _motion.stop();
    _path = null;
    _turn = null;
    _isDragging = false;
  }

  void _turnTo(int page, {required bool animate}) {
    page = _clampPage(page);
    final from = _sheetOf(_page);
    final sheets = _sheetOf(page) - from;
    setState(() {
      _land();
      _page = page;
      if (animate && sheets.abs() == 1 && !_pageSize.isEmpty) {
        _startTurn(from, forward: sheets > 0, isBottom: true);
        _turnAlone(_turn!);
      }
    });
  }

  bool _canTurn({required bool forward}) {
    final sheet = _sheetOf(_page);
    return forward ? _valid(_firstPageOf(sheet + 1)) : sheet > 0;
  }

  void _startTurn(int sheet, {required bool forward, required bool isBottom}) {
    final turn = PageTurn(
      index: forward ? sheet : sheet - 1,
      corner: Offset(_pageSize.width, isBottom ? _pageSize.height : 0),
      forward: forward,
    );
    _turn = turn;
    _shown = turn.restingPoint(_pageSize);
    _target = _shown;
  }

  /// A turn without a finger. The corner goes over in an arc.
  void _turnAlone(PageTurn turn) {
    final start = turn.restingPoint(_pageSize);
    final end = turn.turnedPoint(_pageSize);
    final width = _pageSize.width;
    _run(widget.flipDuration, Curves.easeInOutSine, (t) {
      final x = start.dx + (end.dx - start.dx) * t;
      final rise = 0.1 * math.sqrt(math.max(0, width * width - x * x));
      return Offset(x, turn.corner.dy - rise);
    });
  }

  void _run(Duration duration, Curve curve, Offset Function(double t) path) {
    _path = (t) => path(curve.transform(t));
    _motion.duration = duration;
    _motion.forward(from: 0);
  }

  void _onMotionTick() {
    final path = _path;
    if (path != null) setState(() => _shown = path(_motion.value));
  }

  void _onMotionStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _path != null) setState(_land);
  }

  // Gestures

  /// In the book, as if it was read from left to right.
  Offset _inBook(Offset position) {
    final origin = Offset(
      (_space.width - _bookSize.width) / 2,
      (_space.height - _bookSize.height) / 2,
    );
    final local = position - origin;
    return widget.reverse
        ? Offset(_bookSize.width - local.dx, local.dy)
        : local;
  }

  /// Whether a hold at [position] lifts the next page, or the previous one.
  /// Null if it is not at an edge.
  bool? _edgeAt(Offset position) {
    final book = _inBook(position);
    if (book.dy < 0 || book.dy > _bookSize.height) return null;
    final edge = _pageSize.width * 0.1;
    if (book.dx > _bookSize.width - edge) return true;
    if (book.dx < edge) return false;
    return null;
  }

  bool _canHold(Offset position) {
    final forward = _edgeAt(position);
    return forward != null && _canTurn(forward: forward);
  }

  void _startDrag(Offset position) {
    setState(_land);
    _isDragging = true;
    _dragStartY = position.dy;
    _startY = _inBook(position).dy;
    _moved = Offset.zero;
    _held = Offset.zero;
  }

  void _onHoldStart(LongPressStartDetails details) {
    final forward = _edgeAt(details.localPosition);
    if (forward == null || !_canTurn(forward: forward)) return;
    _startDrag(details.localPosition);
    final isBottom = _startY > _pageSize.height / 2;
    setState(() {
      _startTurn(_sheetOf(_page), forward: forward, isBottom: isBottom);
    });
    _held = Offset(
      forward ? -_lift.dx : _lift.dx,
      isBottom ? -_lift.dy : _lift.dy,
    );
    _aim();
  }

  void _onHoldMove(LongPressMoveUpdateDetails details) {
    final offset = details.localOffsetFromOrigin;
    _dragTo(Offset(widget.reverse ? -offset.dx : offset.dx, offset.dy));
  }

  void _onDragUpdate(DragUpdateDetails details) {
    final dx = widget.reverse ? -details.delta.dx : details.delta.dx;
    // A horizontal drag only tells how far it went to the side
    _dragTo(Offset(_moved.dx + dx, details.localPosition.dy - _dragStartY));
  }

  void _dragTo(Offset moved) {
    if (!_isDragging) return;
    _moved = moved;
    if (_turn == null) {
      if (moved.dx.abs() < 4) return;
      final forward = moved.dx < 0;
      if (!_canTurn(forward: forward)) return;
      setState(() {
        _startTurn(
          _sheetOf(_page),
          forward: forward,
          isBottom: _startY > _pageSize.height / 2,
        );
      });
    }
    _aim();
  }

  void _aim() {
    final turn = _turn!;
    // The paper has to cross two widths, but one page only has one
    final gain = turn.forward || widget.spread ? 1.0 : 2.0;
    _target =
        turn.restingPoint(_pageSize) +
        Offset(_moved.dx * gain, _moved.dy) +
        _held;
    if (_follow.isActive) return;
    _lastTick = Duration.zero;
    _follow.start();
  }

  void _onFollowTick(Duration elapsed) {
    final frames = _lastTick == Duration.zero
        ? 1.0
        : (elapsed - _lastTick).inMicroseconds / 16667;
    _lastTick = elapsed;
    final part = 1 - math.pow(1 - widget.followFactor, frames).toDouble();
    setState(() {
      _shown = Offset.lerp(_shown, _target, part)!;
      if ((_shown - _target).distance < 0.3) {
        _shown = _target;
        _follow.stop();
      }
    });
  }

  void _endDrag([Velocity velocity = Velocity.zero]) {
    if (!_isDragging) return;
    _isDragging = false;
    _follow.stop();
    final turn = _turn;
    if (turn == null) return;

    // Positive towards the turned side
    final side = (turn.forward ? -1 : 1) * (widget.reverse ? -1 : 1);
    final speed = velocity.pixelsPerSecond.dx * side;
    final moved = _moved.dx * (turn.forward ? -1 : 1);
    final isTurned =
        speed > _flingVelocity ||
        speed >= -_flingVelocity && moved > _pageSize.width / 2;

    final start = _shown;
    final end = isTurned
        ? turn.turnedPoint(_pageSize)
        : turn.restingPoint(_pageSize);
    final part = (end.dx - start.dx).abs() / (2 * _pageSize.width);
    _run(
      widget.flipDuration * part.clamp(0.3, 1.0),
      Curves.easeOutSine,
      (t) => Offset.lerp(start, end, t)!,
    );
    if (!isTurned) return;
    _page = _firstPageOf(turn.forward ? turn.index + 1 : turn.index);
    widget.onPageChanged?.call(_page);
  }

  // Pages

  Widget _content(int index) => _builtPages.putIfAbsent(index, () {
    final page = widget.itemBuilder(context, index);
    return widget.reverse ? Transform.flip(flipX: true, child: page) : page;
  });

  Widget _pageAt(int index) {
    _placedPages.add(index);
    return RepaintBoundary(
      key: _pageKeys.putIfAbsent(index, GlobalKey.new),
      child: _content(index),
    );
  }

  Widget _slot(int index) =>
      _valid(index) ? _pageAt(index) : const SizedBox.shrink();

  Widget _backside(int index) => ColoredBox(
    color: widget.paperColor,
    child: widget.backsideOpacity <= 0
        ? null
        : ExcludeSemantics(
            child: Opacity(
              opacity: widget.backsideOpacity,
              child: _content(index),
            ),
          ),
  );

  Iterable<int> _pagesOf(int sheet) => (widget.spread
          ? [_layout.leftOf(sheet), _layout.rightOf(sheet)]
          : [sheet])
      .where(_valid);

  Widget _book() {
    _placedPages.clear();
    final shown = _layers();
    final sheet = _sheetOf(_page);
    final keep = {
      ..._placedPages,
      for (var near = sheet - 1; near <= sheet + 1; near++) ..._pagesOf(near),
    };
    final warm = keep.difference(_placedPages);
    _pageKeys.removeWhere((index, _) => !keep.contains(index));
    _builtPages.removeWhere((index, _) => !keep.contains(index));
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        for (final index in warm)
          Positioned(
            left: 0,
            top: 0,
            width: _pageSize.width,
            height: _pageSize.height,
            child: Offstage(child: _pageAt(index)),
          ),
        shown,
      ],
    );
  }

  Widget _layers() {
    if (widget.itemCount == 0) return const SizedBox.shrink();
    final turn = _turn;
    final fold = turn == null
        ? null
        : PageFold.resolve(
            size: _pageSize,
            corner: turn.corner,
            finger: _shown,
            radius: widget.pageRadius,
          );
    final sheet = turn?.index ?? _sheetOf(_page);
    if (widget.spread) return _spreadLayers(sheet, fold);
    if (fold == null) return _pageAt(sheet);
    return ClipRect(
      // The paper is gone once it is past the spine
      clipper: const _SpineClipper(),
      child: _folded(
        fold,
        under: _pageAt(sheet + 1),
        front: _pageAt(sheet),
        back: Transform(transform: fold.reflection, child: _backside(sheet)),
      ),
    );
  }

  Widget _spreadLayers(int sheet, PageFold? fold) {
    final left = _slot(_layout.leftOf(sheet));
    final right = _layout.rightOf(sheet);
    if (fold == null) return _sideBySide(left, _slot(right));

    final width = _pageSize.width;
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        _sideBySide(left, _slot(_layout.rightOf(sheet + 1))),
        Positioned(
          left: width,
          top: 0,
          width: width,
          height: _pageSize.height,
          child: _folded(
            fold,
            front: _slot(right),
            back: Transform(
              transform: fold.reflection.clone()
                ..multiply(Matrix4.translationValues(width, 0, 0))
                ..multiply(Matrix4.diagonal3Values(-1, 1, 1)),
              child: ColoredBox(
                color: widget.paperColor,
                child: _slot(_layout.leftOf(sheet + 1)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _sideBySide(Widget left, Widget right) => Row(
    textDirection: TextDirection.ltr,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: left),
      Expanded(child: right),
    ],
  );

  Widget _folded(
    PageFold fold, {
    Widget? under,
    required Widget front,
    required Widget back,
  }) => Stack(
    fit: StackFit.expand,
    clipBehavior: Clip.none,
    children: [
      ?under,
      ClipPath(clipper: PathClipper(fold.frontPath), child: front),
      IgnorePointer(child: CustomPaint(painter: PageFoldUnderPainter(fold))),
      ClipPath(clipper: PathClipper(fold.flapPath), child: back),
      IgnorePointer(
        child: CustomPaint(
          painter: PageFoldFlapPainter(fold, isDark: widget.isDark),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final space = constraints.biggest;
        if (space != _space) {
          _land();
          _space = space;
        }
        _pageSize = widget.pageSize(space);
        final book = _book();

        return RawGestureDetector(
          behavior: HitTestBehavior.opaque,
          gestures: {
            HorizontalDragGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<
                  HorizontalDragGestureRecognizer
                >(
                  HorizontalDragGestureRecognizer.new,
                  (recognizer) => recognizer
                    ..dragStartBehavior = DragStartBehavior.down
                    ..onStart = ((details) => _startDrag(details.localPosition))
                    ..onUpdate = _onDragUpdate
                    ..onEnd = ((details) => _endDrag(details.velocity))
                    ..onCancel = _endDrag,
                ),
            _HoldRecognizer:
                GestureRecognizerFactoryWithHandlers<_HoldRecognizer>(
                  () => _HoldRecognizer(_holdDelay, _canHold),
                  (recognizer) => recognizer
                    ..onLongPressStart = _onHoldStart
                    ..onLongPressMoveUpdate = _onHoldMove
                    ..onLongPressEnd = ((details) => _endDrag(details.velocity))
                    ..onLongPressCancel = _endDrag,
                ),
          },
          child: ClipRect(
            child: Center(
              child: SizedBox.fromSize(
                size: _bookSize,
                child: widget.reverse
                    ? Transform.flip(flipX: true, child: book)
                    : book,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Faster than the long press of what is on the page, so it wins at the edges.
class _HoldRecognizer extends LongPressGestureRecognizer {
  _HoldRecognizer(Duration duration, this.canHold) : super(duration: duration);

  final bool Function(Offset position) canHold;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      canHold(event.localPosition) && super.isPointerAllowed(event);
}

/// Lets the paper rise above and below the page, but not past the spine.
class _SpineClipper extends CustomClipper<Rect> {
  const _SpineClipper();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, -size.height, size.width * 2, size.height * 2);

  @override
  bool shouldReclip(_SpineClipper oldClipper) => false;
}

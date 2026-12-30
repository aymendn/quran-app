import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/features/memorize/domain/page_lines.dart';
import 'package:quran_app/features/memorize/presentation/memorize_controller.dart';

/// Hides the parts of a page that are still to be recited. It goes over the
/// image of the page, and is white like it: the theme colors both.
class MemorizeCover extends ConsumerStatefulWidget {
  const MemorizeCover({super.key, required this.page});

  final int page;

  @override
  ConsumerState<MemorizeCover> createState() => _MemorizeCoverState();
}

class _MemorizeCoverState extends ConsumerState<MemorizeCover>
    with TickerProviderStateMixin {
  List<PagePart> _parts = const [];

  /// How much of each part is shown, from 0 to 1.
  List<AnimationController> _shown = const [];

  @override
  void initState() {
    super.initState();
    _follow(ref.read(memorizeProvider));
  }

  @override
  void didUpdateWidget(MemorizeCover old) {
    super.didUpdateWidget(old);
    if (old.page != widget.page) _follow(ref.read(memorizeProvider));
  }

  @override
  void dispose() {
    _clear();
    super.dispose();
  }

  void _clear() {
    for (final controller in _shown) {
      controller.dispose();
    }
    _shown = const [];
  }

  void _follow(MemorizeState state) {
    final parts = state.partsOn(widget.page);
    final shown = state.shownOn(widget.page);
    if (!identical(parts, _parts)) {
      _clear();
      _parts = parts;
      _shown = [
        for (final (i, part) in parts.indexed)
          AnimationController(
            vsync: this,
            duration: _durationOf(part),
            reverseDuration: const Duration(milliseconds: 180),
            value: shown.contains(i) ? 1 : 0,
          ),
      ];
      return;
    }
    if (_shown.isEmpty) return;
    final isStill = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    for (final (i, controller) in _shown.indexed) {
      final target = shown.contains(i) ? 1.0 : 0.0;
      if (isStill) {
        controller.value = target;
      } else if (target == 1) {
        controller.forward();
      } else {
        controller.reverse();
      }
    }
  }

  /// Long verses take longer, but nobody should have to wait.
  static Duration _durationOf(PagePart part) {
    final width = part.pieces.fold(.0, (sum, piece) => sum + piece.width);
    return Duration(milliseconds: min(700, 240 + (width * 90).round()));
  }

  void _toggleAt(Offset position, Size size) {
    final point = Offset(position.dx / size.width, position.dy / size.height);
    final index = _parts.indexWhere((part) => part.contains(point));
    if (index < 0) return;
    HapticFeedback.selectionClick();
    ref.read(memorizeProvider.notifier).togglePart(widget.page, index);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(memorizeProvider, (_, state) => setState(() => _follow(state)));
    if (_parts.isEmpty) return const SizedBox.expand();

    return LayoutBuilder(
      builder: (context, constraints) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onLongPressStart: (details) =>
            _toggleAt(details.localPosition, constraints.biggest),
        child: CustomPaint(
          size: Size.infinite,
          painter: _CoverPainter(_parts, _shown),
        ),
      ),
    );
  }
}

class _CoverPainter extends CustomPainter {
  _CoverPainter(this.parts, this.shown)
      : super(repaint: Listenable.merge(shown));

  final List<PagePart> parts;
  final List<Animation<double>> shown;

  static const _paper = Color(0xFFFFFFFF);
  static const _rule = Color(0x2E000000);

  /// Where a line of text stands, from the top of its space.
  static const _baseline = .7;

  /// The width of the soft edge that uncovers a part.
  static const _softness = .12;

  @override
  void paint(Canvas canvas, Size size) {
    // Together, or thin lines would show between them
    final hidden = Path();
    for (final (i, part) in parts.indexed) {
      if (!shown[i].isDismissed) continue;
      for (final piece in part.pieces) {
        hidden.addPath(piece.outline(size), Offset.zero);
      }
    }
    canvas.drawPath(hidden, Paint()..color = _paper);

    for (final (i, part) in parts.indexed) {
      if (shown[i].isCompleted) continue;
      if (shown[i].isDismissed) {
        for (final piece in part.pieces) {
          _drawRule(canvas, size, piece, Paint()..color = _rule);
        }
      } else {
        _paintMoving(canvas, size, part, shown[i].value);
      }
    }
  }

  /// Uncovers from right to left, line after line, like it is read.
  void _paintMoving(Canvas canvas, Size size, PagePart part, double value) {
    final total = part.pieces.fold(.0, (sum, piece) => sum + piece.width);
    final front =
        Curves.easeInOutSine.transform(value) * (total + _softness);
    var before = .0;
    for (final piece in part.pieces) {
      // Shown on the right of this, hidden on the left of the soft edge
      final edge = (piece.right - (front - before)) * size.width;
      before += piece.width;
      if (edge + _softness * size.width <= piece.left * size.width) continue;

      Paint fade(Color color) => Paint()
        ..shader = LinearGradient(
          colors: [color, color.withValues(alpha: 0)],
        ).createShader(
          Rect.fromLTWH(edge, 0, _softness * size.width, size.height),
        );
      canvas.drawPath(piece.outline(size), fade(_paper));
      _drawRule(canvas, size, piece, fade(_rule));
    }
  }

  /// A thin line in place of the text, like on writing paper.
  void _drawRule(Canvas canvas, Size size, LinePiece piece, Paint paint) {
    final bounds = piece.bounds;
    final y = (bounds.top + bounds.height * _baseline) * size.height;
    final inset = .012 * size.width;
    canvas.drawLine(
      Offset(bounds.left * size.width + inset, y),
      Offset(bounds.right * size.width - inset, y),
      paint
        ..strokeWidth = max(1, size.width * .0022)
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_CoverPainter old) =>
      old.parts != parts || old.shown != shown;
}

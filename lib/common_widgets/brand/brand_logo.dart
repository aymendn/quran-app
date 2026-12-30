import 'package:flutter/material.dart';
import 'package:quran_app/common_widgets/brand/logo_shape.dart';
import 'package:quran_app/extensions/context_extensions.dart';

/// The logo, which is written by hand when it first shows: the page comes in,
/// then the letter, then its dots.
class BrandLogo extends StatefulWidget {
  const BrandLogo({super.key, required this.size, this.delay = Duration.zero});

  final double size;

  /// How long nothing is there.
  final Duration delay;

  static const writing = Duration(milliseconds: 1000);

  @override
  State<BrandLogo> createState() => _BrandLogoState();
}

class _BrandLogoState extends State<BrandLogo>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.delay + BrandLogo.writing,
  );
  late final _written = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      widget.delay.inMilliseconds / _controller.duration!.inMilliseconds,
      1,
    ),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (_controller.isDismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _written.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LogoWriting(
      written: _written,
      size: widget.size,
      color: context.colors.logo,
    );
  }
}

/// The logo while it is written, led by an animation from 0 to 1.
class LogoWriting extends StatelessWidget {
  const LogoWriting({
    super.key,
    required this.written,
    required this.size,
    required this.color,
  });

  /// When the page is there, still empty.
  static const emptyPage = .12;

  final Animation<double> written;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.square(size),
        painter: _WritingPainter(written, color),
      ),
    );
  }
}

class _WritingPainter extends CustomPainter {
  _WritingPainter(this.written, this.color) : super(repaint: written);

  final Animation<double> written;
  final Color color;

  static const _page = Interval(0, .2, curve: Curves.easeOutCubic);
  static const _letter = Interval(LogoWriting.emptyPage, .84, curve: Curves.easeInOutCubic);
  static const _dots = [
    Interval(.7, .89, curve: Curves.easeOutBack),
    Interval(.81, 1, curve: Curves.easeOutBack),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()..color = color;
    final t = written.value;
    canvas.scale(size.width / LogoShape.size);
    if (t >= 1) {
      canvas.drawPath(LogoShape.whole, ink);
      return;
    }
    if (t <= 0) return;

    final shown = _page.transform(t);
    final growth = .92 + .08 * shown;
    canvas
      ..translate(LogoShape.center.dx, LogoShape.center.dy)
      ..scale(growth)
      ..translate(-LogoShape.center.dx, -LogoShape.center.dy);

    // What is written is cut out of the page
    final cut = Paint()..blendMode = BlendMode.clear;
    canvas.saveLayer(
      LogoShape.page.getBounds().inflate(1),
      Paint()..color = Color.fromRGBO(0, 0, 0, shown),
    );
    canvas.drawPath(LogoShape.page, ink);

    canvas.save();
    canvas.clipPath(LogoShape.qaf);
    final pen = LogoShape.pen;
    canvas.drawPath(
      pen.extractPath(0, pen.length * _letter.transform(t)),
      Paint()
        ..blendMode = BlendMode.clear
        ..style = PaintingStyle.stroke
        ..strokeWidth = LogoShape.penWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
    canvas.drawPath(LogoShape.eye, ink);

    for (final (index, dot) in LogoShape.dots.indexed) {
      final scale = _dots[index].transform(t);
      if (scale <= 0) continue;
      final center = dot.getBounds().center;
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..scale(scale)
        ..translate(-center.dx, -center.dy)
        ..drawPath(dot, cut)
        ..restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WritingPainter old) =>
      old.color != color || old.written != written;
}

/// The logo as a progress bar: it fills from the bottom.
class LogoProgress extends StatelessWidget {
  const LogoProgress({super.key, required this.size, required this.progress});

  final double size;

  /// From 0 to 1.
  final double progress;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: progress),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, filled, _) => RepaintBoundary(
        child: CustomPaint(
          size: Size.square(size),
          painter: _FillPainter(
            filled,
            color: context.colors.logo,
            emptyColor: context.colors.stroke,
          ),
        ),
      ),
    );
  }
}

class _FillPainter extends CustomPainter {
  const _FillPainter(
    this.filled, {
    required this.color,
    required this.emptyColor,
  });

  final double filled;
  final Color color;
  final Color emptyColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / LogoShape.size);
    canvas.drawPath(LogoShape.whole, Paint()..color = emptyColor);
    if (filled <= 0) return;
    canvas.clipRect(Rect.fromLTRB(
      0,
      LogoShape.size * (1 - filled),
      LogoShape.size,
      LogoShape.size,
    ));
    canvas.drawPath(LogoShape.whole, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_FillPainter old) =>
      old.filled != filled ||
      old.color != color ||
      old.emptyColor != emptyColor;
}

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:quran_app/common_widgets/brand/logo_shape.dart';
import 'package:quran_app/theme/colors.dart';

/// Takes over from the splash screen of the system. It starts with the same
/// picture, then the page of the logo grows until the app is all that is seen.
///
/// The app is already there behind it, and can be used at once.
class LaunchReveal extends StatefulWidget {
  const LaunchReveal({super.key, required this.child});

  final Widget child;

  static const duration = Duration(milliseconds: 620);

  /// As large as in assets/brand/splash.png.
  static const logoSize = 121.0;

  @override
  State<LaunchReveal> createState() => _LaunchRevealState();
}

class _LaunchRevealState extends State<LaunchReveal>
    with SingleTickerProviderStateMixin {
  late final _controller =
      AnimationController(vsync: this, duration: LaunchReveal.duration)
        ..addStatusListener((status) {
          if (status.isCompleted) setState(() {});
        });

  @override
  void initState() {
    super.initState();
    // The first frame takes long, and must not count
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_controller.isCompleted) _controller.forward();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) _controller.value = 1;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (!_controller.isCompleted)
          IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(painter: _RevealPainter(_controller)),
            ),
          ),
      ],
    );
  }
}

class _RevealPainter extends CustomPainter {
  _RevealPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  static const _growth = Interval(.12, 1, curve: Curves.easeInOutCubic);
  static const _fade = Interval(.12, .55, curve: Curves.easeOut);

  @override
  void paint(Canvas canvas, Size size) {
    final emerald = Paint()..color = AppColors.emerald;
    final growth = _growth.transform(animation.value);
    final opacity = 1 - _fade.transform(animation.value);

    const start = LaunchReveal.logoSize / LogoShape.size;
    final end = max(
      size.width / LogoShape.inside.width,
      size.height / LogoShape.inside.height,
    );
    // Grows by the same factor each moment, which looks even
    final scale = start * pow(max(end / start, 1), growth);

    canvas.clipRect(Offset.zero & size);
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    canvas.translate(-LogoShape.center.dx, -LogoShape.center.dy);

    final window = Rect.fromCenter(
      center: LogoShape.center,
      width: size.width / scale + 2,
      height: size.height / scale + 2,
    );
    final around = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(window);
    if (growth > 0) around.addPath(LogoShape.page, Offset.zero);
    canvas.drawPath(around, emerald);

    if (opacity <= 0) return;
    if (growth > 0) {
      emerald.color = AppColors.emerald.withValues(alpha: opacity);
      canvas.drawPath(LogoShape.page, emerald);
    }
    canvas.drawPath(
      LogoShape.whole,
      Paint()..color = AppColors.ivory.withValues(alpha: opacity),
    );
  }

  @override
  bool shouldRepaint(_RevealPainter old) => old.animation != animation;
}

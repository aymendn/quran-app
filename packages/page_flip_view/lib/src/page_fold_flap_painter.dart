import 'dart:ui' as ui;

import 'page_fold.dart';
import 'page_fold_shading.dart';
import 'package:flutter/widgets.dart';

class PageFoldFlapPainter extends CustomPainter {
  const PageFoldFlapPainter(this.fold, {this.isDark = false});

  final PageFold fold;

  /// Whether the paper is dark.
  final bool isDark;

  static const double shadeWidth = 173;
  static const double highlightWidth = 78;
  static const double edgeWidth = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final shading = PageFoldShading(fold.progress, fold.foldDistance);
    final inward = -fold.normal;
    final reach = shading.reach;
    final origin = fold.foldPoint;

    canvas.save();
    canvas.clipPath(fold.flapPath);

    paintBand(canvas, origin, origin + inward * (shadeWidth * reach), [
      isDark
          ? Color.fromRGBO(0, 0, 0, shading.frontOpacity)
          : Color.fromRGBO(103, 102, 102, shading.frontOpacity),
      isDark ? const Color(0x00000000) : const Color(0x00696969),
    ]);

    final highlightStart = origin + inward * (8 * reach);
    paintBand(
      canvas,
      highlightStart,
      highlightStart + inward * (highlightWidth * reach),
      [
        const Color(0x00FFFFFF),
        Color.fromRGBO(
          255,
          255,
          255,
          shading.highlightOpacity * (isDark ? 0.2 : 1),
        ),
        const Color(0x00FFFFFF),
      ],
      const [0, 0.5, 1],
    );

    paintBand(canvas, origin, origin + inward * edgeWidth, [
      Color.fromRGBO(19, 19, 19, 0.44 * shading.edgeOpacity),
      const Color(0x00131313),
    ]);

    if (isDark) {
      // A shadow can't be seen there, so light shows where the paper ends
      canvas.drawPath(
        fold.flapPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Color.fromRGBO(255, 255, 255, 0.5 * shading.edgeOpacity),
      );
    }

    canvas.restore();
  }

  void paintBand(
    Canvas canvas,
    Offset from,
    Offset to,
    List<Color> colors, [
    List<double>? stops,
  ]) {
    if ((to - from).distanceSquared < 1) return;
    canvas.drawPaint(
      Paint()..shader = ui.Gradient.linear(from, to, colors, stops),
    );
  }

  @override
  bool shouldRepaint(PageFoldFlapPainter oldDelegate) =>
      oldDelegate.fold != fold || oldDelegate.isDark != isDark;
}

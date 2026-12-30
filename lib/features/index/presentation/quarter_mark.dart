import 'dart:math';

import 'package:flutter/material.dart';
import 'package:quran_app/extensions/context_extensions.dart';

/// The number of the hizb at its start, then a circle that fills up with each
/// quarter.
class QuarterMark extends StatelessWidget {
  const QuarterMark({super.key, required this.hizb, required this.part});

  final int hizb;

  /// How many quarters of the hizb came before, 0 to 3.
  final int part;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 40,
      child: part == 0
          ? DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: context.colors.textPrimary,
                  width: 1.5,
                ),
              ),
              child: Center(
                child: Text(
                  '$hizb',
                  textScaler: TextScaler.noScaling,
                  style: context.textTheme.bodySmall
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            )
          : Center(
              child: QuarterPie(
                part: part,
                size: 20,
                fill: context.colors.textSecondary,
                outline: context.colors.strokeDarker,
              ),
            ),
    );
  }
}

/// A circle that fills up with each quarter of a hizb.
class QuarterPie extends StatelessWidget {
  const QuarterPie({
    super.key,
    required this.part,
    required this.size,
    required this.fill,
    required this.outline,
  });

  /// How many quarters of the hizb came before, 0 to 3.
  final int part;
  final double size;
  final Color fill;
  final Color outline;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _PiePainter(part / 4, fill: fill, outline: outline),
    );
  }
}

class _PiePainter extends CustomPainter {
  const _PiePainter(this.value, {required this.fill, required this.outline});

  final double value;
  final Color fill;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    final circle = Offset.zero & size;
    canvas
      ..drawArc(circle, -pi / 2, 2 * pi * value, true, Paint()..color = fill)
      ..drawOval(
        circle,
        Paint()
          ..color = outline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
  }

  @override
  bool shouldRepaint(_PiePainter old) =>
      old.value != value || old.fill != fill || old.outline != outline;
}

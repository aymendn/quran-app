import 'dart:ui';

import 'package:quran_app/common_widgets/brand/logo_shape.g.dart';

/// The logo, a qaf cut out of a page, in parts that can be animated. All are in
/// a square of [size].
abstract final class LogoShape {
  static const size = 240.0;
  static const center = Offset(size / 2, size / 2);

  /// A rectangle that lies within the page, around [center].
  static const inside = Size(160, 196);

  /// The page before anything is written on it.
  static final page = _polygon(pagePoints);

  /// The letter without its dots. The [eye] is not cut out of it.
  static final qaf = _polygon(qafPoints);
  static final eye = _polygon(eyePoints);

  /// In the order they are written.
  static final dots = [_polygon(rightDotPoints), _polygon(leftDotPoints)];

  static final whole = Path.combine(
    PathOperation.difference,
    page,
    dots.fold(
      Path.combine(PathOperation.difference, qaf, eye),
      (path, dot) => path..addPath(dot, Offset.zero),
    ),
  );

  /// Wide enough for the pen to cover all of [qaf] on its way.
  static const penWidth = 36.0;

  /// The way of the pen: around the eye, down, and out to the left.
  static final pen = _curve(const [
    Offset(147, 126),
    Offset(135, 125),
    Offset(124, 115),
    Offset(127, 103),
    Offset(138, 89),
    Offset(149, 77),
    Offset(161, 74),
    Offset(171, 82),
    Offset(176, 102),
    Offset(173, 121),
    Offset(162, 140),
    Offset(149, 159),
    Offset(131, 173),
    Offset(108, 182),
    Offset(80, 185),
    Offset(52, 182),
    Offset(28, 175),
  ]).computeMetrics().single;

  static Path _polygon(String points) {
    final numbers = points.split(' ').map(double.parse).toList();
    return Path()
      ..addPolygon([
        for (var i = 0; i < numbers.length; i += 2)
          Offset(numbers[i], numbers[i + 1]),
      ], true);
  }

  /// A smooth line through [points].
  static Path _curve(List<Offset> points) {
    Offset at(int i) => points[i.clamp(0, points.length - 1)];
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final a = at(i) + (at(i + 1) - at(i - 1)) / 6;
      final b = at(i + 1) - (at(i + 2) - at(i)) / 6;
      path.cubicTo(a.dx, a.dy, b.dx, b.dy, at(i + 1).dx, at(i + 1).dy);
    }
    return path;
  }
}

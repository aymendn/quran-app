import 'package:flutter/material.dart';

class InvertColor extends StatelessWidget {
  const InvertColor({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isInvert = Theme.of(context).brightness == Brightness.dark;

    if (!isInvert) return child;

    // Swaps light and dark but keeps the hues, as tajweed colors have meaning
    final colorMatrix = <double>[
      0.574, -1.430, -0.144, 0, 255, // Red
      -0.426, -0.430, -0.144, 0, 255, // Green
      -0.426, -1.430, 0.856, 0, 255, // Blue
      0, 0, 0, 1.2, 0, // Alpha
    ];

    return ColorFiltered(
      colorFilter: ColorFilter.matrix(colorMatrix),
      child: child,
    );
  }
}

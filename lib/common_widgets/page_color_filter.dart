import 'package:flutter/material.dart';
import 'package:quran_app/extensions/context_extensions.dart';

/// Shows a page printed in black on white in the colors of the theme.
class PageColorFilter extends StatelessWidget {
  const PageColorFilter({
    super.key,
    required this.child,
  });

  final Widget child;

  /// Swaps light and dark but keeps the hues, as tajweed colors have meaning.
  static const _inverted = ColorFilter.matrix([
    0.574, -1.430, -0.144, 0, 255, // Red
    -0.426, -0.430, -0.144, 0, 255, // Green
    -0.426, -1.430, 0.856, 0, 255, // Blue
    0, 0, 0, 1.2, 0, // Alpha
  ]);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final paper = colors.quranPageBackground;
    if (!colors.invertsQuranPage && paper == const Color(0xFFFFFFFF)) {
      return child;
    }

    return ColorFiltered(
      colorFilter: colors.invertsQuranPage
          ? _inverted
          // White becomes the paper, and the ink stays dark
          : ColorFilter.mode(paper, BlendMode.modulate),
      child: child,
    );
  }
}

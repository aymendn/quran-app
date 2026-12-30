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
  /// White becomes [paper], and black becomes white.
  static ColorFilter _inverted(Color paper) {
    final (r, g, b) = (1 - paper.r, 1 - paper.g, 1 - paper.b);
    return ColorFilter.matrix([
      0.574 * r, -1.430 * r, -0.144 * r, 0, 255, // Red
      -0.426 * g, -0.430 * g, -0.144 * g, 0, 255, // Green
      -0.426 * b, -1.430 * b, 0.856 * b, 0, 255, // Blue
      0, 0, 0, 1.2, 0, // Alpha
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final paper = colors.quranPageBackground;
    if (!colors.invertsQuranPage && paper == const Color(0xFFFFFFFF)) {
      return child;
    }

    return ColorFiltered(
      colorFilter: colors.invertsQuranPage
          ? _inverted(paper)
          // White becomes the paper, and the ink stays dark
          : ColorFilter.mode(paper, BlendMode.modulate),
      child: child,
    );
  }
}

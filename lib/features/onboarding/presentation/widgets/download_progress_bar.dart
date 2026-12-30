import 'package:flutter/material.dart';

class DownloadProgressBar extends StatelessWidget {
  const DownloadProgressBar({super.key, this.progress});

  /// From 0 to 1, or null while there is nothing to measure.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final progress = this.progress;
    if (progress == null) return _bar(null);

    // The news come in steps
    return TweenAnimationBuilder<double>(
      tween: Tween(end: progress),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (_, value, _) => _bar(value),
    );
  }

  Widget _bar(double? value) => LinearProgressIndicator(
        value: value,
        minHeight: 6,
        borderRadius: BorderRadius.circular(3),
      );
}

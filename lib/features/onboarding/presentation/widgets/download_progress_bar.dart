import 'package:flutter/material.dart';

class DownloadProgressBar extends StatelessWidget {
  const DownloadProgressBar({super.key, this.progress});

  /// From 0 to 1, or null while there is nothing to measure.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    return LinearProgressIndicator(
      value: progress,
      minHeight: 6,
      borderRadius: BorderRadius.zero,
    );
  }
}

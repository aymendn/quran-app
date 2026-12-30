import 'package:flutter/widgets.dart';

/// Keeps lists and texts from getting too wide to read.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, this.maxWidth = 640, required this.child});

  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}

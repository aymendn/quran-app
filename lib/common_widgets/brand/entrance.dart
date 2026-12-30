import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Lets the parts of a screen come in one after the other, in the order of
/// their [index].
class Entrance extends StatelessWidget {
  const Entrance({
    super.key,
    required this.index,
    this.delay = Duration.zero,
    required this.child,
  });

  final int index;

  /// Before the first one.
  final Duration delay;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return child
        .animate(delay: delay + (45 * index).ms)
        .fadeIn(duration: 240.ms, curve: Curves.easeOut)
        .moveY(begin: 14, duration: 360.ms, curve: Curves.easeOutCubic);
  }
}

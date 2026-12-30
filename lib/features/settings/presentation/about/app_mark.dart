import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:quran_app/common_widgets/brand/brand_logo.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/i18n/strings.g.dart';

/// From pubspec.yaml, as it was when the app was built.
final appVersionProvider = FutureProvider<String>(
  (ref) async => (await PackageInfo.fromPlatform()).version,
);

/// The logo in gray, with the version of the app. It gets its color under a
/// mouse. With a tap, its page turns, and the letter is written on the new one.
class AppMark extends ConsumerStatefulWidget {
  const AppMark({super.key});

  @override
  ConsumerState<AppMark> createState() => _AppMarkState();
}

class _AppMarkState extends ConsumerState<AppMark>
    with SingleTickerProviderStateMixin {
  static const _size = 64.0;

  /// The part of the animation in which the page turns.
  static const _turn = .3;

  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
    value: 1,
  )..addStatusListener((status) {
      if (status.isCompleted) _fadeSoon();
    });

  /// The old page stays written until it is seen from its edge.
  late final _written = _controller.drive(TweenSequence([
    TweenSequenceItem(tween: ConstantTween(1.0), weight: _turn / 2),
    TweenSequenceItem(
      tween: ConstantTween(LogoWriting.emptyPage),
      weight: _turn / 2,
    ),
    TweenSequenceItem(
      tween: Tween(begin: LogoWriting.emptyPage, end: 1.0),
      weight: 1 - _turn,
    ),
  ]));

  Timer? _fading;
  bool _isHovered = false;

  /// Keeps the color for a moment, as a finger does not hover.
  bool _isPlayed = false;

  void _fadeSoon() {
    _fading = Timer(const Duration(milliseconds: 900), () {
      setState(() => _isPlayed = false);
    });
  }

  void _play() {
    if (_controller.isAnimating) return;
    HapticFeedback.lightImpact();
    _fading?.cancel();
    setState(() => _isPlayed = true);
    if (MediaQuery.disableAnimationsOf(context)) {
      // Only the color changes
      _fadeSoon();
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _fading?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// Turns to the edge, and comes back from the other side.
  Matrix4 get _rotation {
    final t = Curves.easeInOut.transform(
      min(_controller.value / _turn, 1),
    );
    final angle = pi * (t < .5 ? t : t - 1);
    return Matrix4.identity()
      ..setEntry(3, 2, .004)
      ..rotateY(angle);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final version = ref.watch(appVersionProvider).value;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _play,
        // It does nothing useful
        excludeFromSemantics: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<Color?>(
                tween: ColorTween(
                  end: _isHovered || _isPlayed
                      ? colors.logo
                      : colors.strokeDarker,
                ),
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOut,
                builder: (_, color, _) => AnimatedBuilder(
                  animation: _controller,
                  builder: (_, child) => Transform(
                    alignment: Alignment.center,
                    transform: _rotation,
                    child: child,
                  ),
                  child: LogoWriting(
                    written: _written,
                    size: _size,
                    color: color!,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Keeps its place while the version is read
              Text(
                version == null ? '' : context.t.version(version: version),
                style: context.textTheme.labelSmall
                    ?.copyWith(color: colors.label, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

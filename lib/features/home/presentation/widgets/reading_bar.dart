import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/layout/window_layout.dart';

/// A dark edge of the screen that fades into the page, with controls on it. It
/// comes and goes with a tap on the page.
///
/// It is dark in both themes, to stand out from the page.
class ReadingBar extends HookConsumerWidget {
  const ReadingBar.top({super.key, required this.builder}) : _isTop = true;
  const ReadingBar.bottom({super.key, required this.builder}) : _isTop = false;

  final bool _isTop;

  /// The motion is for [BarEntrance].
  final Widget Function(BuildContext context, BarMotion motion) builder;

  /// How far it fades over the page, beyond the controls.
  static const _tallFade = 76.0;
  static const _shortFade = 44.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isStill = MediaQuery.disableAnimationsOf(context);
    final isShown = ref.watch(
      homeControllerProvider.select((home) => home.isShowMenu),
    );
    Duration ms(int duration) => Duration(milliseconds: isStill ? 0 : duration);
    final enter = useAnimationController(
      duration: ms(460),
      initialValue: isShown ? 1 : 0,
    );
    final stay = useAnimationController(
      duration: ms(120),
      reverseDuration: ms(220),
      initialValue: isShown ? 1 : 0,
    );
    final motion = useMemoized(() => BarMotion(enter, stay), [enter, stay]);
    ref.listen(homeControllerProvider.select((home) => home.isShowMenu), (
      _,
      isShown,
    ) {
      if (!isShown) {
        enter.stop();
        stay.reverse();
        return;
      }
      // Tapped again while leaving, it goes on from where it is
      if (stay.isDismissed) {
        enter.value = 0;
        stay.value = 1;
      } else {
        stay.forward();
      }
      enter.forward();
    });

    final isShort = WindowLayout.of(context).isShort;
    final fade = isShort ? _shortFade : _tallFade;
    final color = context.colors.onOverlay;
    // Phones have the status bar or home indicator as room, windows have none
    final inset = MediaQuery.viewPaddingOf(context);
    final room = _isTop
        ? (inset.top > 0 || isShort ? 4.0 : 16.0)
        : (inset.bottom > 0 || isShort ? 2.0 : 12.0);

    final bar = CustomPaint(
      painter: _EdgePainter(
        context.colors.overlay,
        isTop: _isTop,
        fade: fade,
        motion: motion,
      ),
      child: Padding(
        padding: EdgeInsets.only(
          top: _isTop ? 0 : fade,
          bottom: _isTop ? fade : 0,
        ),
        child: GestureDetector(
          // Missing a button must not close the bars
          behavior: HitTestBehavior.opaque,
          onTap: () {},
          child: SafeArea(
            top: _isTop,
            bottom: !_isTop,
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isShort ? 760 : 640),
                child: Padding(
                  padding: EdgeInsets.only(
                    top: _isTop ? room : 0,
                    bottom: _isTop ? 0 : room,
                  ),
                  // Light shapes look bolder on dark, so they are thinner here
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color: color,
                      weight: 300,
                      grade: -25,
                      opticalSize: 24,
                    ),
                    child: Material(
                      type: MaterialType.transparency,
                      child: builder(context, motion),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return AnimatedBuilder(
      animation: stay,
      builder: (_, child) => motion.isGone ? const SizedBox.shrink() : child!,
      child: IgnorePointer(ignoring: !isShown, child: bar),
    );
  }
}

/// How a [ReadingBar] comes and goes. The dark edge stays in place and only
/// fades, the controls also move a little.
class BarMotion {
  BarMotion(this._enter, this._stay)
    : listenable = Listenable.merge([_enter, _stay]);

  final Animation<double> _enter;

  /// Goes from 1 to 0 while leaving.
  final Animation<double> _stay;
  final Listenable listenable;

  bool get isGone => _stay.isDismissed;

  /// It is dark before the controls arrive, and until they are gone.
  double get edge =>
      const Interval(0, .4, curve: Curves.easeOut).transform(_enter.value) *
      const Interval(0, .8, curve: Curves.easeOut).transform(_stay.value);

  double get _controls =>
      const Interval(.35, 1, curve: Curves.easeOut).transform(_stay.value);

  double opacity(int order) =>
      Interval(
        _start(order),
        _start(order) + .35,
        curve: Curves.easeOut,
      ).transform(_enter.value) *
      _controls;

  /// How far it still is from its place, from 1 to 0.
  double distance(int order) {
    // Fast at first, with a long soft landing
    final entered = Interval(
      _start(order),
      _start(order) + .6,
      curve: const Cubic(.16, 1, .3, 1),
    ).transform(_enter.value);
    return 1 - entered + .4 * (1 - _controls);
  }

  static double _start(int order) => (.14 + order * .09).clamp(0.0, .4);
}

/// Lets the parts of a [ReadingBar] arrive one after another. They leave
/// together.
class BarEntrance extends StatelessWidget {
  const BarEntrance({
    super.key,
    required this.motion,
    required this.order,
    required this.child,
    this.from = 14,
  });

  final BarMotion motion;

  /// From 0.
  final int order;

  /// Where it comes from: above if negative, below if positive.
  final double from;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: motion.listenable,
      builder: (_, child) => Opacity(
        opacity: motion.opacity(order),
        child: Transform.translate(
          offset: Offset(0, from * motion.distance(order)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class _EdgePainter extends CustomPainter {
  _EdgePainter(
    this.color, {
    required this.isTop,
    required this.fade,
    required this.motion,
  }) : super(repaint: motion.listenable);

  final Color color;
  final bool isTop;
  final double fade;
  final BarMotion motion;

  /// The fade starts a little behind the controls, so it has no visible start.
  static const _overlap = 14.0;

  /// How dark it is along the fade. It falls slowly at both ends.
  static const _alphas = [
    1.0,
    .97,
    .89,
    .76,
    .59,
    .41,
    .25,
    .13,
    .05,
    .015,
    .0,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final shown = color.a * motion.edge;
    final start = (1 - (fade + _overlap) / size.height).clamp(0.0, 1.0);
    final last = _alphas.length - 1;
    final shader = LinearGradient(
      begin: isTop ? Alignment.topCenter : Alignment.bottomCenter,
      end: isTop ? Alignment.bottomCenter : Alignment.topCenter,
      colors: [
        for (final alpha in _alphas) color.withValues(alpha: shown * alpha),
      ],
      stops: [for (var i = 0; i <= last; i++) start + (1 - start) * i / last],
    ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  /// Taps on the fade are for the page.
  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_EdgePainter old) =>
      old.color != color ||
      old.motion != motion ||
      old.isTop != isTop ||
      old.fade != fade;
}

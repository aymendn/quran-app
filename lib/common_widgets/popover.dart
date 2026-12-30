import 'dart:math';

import 'package:flutter/material.dart';
import 'package:quran_app/extensions/context_extensions.dart';

/// Opens [child] next to the widget of [context], like a button. What is behind
/// is not darkened, and closes it with a tap.
Future<void> showPopover(
  BuildContext context, {
  double width = 320,
  required Widget child,
}) {
  return Navigator.of(context, rootNavigator: true).push(
    _PopoverRoute(
      anchor: context,
      width: width,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      isStill: MediaQuery.disableAnimationsOf(context),
      child: child,
    ),
  );
}

class _PopoverRoute extends PopupRoute<void> {
  _PopoverRoute({
    required this.anchor,
    required this.width,
    required this.barrierLabel,
    required this.isStill,
    required this.child,
  });

  final BuildContext anchor;
  final double width;
  final bool isStill;
  final Widget child;

  @override
  final String barrierLabel;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration =>
      isStill ? Duration.zero : const Duration(milliseconds: 200);

  @override
  Duration get reverseTransitionDuration =>
      isStill ? Duration.zero : const Duration(milliseconds: 130);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) =>
      _Popover(
        anchor: anchor,
        width: width,
        animation: animation,
        child: child,
      );
}

class _Popover extends StatefulWidget {
  const _Popover({
    required this.anchor,
    required this.width,
    required this.animation,
    required this.child,
  });

  final BuildContext anchor;
  final double width;
  final Animation<double> animation;
  final Widget child;

  @override
  State<_Popover> createState() => _PopoverState();
}

class _PopoverState extends State<_Popover> {
  late Rect _anchor = _findAnchor() ?? Rect.zero;
  late final _opening = CurvedAnimation(
    parent: widget.animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  Size? _window;

  /// Null if it is gone, as a smaller window has fewer buttons.
  Rect? _findAnchor() {
    if (!widget.anchor.mounted) return null;
    final box = widget.anchor.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final window = MediaQuery.sizeOf(context);
    final isResized = _window != null && _window != window;
    _window = window;
    if (!isResized) return;
    // The anchor only moves when the screen below is laid out
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_findAnchor() case final anchor?) setState(() => _anchor = anchor);
    });
  }

  @override
  void dispose() {
    _opening.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return CustomSingleChildLayout(
      delegate: _PopoverLayout(
        anchor: _anchor,
        width: widget.width,
        safeArea: MediaQuery.paddingOf(context),
        direction: context.direction,
      ),
      child: FadeTransition(
        opacity: _opening,
        child: ScaleTransition(
          scale: Tween(begin: .96, end: 1.0).animate(_opening),
          alignment: Alignment.topCenter,
          child: Material(
            color: colors.menu,
            elevation: 12,
            shadowColor: Colors.black54,
            surfaceTintColor: Colors.transparent,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colors.stroke),
            ),
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              removeBottom: true,
              removeLeft: true,
              removeRight: true,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Below the anchor, or as close to it as the window allows.
class _PopoverLayout extends SingleChildLayoutDelegate {
  _PopoverLayout({
    required this.anchor,
    required this.width,
    required this.safeArea,
    required this.direction,
  });

  final Rect anchor;
  final double width;
  final EdgeInsets safeArea;
  final TextDirection direction;

  static const _gap = 6.0;
  static const _margin = 8.0;

  EdgeInsets get _insets => safeArea + const EdgeInsets.all(_margin);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final space = _insets.deflateSize(constraints.biggest);
    return BoxConstraints(
      minWidth: min(width, space.width),
      maxWidth: min(width, space.width),
      maxHeight: space.height,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    // Under the middle of a button, or the end of a wide row
    final left = anchor.width <= childSize.width
        ? anchor.center.dx - childSize.width / 2
        : direction == TextDirection.ltr
            ? anchor.right - childSize.width - _margin
            : anchor.left + _margin;
    final room = _insets.deflateRect(Offset.zero & size);
    return Offset(
      left.clamp(room.left, max(room.left, room.right - childSize.width)),
      (anchor.bottom + _gap)
          .clamp(room.top, max(room.top, room.bottom - childSize.height)),
    );
  }

  @override
  bool shouldRelayout(_PopoverLayout old) =>
      old.anchor != anchor ||
      old.width != width ||
      old.safeArea != safeArea ||
      old.direction != direction;
}

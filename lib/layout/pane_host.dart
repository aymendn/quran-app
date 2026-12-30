import 'dart:math';

import 'package:flutter/material.dart';
import 'package:quran_app/extensions/context_extensions.dart';

/// How something is shown beside or over the page. Its content uses this to
/// close itself, and works the same outside of a pane.
class Pane extends InheritedWidget {
  const Pane({
    super.key,
    required this.isDocked,
    required this.close,
    required super.child,
  });

  /// Whether it stays open beside the page. If not, it covers the page.
  final bool isDocked;
  final VoidCallback close;

  static Pane? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Pane>();

  @override
  bool updateShouldNotify(Pane old) => old.isDocked != isDocked;
}

/// Shows [pane] at the start side: beside [body] if [isDocked], or over it.
///
/// Both stay at the same place in the tree, so they keep their state when the
/// window is resized or turned.
class PaneHost extends StatefulWidget {
  const PaneHost({
    super.key,
    required this.isDocked,
    required this.onClose,
    required this.body,
    this.pane,
  });

  final bool isDocked;
  final VoidCallback onClose;
  final Widget body;

  /// Null when closed.
  final Widget? pane;

  static const dockedWidth = 360.0;
  static const _overlayWidth = 400.0;

  /// In a narrower window, it covers everything.
  static const _minWindowWidth = 600.0;

  @override
  State<PaneHost> createState() => _PaneHostState();
}

class _PaneHostState extends State<PaneHost>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    value: widget.pane == null ? 0 : 1,
    duration: const Duration(milliseconds: 320),
    reverseDuration: const Duration(milliseconds: 220),
  );
  late final _opening = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  /// Stays until it is out of sight.
  late Widget? _pane = widget.pane;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status.isDismissed && mounted) setState(() => _pane = null);
    });
  }

  @override
  void didUpdateWidget(PaneHost old) {
    super.didUpdateWidget(old);
    if (widget.pane != null) _pane = widget.pane;
    if ((widget.pane == null) == (old.pane == null)) return;

    final isStill = MediaQuery.disableAnimationsOf(context);
    if (widget.pane != null) {
      isStill ? _controller.value = 1 : _controller.forward();
    } else {
      isStill ? _controller.value = 0 : _controller.reverse();
    }
  }

  @override
  void dispose() {
    _opening.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isOpen = widget.pane != null;
    final isDocked = widget.isDocked;
    final padding = MediaQuery.paddingOf(context);
    final startPadding = context.isLtr ? padding.left : padding.right;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = isDocked
            ? PaneHost.dockedWidth + startPadding
            : constraints.maxWidth < PaneHost._minWindowWidth
                ? constraints.maxWidth
                : min(
                    PaneHost._overlayWidth + startPadding,
                    constraints.maxWidth * .8,
                  );

        return AnimatedBuilder(
          animation: _opening,
          builder: (context, _) {
            final opened = _opening.value;
            return Stack(
              children: [
                PositionedDirectional(
                  start: isDocked ? width * opened : 0,
                  end: 0,
                  top: 0,
                  bottom: 0,
                  child: _WithoutSidePadding(
                    start: isDocked && opened > 0,
                    child: widget.body,
                  ),
                ),
                if (!isDocked && opened > 0)
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: isOpen ? widget.onClose : null,
                      child: ColoredBox(
                        color: Colors.black.withValues(alpha: .4 * opened),
                      ),
                    ),
                  ),
                if (_pane case final pane?)
                  PositionedDirectional(
                    start: width * (opened - 1),
                    width: width,
                    top: 0,
                    bottom: 0,
                    child: _WithoutSidePadding(
                      end: true,
                      child: Pane(
                        isDocked: isDocked,
                        close: widget.onClose,
                        child: DecoratedBox(
                          position: DecorationPosition.foreground,
                          decoration: BoxDecoration(
                            border: BorderDirectional(
                              end: BorderSide(color: context.colors.stroke),
                            ),
                          ),
                          child: Material(
                            color: context.colors.surface,
                            child: IgnorePointer(
                              ignoring: !isOpen,
                              child: pane,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

/// The notch of a phone on its side only matters on the side it touches.
class _WithoutSidePadding extends StatelessWidget {
  const _WithoutSidePadding({
    this.start = false,
    this.end = false,
    required this.child,
  });

  final bool start;
  final bool end;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isLtr = context.isLtr;
    return MediaQuery.removePadding(
      context: context,
      removeLeft: isLtr ? start : end,
      removeRight: isLtr ? end : start,
      child: child,
    );
  }
}

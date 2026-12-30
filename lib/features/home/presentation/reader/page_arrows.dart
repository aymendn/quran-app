import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/i18n/strings.g.dart';

/// Arrows to turn the page, on both sides of [child]. They only show under a
/// mouse.
class PageArrows extends StatefulWidget {
  const PageArrows({super.key, required this.onTurn, required this.child});

  final ValueChanged<int> onTurn;
  final Widget child;

  @override
  State<PageArrows> createState() => _PageArrowsState();
}

class _PageArrowsState extends State<PageArrows> {
  static const _zone = 96.0;

  /// -1 on the left, 1 on the right, 0 elsewhere.
  int _side = 0;

  void _onHover(PointerHoverEvent event) {
    if (event.kind != PointerDeviceKind.mouse) return;
    final width = context.size?.width ?? 0;
    final x = event.localPosition.dx;
    _setSide(x < _zone ? -1 : (x > width - _zone ? 1 : 0));
  }

  void _setSide(int side) {
    if (side != _side) setState(() => _side = side);
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: _onHover,
      onExit: (_) => _setSide(0),
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          // The next page is on the left, whatever the language
          for (final (side, icon, label, views) in [
            (-1, Symbols.chevron_left_rounded, context.t.nextPage, 1),
            (1, Symbols.chevron_right_rounded, context.t.previousPage, -1),
          ])
            Align(
              alignment: Alignment(side.toDouble(), 0),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: IgnorePointer(
                  ignoring: _side != side,
                  child: AnimatedOpacity(
                    opacity: _side == side ? 1 : 0,
                    duration: const Duration(milliseconds: 140),
                    child: IconButton.filled(
                      tooltip: label,
                      onPressed: () => widget.onTurn(views),
                      style: IconButton.styleFrom(
                        fixedSize: const Size.square(44),
                        backgroundColor: context.colors.surface,
                        foregroundColor: context.colors.textPrimary,
                        side: BorderSide(color: context.colors.stroke),
                      ),
                      icon: Icon(
                        icon,
                        size: 24,
                        weight: 300,
                        textDirection: TextDirection.ltr,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

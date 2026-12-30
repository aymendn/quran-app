import 'package:flutter/material.dart';
import 'package:quran_app/features/home/presentation/widgets/home_toolbar.dart';

/// Shows only [child] in full screen. The toolbar comes when the mouse reaches
/// the top, and leaves with it.
class FullScreenToolbar extends StatefulWidget {
  const FullScreenToolbar({
    super.key,
    required this.isFullScreen,
    required this.onTurn,
    required this.child,
  });

  /// If not, it does nothing, but [child] keeps its state.
  final bool isFullScreen;
  final ValueChanged<int> onTurn;
  final Widget child;

  @override
  State<FullScreenToolbar> createState() => _FullScreenToolbarState();
}

class _FullScreenToolbarState extends State<FullScreenToolbar> {
  static const _showAbove = 6.0;
  static const _hideBelow = 72.0;

  bool _isShown = false;

  void _onHover(double y) {
    final isShown = y <= _showAbove || _isShown && y < _hideBelow;
    if (isShown != _isShown) setState(() => _isShown = isShown);
  }

  @override
  void didUpdateWidget(FullScreenToolbar old) {
    super.didUpdateWidget(old);
    if (!widget.isFullScreen) _isShown = false;
  }

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);

    return MouseRegion(
      opaque: false,
      onHover: widget.isFullScreen
          ? (event) => _onHover(event.localPosition.dy)
          : null,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (widget.isFullScreen)
            Align(
              alignment: Alignment.topCenter,
              child: IgnorePointer(
                ignoring: !_isShown,
                child: ExcludeFocus(
                  excluding: !_isShown,
                  child: ExcludeSemantics(
                    excluding: !_isShown,
                    child: ClipRect(
                      child: AnimatedSlide(
                        offset: Offset(0, _isShown ? 0 : -1),
                        duration: duration,
                        curve: Curves.easeOutCubic,
                        child: HomeToolbar(onTurn: widget.onTurn),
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

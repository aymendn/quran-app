import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/layout/window_layout.dart';

/// A screen that fills a phone, and is a card in the middle of a larger window.
/// Several can lie on each other, and look like one card then.
class WindowCard extends StatelessWidget {
  const WindowCard({
    super.key,
    required this.animation,
    required this.covering,
    required this.child,
  });

  final Animation<double> animation;

  /// How far another card has come over this one.
  final Animation<double> covering;
  final Widget child;

  static const _size = Size(520, 560);
  static const _margin = 32.0;

  static bool isUsed(BuildContext context) => WindowLayout.of(context).isLarge;

  @override
  Widget build(BuildContext context) {
    final fade = CurvedAnimation(parent: animation, curve: Curves.easeOut);

    return Actions(
      actions: {
        DismissIntent: CallbackAction<DismissIntent>(
          onInvoke: (_) => Navigator.maybePop(context),
        ),
      },
      child: Focus(
        autofocus: true,
        skipTraversal: true,
        child: Stack(
          children: [
            // Only the card on top darkens the window
            Positioned.fill(
              child: FadeTransition(
                opacity: ReverseAnimation(covering),
                child: FadeTransition(
                  opacity: fade,
                  child: GestureDetector(
                    onTap: () => context.go('/home'),
                    child: ColoredBox(
                      color: Colors.black.withValues(alpha: .4),
                    ),
                  ),
                ),
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(_margin),
                child: FadeTransition(
                  opacity: fade,
                  child: ScaleTransition(
                    scale: Tween(begin: .98, end: 1.0).animate(fade),
                    child: ConstrainedBox(
                      constraints: BoxConstraints.loose(_size),
                      child: SizedBox.expand(
                        child: Material(
                          color: context.colors.surface,
                          clipBehavior: Clip.antiAlias,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(color: context.colors.stroke),
                          ),
                          child: MediaQuery.removePadding(
                            context: context,
                            removeTop: true,
                            removeBottom: true,
                            removeLeft: true,
                            removeRight: true,
                            child: child,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

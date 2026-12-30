import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/presentation/bookmark_controller.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/i18n/strings.g.dart';

/// Hangs from the top of the saved page. It goes up while the controls are
/// open, and drops when they close.
class BookmarkRibbon extends ConsumerWidget {
  const BookmarkRibbon({super.key, required this.page});

  final int page;

  static const _size = Size(18, 42);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSaved = ref.watch(
      bookmarkControllerProvider.select((bookmark) => bookmark == page),
    );
    final isMenuOpen =
        ref.watch(homeControllerProvider.select((home) => home.isShowMenu));
    final isShown = isSaved && !isMenuOpen;

    return IgnorePointer(
      child: Semantics(
        label: isSaved ? context.t.savedHere : null,
        child: ClipRect(
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: isShown ? 1 : 0),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : Duration(milliseconds: isShown ? 520 : 160),
            // Waits for the dark edge to go, then falls a little too far
            curve: isShown
                ? const Interval(.25, 1, curve: Curves.easeOutBack)
                : Curves.easeIn,
            builder: (_, shown, _) => CustomPaint(
              size: _size,
              painter: _RibbonPainter(context.colors.quranPageAccent, shown),
            ),
          ),
        ),
      ),
    );
  }
}

class _RibbonPainter extends CustomPainter {
  const _RibbonPainter(this.color, this.shown);

  final Color color;
  final double shown;

  @override
  void paint(Canvas canvas, Size size) {
    if (shown <= 0) return;
    // Room for the fall
    final length = size.height * .88 * shown;
    final notch = size.width * .4;
    canvas.drawPath(
      Path()
        ..lineTo(size.width, 0)
        ..lineTo(size.width, length)
        ..lineTo(size.width / 2, length - notch)
        ..lineTo(0, length)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_RibbonPainter old) =>
      old.color != color || old.shown != shown;
}

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/presentation/reader/mushaf_page.dart';
import 'package:quran_app/features/library/content_item.dart';

/// A phone has no room to lose, but elsewhere the pages should not touch the
/// edges.
Size _withMargin(Size space) => _hasMargin(space)
    ? Size(space.width - _margin * 2, space.height - _margin * 2)
    : space;

bool _hasMargin(Size space) => space.width >= 600;

const _margin = 12.0;

/// One whole page.
class SinglePage extends StatelessWidget {
  const SinglePage({super.key, required this.riwayah, required this.page});

  final ContentItem riwayah;
  final int page;

  static Size sizeIn(Size space) => MushafPage.fit(_withMargin(space));

  /// On a phone the screen is the edge of the paper.
  static bool hasFrameIn(Size space) => _hasMargin(space);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Center(
        child: SizedBox.fromSize(
          size: sizeIn(constraints.biggest),
          child: hasFrameIn(constraints.biggest)
              ? PageFrame(child: MushafPage(riwayah: riwayah, page: page))
              : MushafPage(riwayah: riwayah, page: page),
        ),
      ),
    );
  }
}

/// Two facing pages. The first one is on the right, whatever the language.
class PageSpread extends StatelessWidget {
  const PageSpread({super.key, required this.riwayah, required this.pages});

  final ContentItem riwayah;

  /// One or two. The place of a missing page stays empty.
  final List<int> pages;

  /// The size of one of the pages.
  static Size pageSizeIn(Size space) {
    final inner = _withMargin(space);
    return MushafPage.fit(
      Size(inner.width / 2, inner.height),
      minAspectRatio: .58,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = pageSizeIn(constraints.biggest);
        return Center(
          child: SizedBox(
            width: size.width * 2,
            height: size.height,
            child: Row(
              textDirection: TextDirection.rtl,
              children: [
                for (final page in pages)
                  SizedBox.fromSize(
                    size: size,
                    child: FacingPage(riwayah: riwayah, page: page),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// One side of a [PageSpread], with its part of the shadow where they meet.
class FacingPage extends StatelessWidget {
  const FacingPage({
    super.key,
    required this.riwayah,
    required this.page,
    this.isCurved = false,
  });

  final ContentItem riwayah;
  final int page;

  /// Whether the paper bends towards the spine, like in a real book.
  final bool isCurved;

  static const _spineWidth = 18.0;

  @override
  Widget build(BuildContext context) {
    final isOnRight = page.isOdd;
    return PageFrame(
      spine: isOnRight ? PageSpine.left : PageSpine.right,
      shades: [
        if (isCurved)
          _Shade(
            isSpineOnLeft: isOnRight,
            // Falls into the spine, and a little at the outer edge
            alphas: const [.08, .045, .02, 0, 0, .03],
            stops: const [0, .07, .18, .36, .9, 1],
          ),
        Align(
          alignment: isOnRight ? Alignment.centerLeft : Alignment.centerRight,
          child: SizedBox(
            width: _spineWidth,
            child: _Shade(
              isSpineOnLeft: isOnRight,
              alphas: [isCurved ? .09 : .1, .02, 0],
              stops: const [0, .4, 1],
            ),
          ),
        ),
      ],
      child: MushafPage(
        riwayah: riwayah,
        page: page,
        // On the outer edge
        isRibbonOnRight: isOnRight,
      ),
    );
  }
}

/// A shadow over the paper, from the spine to the outer edge.
class _Shade extends StatelessWidget {
  const _Shade({
    required this.isSpineOnLeft,
    required this.alphas,
    required this.stops,
  });

  final bool isSpineOnLeft;
  final List<double> alphas;
  final List<double> stops;

  @override
  Widget build(BuildContext context) {
    // On dark paper only light can be seen, and less of it is enough
    final isDark = context.colors.invertsQuranPage;
    final color = isDark ? Colors.white : Colors.black;
    return IgnorePointer(
      child: SizedBox.expand(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin:
                  isSpineOnLeft ? Alignment.centerLeft : Alignment.centerRight,
              end:
                  isSpineOnLeft ? Alignment.centerRight : Alignment.centerLeft,
              colors: [
                for (final alpha in alphas)
                  color.withValues(alpha: isDark ? alpha * .8 : alpha),
              ],
              stops: stops,
            ),
          ),
        ),
      ),
    );
  }
}

/// The side where a page is bound to the next one.
enum PageSpine { none, left, right }

/// The edge of the paper: round corners and a thin line, but not at the spine.
class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    this.spine = PageSpine.none,
    this.shades = const [],
    required this.child,
  });

  final PageSpine spine;

  /// Over all of the paper, up to its edge.
  final List<Widget> shades;
  final Widget child;

  static const radius = Radius.circular(4);

  /// A little paper around the print, or the corners would cut it.
  static const _edge = 4.0;

  @override
  Widget build(BuildContext context) {
    final hasLeft = spine != PageSpine.left;
    final hasRight = spine != PageSpine.right;
    final line = BorderSide(color: context.colors.strokeDarker);
    final corners = BorderRadius.horizontal(
      left: hasLeft ? radius : Radius.zero,
      right: hasRight ? radius : Radius.zero,
    );

    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: corners,
        border: Border(
          top: line,
          bottom: line,
          left: hasLeft ? line : BorderSide.none,
          right: hasRight ? line : BorderSide.none,
        ),
      ),
      child: ClipRRect(
        borderRadius: corners,
        child: ColoredBox(
          color: context.colors.quranPageBackground,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Padding(
                padding: EdgeInsets.only(
                  top: _edge,
                  bottom: _edge,
                  left: hasLeft ? _edge : 0,
                  right: hasRight ? _edge : 0,
                ),
                child: child,
              ),
              ...shades,
            ],
          ),
        ),
      ),
    );
  }
}

/// One page over the full width, which scrolls down.
class ScrollPage extends StatelessWidget {
  const ScrollPage({
    super.key,
    required this.riwayah,
    required this.page,
    required this.controller,
  });

  final ContentItem riwayah;
  final int page;
  final ScrollController controller;

  /// Wider, the lines would be too large to read at a glance.
  static const _maxWidth = 860.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = min(constraints.maxWidth, _maxWidth);
        return SingleChildScrollView(
          controller: controller,
          child: Center(
            child: SizedBox(
              width: width,
              height: width / MushafPage.aspectRatio,
              child: width < constraints.maxWidth
                  ? PageFrame(child: MushafPage(riwayah: riwayah, page: page))
                  : MushafPage(riwayah: riwayah, page: page),
            ),
          ),
        );
      },
    );
  }
}

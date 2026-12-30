import 'dart:math';

import 'package:flutter/material.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/presentation/reader/mushaf_page.dart';
import 'package:quran_app/features/library/content_item.dart';

/// A phone has no room to lose, but elsewhere the pages should not touch the
/// edges.
Size _withMargin(Size space) => space.width < 600
    ? space
    : Size(space.width - _margin * 2, space.height - _margin * 2);

const _margin = 12.0;

/// One whole page.
class SinglePage extends StatelessWidget {
  const SinglePage({super.key, required this.riwayah, required this.page});

  final ContentItem riwayah;
  final int page;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Center(
        child: SizedBox.fromSize(
          size: MushafPage.fit(_withMargin(constraints.biggest)),
          child: MushafPage(riwayah: riwayah, page: page),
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

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final space = _withMargin(constraints.biggest);
        final size = MushafPage.fit(
          Size(space.width / 2, space.height),
          minAspectRatio: .58,
        );
        return Center(
          child: SizedBox(
            width: size.width * 2,
            height: size.height,
            child: Stack(
              children: [
                Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    for (final (index, page) in pages.indexed)
                      SizedBox.fromSize(
                        size: size,
                        child: MushafPage(
                          riwayah: riwayah,
                          page: page,
                          // On the outer edge
                          isRibbonOnRight: index == 0,
                        ),
                      ),
                  ],
                ),
                const Positioned.fill(child: IgnorePointer(child: _Spine())),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The soft shadow where facing pages meet.
class _Spine extends StatelessWidget {
  const _Spine();

  static const _width = 36.0;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.invertsQuranPage ? Colors.white : Colors.black;
    return Center(
      child: SizedBox(
        width: _width,
        height: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                for (final alpha in const [.0, .02, .1, .02, .0])
                  color.withValues(alpha: alpha),
              ],
              stops: const [0, .3, .5, .7, 1],
            ),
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
              child: MushafPage(riwayah: riwayah, page: page),
            ),
          ),
        );
      },
    );
  }
}

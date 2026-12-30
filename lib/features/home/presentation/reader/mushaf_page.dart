import 'dart:io';

import 'package:flutter/material.dart';
import 'package:quran_app/common_widgets/page_color_filter.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/presentation/reader/page_menu.dart';
import 'package:quran_app/features/home/presentation/widgets/bookmark_ribbon.dart';
import 'package:quran_app/features/library/content_item.dart';
import 'package:quran_app/features/memorize/presentation/memorize_cover.dart';
import 'package:quran_app/utils/io.dart';

/// One page of the mushaf. It fills the space it gets.
class MushafPage extends StatelessWidget {
  const MushafPage({
    super.key,
    required this.riwayah,
    required this.page,
    this.isRibbonOnRight = false,
  });

  final ContentItem riwayah;
  final int page;
  final bool isRibbonOnRight;

  /// A page may be stretched a little to fill the screen.
  static const _minAspectRatio = .48;
  static const _maxAspectRatio = .66;

  /// Of the page itself.
  static const aspectRatio = .624;

  /// The size of a page in [space]. Facing pages are stretched less than
  /// [minAspectRatio] allows on a phone, as they have room around them.
  static Size fit(Size space, {double minAspectRatio = _minAspectRatio}) {
    final ratio =
        (space.width / space.height).clamp(minAspectRatio, _maxAspectRatio);
    final width = space.width < space.height * ratio
        ? space.width
        : space.height * ratio;
    return Size(width, width / ratio);
  }

  /// Pages are decoded in few sizes, or resizing a window would load them again
  /// all the time.
  static int _decodedWidth(double width) =>
      const [804, 1206].where((size) => size >= width).firstOrNull ?? 1608;

  @override
  Widget build(BuildContext context) {
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);

    return LayoutBuilder(
      builder: (context, constraints) => PageMenu(
        page: page,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: context.colors.quranPageBackground),
            PageColorFilter(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(
                    File(
                      IO.joinPaths(IO.supportFolderPath, riwayah.pagePath(page)),
                    ),
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.medium,
                    gaplessPlayback: true,
                    cacheWidth: _decodedWidth(constraints.maxWidth * pixelRatio),
                  ),
                  MemorizeCover(page: page),
                ],
              ),
            ),
            Positioned(
              top: 0,
              left: isRibbonOnRight ? null : 16,
              right: isRibbonOnRight ? 16 : null,
              child: BookmarkRibbon(page: page),
            ),
          ],
        ),
      ),
    );
  }
}

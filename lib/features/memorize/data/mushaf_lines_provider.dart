import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/features/library/content_item.dart';
import 'package:quran_app/features/library/library_providers.dart';
import 'package:quran_app/features/memorize/domain/page_lines.dart';

typedef _Images = ({String file, double scaleX, double shiftX});

/// The page images whose lines are known. Both sizes of Hafs show the same, but
/// the small Warsh pages have a border on the sides that the large ones don't.
const _known = <String, _Images>{
  'quran.hafs.high': (file: 'hafs', scaleX: 1, shiftX: 0),
  'quran.hafs.low': (file: 'hafs', scaleX: 1, shiftX: 0),
  'quran.warsh.high': (file: 'warsh', scaleX: 1, shiftX: 0),
  'quran.warsh.low': (file: 'warsh', scaleX: .9429, shiftX: .02806),
};

/// A new version may have other images, so its lines must be checked first.
const _lastKnownVersion = 1;

_Images? _imagesOf(ContentItem? riwayah) =>
    riwayah == null || riwayah.version > _lastKnownVersion
        ? null
        : _known[riwayah.id];

/// Whether the lines of the riwayah being read are known.
final hasMushafLinesProvider = Provider<bool>(
  (ref) => _imagesOf(ref.watch(activeRiwayahProvider)) != null,
);

/// The lines of the riwayah being read, or null if they are not known.
final mushafLinesProvider = FutureProvider<MushafLines?>((ref) async {
  final images = _imagesOf(ref.watch(activeRiwayahProvider));
  if (images == null) return null;
  final source = await rootBundle.loadString(
    'assets/quran/${images.file}_lines.txt',
    cache: false,
  );
  return MushafLines.parse(
    source,
    scaleX: images.scaleX,
    shiftX: images.shiftX,
  );
});

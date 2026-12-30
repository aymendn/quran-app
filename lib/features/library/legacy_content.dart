import 'dart:io';

import 'package:quran_app/features/library/content_item.dart';
import 'package:quran_app/utils/io.dart';

/// Recognizes content downloaded by versions of the app without a catalog.
///
/// It is registered as version 0, so downloading it again replaces it.
abstract class LegacyContent {
  static ContentItem? riwayah(String? id) {
    if (id == null) return null;
    for (final (prefix, digits, extension) in [
      ('', 1, 'jpg'),
      ('page', 3, 'png'),
    ]) {
      final isWarsh = id.contains('warsh');
      final item = ContentItem.fromJson({
        'id': id,
        'type': 'riwayah',
        'version': 0,
        'name': {
          'arabic':
              isWarsh ? 'رواية ورش عن نافع من طريق الأزرق' : 'رواية حفص عن عاصم',
          'english': isWarsh
              ? 'Warsh An Nafi from the Path of Al-Azraq'
              : 'Hafs An Asim',
        },
        'numbering': isWarsh ? 'warsh' : 'hafs',
        'quality': id.endsWith('high') ? 'high' : 'low',
        'content': {
          'directory': id,
          'pageCount': 604,
          'pagePrefix': prefix,
          'pageDigits': digits,
          'pageExtension': extension,
        },
      });

      // The last page is there only if unpacking had finished
      final isComplete = [1, 604].every(
        (page) => File(IO.joinPaths(IO.supportFolderPath, item.pagePath(page)))
            .existsSync(),
      );
      if (isComplete) return item;
    }
    return null;
  }

  static ContentItem? tafsir(Map<String, dynamic> json) {
    final id = json['file'];
    if (id is! String) return null;

    final item = ContentItem.fromJson({
      'id': id,
      'type': 'tafsir',
      'version': 0,
      'name': json['name'],
      'description': json['description'],
      'numbering': 'hafs',
      'content': {'file': '$id.db'},
    });
    final file = File(IO.joinPaths(IO.supportFolderPath, item.path));
    return file.existsSync() ? item : null;
  }
}

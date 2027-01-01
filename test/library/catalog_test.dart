import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/features/downloads/download.dart';
import 'package:quran_app/features/library/content_item.dart';
import 'package:quran_app/features/library/library_providers.dart';

void main() {
  Map<String, dynamic> entry(String type, Map<String, dynamic> content) => {
        'id': 'some.id',
        'type': type,
        'version': 2,
        'name': {'arabic': 'اسم', 'english': 'Name'},
        'size': 1500000,
        'sha256': 'abc',
        'content': content,
        'urls': ['https://example.com/some.id.zip'],
      };

  test('finds pages whatever their naming', () {
    final padded = ContentItem.fromJson(entry('riwayah', {
      'directory': 'quran.warsh.high',
      'pagePrefix': 'page',
      'pageDigits': 3,
      'pageExtension': 'png',
    }));
    final plain = ContentItem.fromJson(entry('riwayah', {
      'directory': 'quran.hafs.low',
      'pagePrefix': '',
      'pageDigits': 1,
      'pageExtension': 'jpg',
    }));

    expect(padded.pagePath(7), 'riwayah/quran.warsh.high/page007.png');
    expect(plain.pagePath(604), 'riwayah/quran.hafs.low/604.jpg');
  });

  test('skips types this version does not know', () {
    final items = parseCatalog(jsonEncode({
      'items': [
        entry('hologram', {}),
        entry('tafsir', {'file': 'a.db'}),
      ],
    }));
    expect(items.map((e) => e.path), ['tafsir/a.db']);
  });

  test('reads a tafsir from QuranEnc', () {
    final items = parseCatalog(jsonEncode({
      'items': [
        entry('tafsir.quranenc', {'file': 'a.db'}),
        entry('tafsir.hologram', {'file': 'b.db'}),
      ],
    }));
    final item = items.single;
    final restored = Download.decode(item.toDownload().encode());

    expect(item.type, ContentType.tafsir);
    expect(item.path, 'tafsir/a.db');
    expect(ContentItem.fromJson(restored.data).isFromQuranEnc, isTrue);
  });

  test('a download survives being saved with the task', () {
    final item = ContentItem.fromJson(entry('tafsir', {'file': 'a.db'}));
    final restored = Download.decode(item.toDownload().encode());

    expect(restored.archiveName, 'some.id.v2.zip');
    expect(restored.path, 'tafsir/a.db');
    expect(ContentItem.fromJson(restored.data).name.english, 'Name');
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/features/home/presentation/page_info_provider.dart';
import 'package:quran_app/features/search/domain/quran_index.dart';

void main() {
  QuranIndex load(String name) =>
      QuranIndex.parse(File('assets/quran/$name.txt').readAsStringSync());
  final hafs = load('hafs');
  final warsh = load('warsh');

  test('says what is on a page', () {
    final info = PageInfo.of(hafs, 77)!;
    expect((info.first.surah, info.first.ayah, info.last.ayah), (4, 1, 6));
    expect((info.juz, info.hizb, info.part), (4, 8, 2));
    expect(info.hasManySurahs, isFalse);
  });

  test('follows the numbering of the riwayah', () {
    expect(PageInfo.of(hafs, 42)!.last.ayah, 256);
    expect(PageInfo.of(warsh, 42)!.last.ayah, 255);
  });

  test('covers several surahs', () {
    final info = PageInfo.of(hafs, 604)!;
    expect((info.first.surah, info.last.surah), (112, 114));
    expect((info.juz, info.hizb), (30, 60));
  });

  test('knows every page', () {
    for (final index in [hafs, warsh]) {
      for (var page = 1; page <= 604; page++) {
        expect(PageInfo.of(index, page), isNotNull, reason: 'page $page');
      }
    }
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/features/library/content_item.dart';
import 'package:quran_app/providers/quran_db_provider.dart';
import 'package:quran_app/utils/io.dart';
import 'package:sqflite/sqflite.dart';

typedef TafsirText = ({ContentItem tafsir, String text});

final quranLocalDataSourceProvider = Provider<QuranLocalDataSource>((ref) {
  return const QuranLocalDataSource();
});

class QuranLocalDataSource {
  const QuranLocalDataSource();

  Future<Map<String, dynamic>> getVerse(int chapter, int verse) async {
    final Database quranDB = await QuranDBService.getQuranDB();
    final List<Map<String, dynamic>> results = await quranDB.query(
      'arabic_text',
      where: 'sura = ? AND ayah = ?',
      whereArgs: [chapter, verse],
      limit: 1,
    );

    return results.firstOrNull ?? {};
  }

  Future<List<TafsirText>> getTafir(
    List<ContentItem> tafsirs,
    int chapter,
    int verse,
  ) async {
    final result = <TafsirText>[];

    for (final tafsir in tafsirs) {
      final database = await QuranDBService.getDatabase(
        IO.joinPaths(IO.supportFolderPath, tafsir.path),
      );
      final rows = await database.query(
        'verses',
        where: 'sura = ? AND ayah = ?',
        whereArgs: [chapter, verse],
        limit: 1,
      );
      final text = rows.firstOrNull?['text'] as String? ?? '';
      result.add((tafsir: tafsir, text: text));
    }

    return result;
  }
}

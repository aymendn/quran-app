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
      final text = tafsir.isFromQuranEnc
          ? await _read(database, 'translations', 'translation',
              'sura = ? AND aya = ?', [chapter, verse])
          : await _readVerses(database, chapter, verse);
      result.add((tafsir: tafsir, text: text));
    }

    return result;
  }

  /// When verses are explained together, only one of them has the text. The
  /// others have the number of its row.
  Future<String> _readVerses(Database database, int chapter, int verse) async {
    final text = await _read(database, 'verses', 'text',
        'sura = ? AND ayah = ?', [chapter, verse]);
    final row = int.tryParse(text);
    if (row == null) return text;
    return _read(database, 'verses', 'text', 'rowid = ?', [row]);
  }

  Future<String> _read(
    Database database,
    String table,
    String column,
    String where,
    List<int> whereArgs,
  ) async {
    final rows = await database.query(
      table,
      columns: [column],
      where: where,
      whereArgs: whereArgs,
      limit: 1,
    );
    // Not always a string: some row numbers are stored as integers
    return '${rows.firstOrNull?[column] ?? ''}';
  }
}

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:quran_app/utils/io.dart';
import 'package:sqflite/sqflite.dart';

abstract class QuranDBService {
  static final _databases = <String, Future<Database>>{};
  static Database? _quranDB;

  /// Opens the database at [path], or returns it if it is already open.
  static Future<Database> getDatabase(String path) async {
    final database = _databases[path] ??= openDatabase(path, readOnly: true);
    try {
      return await database;
    } catch (_) {
      _databases.remove(path);
      rethrow;
    }
  }

  /// Must be called before the file at [path] is replaced or deleted.
  static Future<void> close(String path) async {
    final database = _databases.remove(path);
    if (database != null) await (await database).close();
  }

  static final String quranDBAssetPath = join('assets', 'db', 'quran.db');
  static final String quranDBPath = join(IO.supportFolderPath, 'quran.db');

  static Future<Database> getQuranDB() async {
    if (_quranDB != null) {
      return _quranDB!;
    }

    // if file is not in `quranDBPath`, then copy it from `quranDBAssetPath`
    final file = File(quranDBPath);
    if (!file.existsSync()) {
      // Load the DB from assets.
      final data = await rootBundle.load(quranDBAssetPath);
      final bytes =
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);

      // Create the file in the app's support folder.
      await file.writeAsBytes(bytes, flush: true);
    }

    // The bundled db is in WAL mode, which SQLite on macOS/iOS can't open
    // read-only without its -wal/-shm files, so open it normally.
    _quranDB = await openDatabase(quranDBPath);
    return _quranDB!;
  }
}

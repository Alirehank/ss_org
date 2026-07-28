import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/constants/app_constants.dart';
import '../models/screenshot_model.dart';

/// SQLite data-source: CRUD for persisted screenshot records.
class LocalDatabase {
  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, AppConstants.dbName);

    return openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE ${AppConstants.tableName} (
            id         INTEGER PRIMARY KEY AUTOINCREMENT,
            imagePath  TEXT    NOT NULL,
            extractedText TEXT NOT NULL,
            category   TEXT    NOT NULL,
            dateScanned TEXT   NOT NULL,
            assetId    TEXT    NOT NULL UNIQUE
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_category ON ${AppConstants.tableName} (category)',
        );
        await db.execute(
          'CREATE INDEX idx_asset ON ${AppConstants.tableName} (assetId)',
        );
      },
    );
  }

  // ── CRUD ──

  Future<int> insert(ScreenshotModel model) async {
    final db = await database;
    return db.insert(
      AppConstants.tableName,
      model.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<bool> existsByAssetId(String assetId) async {
    final db = await database;
    final rows = await db.query(
      AppConstants.tableName,
      where: 'assetId = ?',
      whereArgs: [assetId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<List<ScreenshotModel>> queryByCategory(String category) async {
    final db = await database;
    final rows = await db.query(
      AppConstants.tableName,
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'dateScanned DESC',
    );
    return rows.map(ScreenshotModel.fromMap).toList();
  }

  Future<Map<String, int>> categoryCounts() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT category, COUNT(*) as cnt '
          'FROM ${AppConstants.tableName} GROUP BY category',
    );
    return {for (final r in rows) r['category'] as String: r['cnt'] as int};
  }

  Future<int> deleteById(int id) async {
    final db = await database;
    return db.delete(
      AppConstants.tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateCategory(int id, String newCategory) async {
    final db = await database;
    return db.update(
      AppConstants.tableName,
      {'category': newCategory},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
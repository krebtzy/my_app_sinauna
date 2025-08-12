import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }
   
  static Future<Database> initDB() async {
    final path = join(await getDatabasesPath(), 'printer_settings.db');
    //  await deleteDatabase(path);
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE settings (
            id INTEGER PRIMARY KEY,
            paperWidth TEXT,
            marginLeft TEXT,
            marginRight TEXT,
            fontSize TEXT,
            isBold INTEGER,
            secondaryfontSize TEXT,
            secondaryisBold INTEGER
          )
        ''');
      },
    );
  }

  static Future<void> saveSettings(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert(
      'settings',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<Map<String, dynamic>?> getSettings() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('settings', limit: 1);
    return maps.isNotEmpty ? maps.first : null;
  }
}

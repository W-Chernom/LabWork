import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._();
  static Database? _database;

  AppDatabase._();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'library_local.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE liked_books (
            book_id INTEGER PRIMARY KEY
          )
        ''');

        await db.execute('''
          CREATE TABLE cached_books (
            id INTEGER PRIMARY KEY,
            title TEXT NOT NULL,
            author_name TEXT NOT NULL,
            genre_name TEXT NOT NULL,
            publication_year INTEGER,
            image_url TEXT NOT NULL,
            description TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE app_settings (
            setting_key TEXT PRIMARY KEY,
            setting_value TEXT NOT NULL
          )
        ''');
      },
    );
  }
}
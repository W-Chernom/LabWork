import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';
import '../models/book.dart';
import 'local_book_repository.dart';

class SqliteBookRepository implements ILocalBookRepository {
  final AppDatabase _appDatabase;

  SqliteBookRepository({AppDatabase? appDatabase})
      : _appDatabase = appDatabase ?? AppDatabase.instance;

  @override
  Future<Set<int>> getLikedBookIds() async {
    final db = await _appDatabase.database;
    final rows = await db.query('liked_books');
    return rows.map((row) => row['book_id'] as int).toSet();
  }

  @override
  Future<void> setBookLiked(int bookId, bool isLiked) async {
    final db = await _appDatabase.database;
    if (isLiked) {
      await db.insert(
        'liked_books',
        {'book_id': bookId},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    } else {
      await db.delete(
        'liked_books',
        where: 'book_id = ?',
        whereArgs: [bookId],
      );
    }
  }

  @override
  Future<void> cacheBooks(List<Book> books) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      for (final book in books) {
        await txn.insert(
          'cached_books',
          {
            'id': book.id,
            'title': book.title,
            'author_name': book.author,
            'genre_name': book.genre,
            'publication_year': book.year,
            'image_url': book.imageUrl,
            'description': book.description,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  @override
  Future<bool> hasCachedBooks() async {
    final db = await _appDatabase.database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM cached_books'),
    );
    return (count ?? 0) > 0;
  }

  @override
  Future<List<Book>> getCachedBooks({String? search}) async {
    final db = await _appDatabase.database;
    final rows = await db.query('cached_books', orderBy: 'id ASC');

    final allBooks = rows.map((row) {
      return Book(
        id: row['id'] as int,
        title: row['title'] as String,
        author: row['author_name'] as String,
        genre: row['genre_name'] as String,
        year: row['publication_year'] as int?,
        imageUrl: row['image_url'] as String,
        description: row['description'] as String,
      );
    }).toList();

    final query = search?.trim().toLowerCase() ?? '';
    if (query.isEmpty) return allBooks;

    return allBooks.where((book) {
      return book.title.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Future<String?> getSavedLocale() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'app_settings',
      where: 'setting_key = ?',
      whereArgs: ['locale'],
    );
    if (rows.isEmpty) return null;
    return rows.first['setting_value'] as String;
  }

  @override
  Future<void> saveLocale(String languageCode) async {
    final db = await _appDatabase.database;
    await db.insert(
      'app_settings',
      {'setting_key': 'locale', 'setting_value': languageCode},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
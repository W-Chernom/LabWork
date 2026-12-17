import '../models/book.dart';

abstract interface class ILocalBookRepository {
  Future<Set<int>> getLikedBookIds();
  Future<void> setBookLiked(int bookId, bool isLiked);
  Future<void> cacheBooks(List<Book> books);
  Future<bool> hasCachedBooks();
  Future<List<Book>> getCachedBooks({String? search});
  Future<String?> getSavedLocale();
  Future<void> saveLocale(String languageCode);
}
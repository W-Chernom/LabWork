import '../models/book.dart';

abstract interface class IBookRepository {
  Future<List<Book>> getBooks({String? search});
}
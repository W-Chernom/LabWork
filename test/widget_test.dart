import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab_app/main.dart';
import 'package:lab_app/models/book.dart';
import 'package:lab_app/repositories/book_repository.dart';
import 'package:lab_app/repositories/local_book_repository.dart';

class FakeBookRepository implements IBookRepository {
  @override
  Future<List<Book>> getBooks({String? search}) async => [];
}

class FakeLocalBookRepository implements ILocalBookRepository {
  final Set<int> _likes = {};
  String? _locale;

  @override
  Future<Set<int>> getLikedBookIds() async => _likes;

  @override
  Future<void> setBookLiked(int bookId, bool isLiked) async {
    if (isLiked) {
      _likes.add(bookId);
    } else {
      _likes.remove(bookId);
    }
  }

  @override
  Future<void> cacheBooks(List<Book> books) async {}

  @override
  Future<bool> hasCachedBooks() async => false;

  @override
  Future<List<Book>> getCachedBooks({String? search}) async => [];

  @override
  Future<String?> getSavedLocale() async => _locale;

  @override
  Future<void> saveLocale(String languageCode) async {
    _locale = languageCode;
  }
}

void main() {
  testWidgets('Отображение интерфейса, локализации и поиска',
          (WidgetTester tester) async {
        await tester.pumpWidget(
          MyApp(
            bookRepository: FakeBookRepository(),
            localRepository: FakeLocalBookRepository(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Давыдов Максим Денисович ПИбд-32'), findsOneWidget);
        expect(find.byType(TextField), findsOneWidget);
        expect(find.byIcon(Icons.refresh), findsOneWidget);
        expect(find.text('RU'), findsOneWidget);
      });
}
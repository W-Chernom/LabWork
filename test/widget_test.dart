import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab_app/main.dart';
import 'package:lab_app/models/book.dart';
import 'package:lab_app/repositories/book_repository.dart';

class FakeBookRepository implements IBookRepository {
  @override
  Future<List<Book>> getBooks({String? search}) async {
    return [];
  }
}

void main() {
  testWidgets('Отображение заголовка, поиска и кнопки обновления',
          (WidgetTester tester) async {
        await tester.pumpWidget(MyApp(bookRepository: FakeBookRepository()));
        await tester.pumpAndSettle();

        expect(find.text('Давыдов Максим Денисович ПИбд-32'), findsOneWidget);
        expect(find.byType(TextField), findsOneWidget);
        expect(find.byIcon(Icons.refresh), findsOneWidget);
      });
}
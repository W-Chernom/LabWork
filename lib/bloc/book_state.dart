import 'package:equatable/equatable.dart';
import '../models/book.dart';

enum BookStatus { initial, loading, success, failure }

class BookState extends Equatable {
  final BookStatus status;
  final List<Book> books;
  final String searchQuery;
  final String? errorMessage;
  final bool isRefreshing;
  final ({int id, String message})? notification;

  const BookState({
    this.status = BookStatus.initial,
    this.books = const [],
    this.searchQuery = '',
    this.errorMessage,
    this.isRefreshing = false,
    this.notification,
  });

  BookState copyWith({
    BookStatus? status,
    List<Book>? books,
    String? searchQuery,
    String? errorMessage,
    bool clearError = false,
    bool? isRefreshing,
    ({int id, String message})? notification,
  }) {
    return BookState(
      status: status ?? this.status,
      books: books ?? this.books,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isRefreshing: isRefreshing ?? this.isRefreshing,
      notification: notification ?? this.notification,
    );
  }

  @override
  List<Object?> get props => [
    status,
    books,
    searchQuery,
    errorMessage,
    isRefreshing,
    notification,
  ];
}
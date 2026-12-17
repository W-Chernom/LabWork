import 'package:equatable/equatable.dart';
import '../models/book.dart';

enum BookStatus { initial, loading, success, failure }

enum BookNotificationType { liked, unliked, offlineCache }

class BookNotification extends Equatable {
  final int id;
  final BookNotificationType type;
  final String? bookTitle;

  const BookNotification({
    required this.id,
    required this.type,
    this.bookTitle,
  });

  @override
  List<Object?> get props => [id, type, bookTitle];
}

class BookState extends Equatable {
  final BookStatus status;
  final List<Book> books;
  final String searchQuery;
  final String? errorMessage;
  final bool isRefreshing;
  final BookNotification? notification;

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
    BookNotification? notification,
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
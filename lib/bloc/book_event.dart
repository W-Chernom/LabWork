import 'dart:async';
import 'package:equatable/equatable.dart';

sealed class BookEvent extends Equatable {
  const BookEvent();

  @override
  List<Object?> get props => [];
}

final class BooksStarted extends BookEvent {
  const BooksStarted();
}

final class BookSearchChanged extends BookEvent {
  final String query;

  const BookSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

final class BooksRefreshed extends BookEvent {
  final Completer<void>? completer;

  const BooksRefreshed([this.completer]);

  @override
  List<Object?> get props => [];
}

final class BookLikeToggled extends BookEvent {
  final int bookId;

  const BookLikeToggled(this.bookId);

  @override
  List<Object?> get props => [bookId];
}
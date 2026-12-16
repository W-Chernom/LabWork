import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';
import '../models/book.dart';
import '../repositories/book_repository.dart';
import 'book_event.dart';
import 'book_state.dart';

EventTransformer<T> _debounce<T>(Duration duration) {
  return (events, mapper) => events.debounceTime(duration).switchMap(mapper);
}

class BookBloc extends Bloc<BookEvent, BookState> {
  final IBookRepository _bookRepository;
  final Set<int> _likedBookIds = {};
  int _notificationId = 0;

  BookBloc({required IBookRepository bookRepository})
      : _bookRepository = bookRepository,
        super(const BookState()) {
    on<BooksStarted>(_onStarted);
    on<BookSearchChanged>(
      _onSearchChanged,
      transformer: _debounce(const Duration(milliseconds: 500)),
    );
    on<BooksRefreshed>(_onRefreshed);
    on<BookLikeToggled>(_onLikeToggled);
  }

  Future<List<Book>> _fetchBooksWithLikes(String query) async {
    final fetched = await _bookRepository.getBooks(search: query);
    return fetched
        .map((book) => book.copyWith(isLiked: _likedBookIds.contains(book.id)))
        .toList();
  }

  Future<void> _onStarted(BooksStarted event, Emitter<BookState> emit) async {
    emit(state.copyWith(
      status: BookStatus.loading,
      searchQuery: '',
      clearError: true,
    ));

    try {
      final books = await _fetchBooksWithLikes('');
      emit(state.copyWith(
        status: BookStatus.success,
        books: books,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: BookStatus.failure,
        errorMessage: 'Не удалось загрузить книги с сервера.\n($e)',
      ));
    }
  }

  Future<void> _onSearchChanged(
      BookSearchChanged event,
      Emitter<BookState> emit,
      ) async {
    final query = event.query.trim();
    if (query == state.searchQuery && state.status == BookStatus.success) {
      return;
    }

    emit(state.copyWith(
      status: BookStatus.loading,
      searchQuery: query,
      clearError: true,
    ));

    try {
      final books = await _fetchBooksWithLikes(query);
      emit(state.copyWith(
        status: BookStatus.success,
        books: books,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: BookStatus.failure,
        errorMessage: 'Не удалось выполнить поиск на сервере.\n($e)',
      ));
    }
  }

  Future<void> _onRefreshed(
      BooksRefreshed event,
      Emitter<BookState> emit,
      ) async {
    if (state.status == BookStatus.success) {
      emit(state.copyWith(isRefreshing: true, clearError: true));
    } else {
      emit(state.copyWith(status: BookStatus.loading, clearError: true));
    }

    try {
      final books = await _fetchBooksWithLikes(state.searchQuery);
      emit(state.copyWith(
        status: BookStatus.success,
        books: books,
        isRefreshing: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: BookStatus.failure,
        errorMessage: 'Не удалось обновить книги с сервера.\n($e)',
        isRefreshing: false,
      ));
    } finally {
      event.completer?.complete();
    }
  }

  void _onLikeToggled(BookLikeToggled event, Emitter<BookState> emit) {
    String? toggledTitle;
    bool nowLiked = false;

    final updatedBooks = state.books.map((book) {
      if (book.id == event.bookId) {
        nowLiked = !book.isLiked;
        toggledTitle = book.title;
        if (nowLiked) {
          _likedBookIds.add(book.id);
        } else {
          _likedBookIds.remove(book.id);
        }
        return book.copyWith(isLiked: nowLiked);
      }
      return book;
    }).toList();

    if (toggledTitle == null) return;

    emit(state.copyWith(
      books: updatedBooks,
      notification: (
      id: ++_notificationId,
      message: nowLiked
          ? 'Книга «$toggledTitle» добавлена в избранное'
          : 'Книга «$toggledTitle» удалена из избранного',
      ),
    ));
  }
}
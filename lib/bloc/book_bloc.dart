import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';
import '../models/book.dart';
import '../repositories/book_repository.dart';
import '../repositories/local_book_repository.dart';
import 'book_event.dart';
import 'book_state.dart';

EventTransformer<T> _debounce<T>(Duration duration) {
  return (events, mapper) => events.debounceTime(duration).switchMap(mapper);
}

class BookBloc extends Bloc<BookEvent, BookState> {
  final IBookRepository _bookRepository;
  final ILocalBookRepository _localRepository;
  Set<int> _likedBookIds = {};
  int _notificationId = 0;

  BookBloc({
    required IBookRepository bookRepository,
    required ILocalBookRepository localRepository,
  })  : _bookRepository = bookRepository,
        _localRepository = localRepository,
        super(const BookState()) {
    on<BooksStarted>(_onStarted);
    on<BookSearchChanged>(
      _onSearchChanged,
      transformer: _debounce(const Duration(milliseconds: 500)),
    );
    on<BooksRefreshed>(_onRefreshed);
    on<BookLikeToggled>(_onLikeToggled);
  }

  List<Book> _applyLikes(List<Book> books) {
    return books
        .map((book) => book.copyWith(isLiked: _likedBookIds.contains(book.id)))
        .toList();
  }

  Future<List<Book>> _fetchFromServerOrCache(String query) async {
    _likedBookIds = await _localRepository.getLikedBookIds();
    final fetched = await _bookRepository.getBooks(search: query);
    await _localRepository.cacheBooks(fetched);
    return _applyLikes(fetched);
  }

  Future<void> _onStarted(BooksStarted event, Emitter<BookState> emit) async {
    emit(state.copyWith(
      status: BookStatus.loading,
      searchQuery: '',
      clearError: true,
    ));

    try {
      final books = await _fetchFromServerOrCache('');
      emit(state.copyWith(status: BookStatus.success, books: books));
    } catch (e) {
      if (await _localRepository.hasCachedBooks()) {
        final cached = await _localRepository.getCachedBooks();
        emit(state.copyWith(
          status: BookStatus.success,
          books: _applyLikes(cached),
          notification: BookNotification(
            id: ++_notificationId,
            type: BookNotificationType.offlineCache,
          ),
        ));
      } else {
        emit(state.copyWith(
          status: BookStatus.failure,
          errorMessage: e.toString(),
        ));
      }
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
      final books = await _fetchFromServerOrCache(query);
      emit(state.copyWith(status: BookStatus.success, books: books));
    } catch (e) {
      if (await _localRepository.hasCachedBooks()) {
        final cached = await _localRepository.getCachedBooks(search: query);
        emit(state.copyWith(
          status: BookStatus.success,
          books: _applyLikes(cached),
          notification: BookNotification(
            id: ++_notificationId,
            type: BookNotificationType.offlineCache,
          ),
        ));
      } else {
        emit(state.copyWith(
          status: BookStatus.failure,
          errorMessage: e.toString(),
        ));
      }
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
      final books = await _fetchFromServerOrCache(state.searchQuery);
      emit(state.copyWith(
        status: BookStatus.success,
        books: books,
        isRefreshing: false,
      ));
    } catch (e) {
      if (await _localRepository.hasCachedBooks()) {
        final cached = await _localRepository.getCachedBooks(
          search: state.searchQuery,
        );
        emit(state.copyWith(
          status: BookStatus.success,
          books: _applyLikes(cached),
          isRefreshing: false,
          notification: BookNotification(
            id: ++_notificationId,
            type: BookNotificationType.offlineCache,
          ),
        ));
      } else {
        emit(state.copyWith(
          status: BookStatus.failure,
          errorMessage: e.toString(),
          isRefreshing: false,
        ));
      }
    } finally {
      event.completer?.complete();
    }
  }

  Future<void> _onLikeToggled(
      BookLikeToggled event,
      Emitter<BookState> emit,
      ) async {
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

    await _localRepository.setBookLiked(event.bookId, nowLiked);

    emit(state.copyWith(
      books: updatedBooks,
      notification: BookNotification(
        id: ++_notificationId,
        type: nowLiked
            ? BookNotificationType.liked
            : BookNotificationType.unliked,
        bookTitle: toggledTitle,
      ),
    ));
  }
}
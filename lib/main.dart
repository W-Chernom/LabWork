import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/book_bloc.dart';
import 'bloc/book_event.dart';
import 'bloc/book_state.dart';
import 'models/book.dart';
import 'repositories/book_repository.dart';
import 'repositories/http_book_repository.dart';
import 'screens/book_detail_screen.dart';

void main() {
  final IBookRepository bookRepository = HttpBookRepository();
  runApp(MyApp(bookRepository: bookRepository));
}

class MyApp extends StatelessWidget {
  final IBookRepository bookRepository;

  const MyApp({super.key, required this.bookRepository});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Онлайн Библиотека',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: BlocProvider(
        create: (_) => BookBloc(bookRepository: bookRepository)
          ..add(const BooksStarted()),
        child: const MyHomePage(
          title: 'Давыдов Максим Денисович ПИбд-32',
        ),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh(BuildContext context) {
    final completer = Completer<void>();
    context.read<BookBloc>().add(BooksRefreshed(completer));
    return completer.future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          IconButton(
            tooltip: 'Обновить страницу',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<BookBloc>().add(const BooksRefreshed());
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchController,
              builder: (context, textValue, _) {
                return TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onChanged: (value) {
                    context.read<BookBloc>().add(BookSearchChanged(value));
                  },
                  decoration: InputDecoration(
                    hintText: 'Поиск по названию или автору...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: textValue.text.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        context
                            .read<BookBloc>()
                            .add(const BookSearchChanged(''));
                      },
                    )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: BlocConsumer<BookBloc, BookState>(
              listenWhen: (previous, current) =>
              current.notification != null &&
                  previous.notification?.id != current.notification?.id,
              listener: (context, state) {
                final notification = state.notification;
                if (notification == null) return;

                ScaffoldMessenger.of(context).clearSnackBars();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(notification.message),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              builder: (context, state) {
                if (state.status == BookStatus.initial ||
                    state.status == BookStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.status == BookStatus.failure) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.cloud_off,
                            size: 64,
                            color: Colors.redAccent,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            state.errorMessage ?? 'Произошла ошибка',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () {
                              context
                                  .read<BookBloc>()
                                  .add(const BooksRefreshed());
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('Повторить'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (state.books.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () => _handleRefresh(context),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 160),
                        Center(
                          child: Text(
                            'Книги по вашему запросу не найдены',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => _handleRefresh(context),
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(8.0),
                    itemCount: state.books.length,
                    itemBuilder: (BuildContext context, int index) {
                      final book = state.books[index];
                      return _BookCard(book: book);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BookCard extends StatelessWidget {
  final Book book;

  const _BookCard({required this.book});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4.0,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BookDetailScreen(book: book),
            ),
          );
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 100,
              height: 150,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.network(
                      book.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[300],
                          child: const Icon(
                            Icons.image_not_supported,
                            color: Colors.grey,
                            size: 40,
                          ),
                        );
                      },
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.amber,
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(12),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(8, 2, 8, 2),
                      child: Text(
                        'Хит 🔥',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              fit: FlexFit.tight,
              child: Padding(
                padding:
                const EdgeInsets.only(left: 16.0, top: 16.0, bottom: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      book.author,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      book.genre,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: IconButton(
                icon: Icon(
                  book.isLiked ? Icons.favorite : Icons.favorite_border,
                  color: book.isLiked ? Colors.red : Colors.grey,
                ),
                onPressed: () {
                  context.read<BookBloc>().add(BookLikeToggled(book.id));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
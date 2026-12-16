import 'package:equatable/equatable.dart';

class Book extends Equatable {
  final int id;
  final String title;
  final String author;
  final String genre;
  final int? year;
  final String imageUrl;
  final String description;
  final bool isLiked;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.genre,
    this.year,
    required this.imageUrl,
    required this.description,
    this.isLiked = false,
  });

  Book copyWith({
    bool? isLiked,
  }) {
    return Book(
      id: id,
      title: title,
      author: author,
      genre: genre,
      year: year,
      imageUrl: imageUrl,
      description: description,
      isLiked: isLiked ?? this.isLiked,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    author,
    genre,
    year,
    imageUrl,
    description,
    isLiked,
  ];
}
import '../models/book.dart';
import 'author_dto.dart';
import 'genre_dto.dart';

class BookDto {
  final int id;
  final String title;
  final AuthorDto author;
  final GenreDto genre;
  final int? year;
  final String? imageUrl;
  final String? description;

  const BookDto({
    required this.id,
    required this.title,
    required this.author,
    required this.genre,
    this.year,
    this.imageUrl,
    this.description,
  });

  factory BookDto.fromJson(Map<String, dynamic> json) {
    return BookDto(
      id: json['id'] as int,
      title: json['title'] as String,
      author: AuthorDto.fromJson(json['author'] as Map<String, dynamic>),
      genre: GenreDto.fromJson(json['genre'] as Map<String, dynamic>),
      year: json['year'] as int?,
      imageUrl: json['imageUrl'] as String?,
      description: json['description'] as String?,
    );
  }

  // Маппинг DTO -> Модель для UI
  Book toDomain({bool isLiked = false}) {
    return Book(
      id: id,
      title: title,
      author: author.name,
      genre: genre.name,
      year: year,
      imageUrl: imageUrl ?? '',
      description: (description != null && description!.isNotEmpty)
          ? description!
          : 'Жанр: ${genre.name}. Год издания: ${year ?? "не указан"}.',
      isLiked: isLiked,
    );
  }
}
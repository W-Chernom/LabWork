class Book {
  final int id;
  final String title;
  final String author;
  final String genre;
  final int? year;
  final String imageUrl;
  final String description;
  bool isLiked;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.genre,
    this.year,
    required this.imageUrl,
    required this.description,
    this.isLiked = false,
  });
}
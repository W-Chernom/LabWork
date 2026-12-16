class GenreDto {
  final int id;
  final String name;

  const GenreDto({
    required this.id,
    required this.name,
  });

  factory GenreDto.fromJson(Map<String, dynamic> json) {
    return GenreDto(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }
}
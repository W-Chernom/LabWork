import 'dart:convert';
import 'package:http/http.dart' as http;
import '../dto/book_dto.dart';
import '../models/book.dart';
import 'book_repository.dart';

class HttpBookRepository implements IBookRepository {
  static const String _baseUrl = 'http://10.0.2.2:8080/api';
  final http.Client _client;

  HttpBookRepository({http.Client? client}) : _client = client ?? http.Client();

  @override
  Future<List<Book>> getBooks({String? search}) async {
    final baseUri = Uri.parse('$_baseUrl/books');
    final uri = (search != null && search.trim().isNotEmpty)
        ? baseUri.replace(queryParameters: {'search': search.trim()})
        : baseUri;

    final response = await _client.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Ошибка сервера: ${response.statusCode}');
    }

    final List<dynamic> jsonList =
    jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;

    return jsonList
        .map((item) => BookDto.fromJson(item as Map<String, dynamic>).toDomain())
        .toList();
  }
}
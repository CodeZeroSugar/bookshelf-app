import 'package:dio/dio.dart';

import '../data/models.dart';
import 'isbn.dart';

/// Contact email sent to Open Library in the User-Agent header (their usage
/// guideline).
const openLibraryContactEmail = 'bookshelftheapp@gmail.com';

typedef IsbnFetcher = Future<Map<String, dynamic>?> Function(String isbn);

/// Unwraps the `/api/books` response envelope `{"ISBN:<isbn>": { ... }}`,
/// returning the book entry map or null when the ISBN has no match.
Map<String, dynamic>? unwrapBooksResponse(dynamic data, String bibkey) {
  if (data is! Map) return null;
  final entry = data[bibkey];
  if (entry is Map) return Map<String, dynamic>.from(entry);
  return null;
}

Future<Map<String, dynamic>?> _dioFetch(String isbn) async {
  final dio = Dio(BaseOptions(
    baseUrl: 'https://openlibrary.org',
    connectTimeout: const Duration(seconds: 8),
    receiveTimeout: const Duration(seconds: 8),
    headers: {'User-Agent': 'Bookshelf/0.1 ($openLibraryContactEmail)'},
  ));
  final resp = await dio.get('/api/books', queryParameters: {
    'bibkeys': 'ISBN:$isbn',
    'format': 'json',
    'jscmd': 'data',
  });
  return unwrapBooksResponse(resp.data, 'ISBN:$isbn');
}

/// Looks up book metadata (title, author) for a scanned ISBN using the free,
/// keyless Open Library API. Results are cached in memory so re-scanning a
/// book does not hit the network again.
class OpenLibraryClient {
  final IsbnFetcher _fetch;
  final Map<String, Book> _cache = {};

  OpenLibraryClient({IsbnFetcher? fetch}) : _fetch = fetch ?? _dioFetch;

  Future<Book?> lookup(String rawIsbn) async {
    final isbn = Isbn.normalize(rawIsbn);
    if (isbn == null) return null;
    final cached = _cache[isbn];
    if (cached != null) return cached;

    try {
      final data = await _fetch(isbn);
      if (data == null) return null;
      final title = data['title'];
      if (title is! String || title.trim().isEmpty) return null;
      final book = Book(title.trim(), _allAuthors(data['authors']));
      _cache[isbn] = book;
      return book;
    } on DioException {
      return null;
    }
  }

  /// Joins every named author: "A and B", or "A, B, and C" for three or more.
  String _allAuthors(dynamic authors) {
    if (authors is! List) return '';
    final names = <String>[];
    for (final a in authors) {
      if (a is Map) {
        final name = a['name'];
        if (name is String && name.trim().isNotEmpty) names.add(name.trim());
      }
    }
    if (names.isEmpty) return '';
    if (names.length == 1) return names.first;
    if (names.length == 2) return '${names[0]} and ${names[1]}';
    return '${names.sublist(0, names.length - 1).join(', ')}, and ${names.last}';
  }
}

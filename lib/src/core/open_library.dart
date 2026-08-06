import 'package:dio/dio.dart';

import '../data/models.dart';
import 'isbn.dart';

/// Contact email sent to Open Library in the User-Agent header (their usage
/// guideline).
const openLibraryContactEmail = 'bookshelftheapp@gmail.com';

typedef IsbnFetcher = Future<Map<String, dynamic>?> Function(String isbn);

Future<Map<String, dynamic>?> _dioFetch(String isbn) async {
  final dio = Dio(BaseOptions(
    baseUrl: 'https://openlibrary.org',
    connectTimeout: const Duration(seconds: 8),
    receiveTimeout: const Duration(seconds: 8),
    headers: {'User-Agent': 'Bookshelf/0.1 ($openLibraryContactEmail)'},
  ));
  final resp = await dio.get('/isbn/$isbn.json');
  final data = resp.data;
  if (data is Map<String, dynamic>) return data;
  if (data is Map) return Map<String, dynamic>.from(data);
  return null;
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
      final book = Book(title.trim(), _firstAuthor(data['authors']));
      _cache[isbn] = book;
      return book;
    } on DioException {
      return null;
    }
  }

  String _firstAuthor(dynamic authors) {
    if (authors is! List) return '';
    for (final a in authors) {
      if (a is Map) {
        final name = a['name'];
        if (name is String && name.trim().isNotEmpty) return name.trim();
      }
    }
    return '';
  }
}

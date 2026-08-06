import 'dart:convert';

import '../data/models.dart';

/// Thrown when imported JSON is not valid Bookshelf book data.
class ImportException implements Exception {
  final String message;
  ImportException(this.message);

  @override
  String toString() => message;
}

/// Strictly parses a book list from JSON, mirroring the desktop tool:
/// a single object or an array of objects with a non-empty string `title`
/// and an optional string `author`. Unknown keys are rejected, and any
/// invalid entry fails the whole import.
List<Book> parseBooksJson(String json) {
  final dynamic decoded;
  try {
    decoded = jsonDecode(json);
  } catch (e) {
    throw ImportException('invalid JSON: $e');
  }

  final List<dynamic> entries;
  if (decoded is List) {
    entries = decoded;
  } else if (decoded is Map<String, dynamic>) {
    entries = [decoded];
  } else {
    throw ImportException(
        'input must be a JSON object or an array of objects');
  }

  final books = <Book>[];
  for (var i = 0; i < entries.length; i++) {
    final e = entries[i];
    if (e is! Map<String, dynamic>) {
      throw ImportException('entry ${i + 1}: must be an object');
    }
    final known = {'title', 'author'};
    final unknown = e.keys.where((k) => !known.contains(k)).toList();
    if (unknown.isNotEmpty) {
      throw ImportException(
          'entry ${i + 1}: unknown field${unknown.length > 1 ? 's' : ''} ${unknown.join(', ')}');
    }
    final title = e['title'];
    final author = e['author'] ?? '';
    if (title is! String || title.trim().isEmpty) {
      throw ImportException('entry ${i + 1}: title is required');
    }
    if (author is! String) {
      throw ImportException('entry ${i + 1}: author must be a string');
    }
    books.add(Book(title, author));
  }
  return books;
}

import 'dart:convert';

import '../data/models.dart';

/// Renders books as the same JSON shape used by the desktop bookshelf-db
/// tool: an array of {"title": ..., "author": ...}.
String encodeJson(List<Book> books) {
  return const JsonEncoder.withIndent('  ').convert([
    for (final b in books) {'title': b.title, 'author': b.author},
  ]);
}

/// Renders books as RFC-4180-ish CSV with a `title,author` header.
String encodeCsv(List<Book> books) {
  final buf = StringBuffer()..write('title,author\n');
  for (final b in books) {
    buf
      ..write(_csv(b.title))
      ..write(',')
      ..write(_csv(b.author))
      ..write('\n');
  }
  return buf.toString();
}

String _csv(String value) {
  if (value.contains(',') || value.contains('"') || value.contains('\n')) {
    return '"${value.replaceAll('"', '""')}"';
  }
  return value;
}

import 'package:bookshelf/src/core/export.dart';
import 'package:bookshelf/src/core/import.dart';
import 'package:bookshelf/src/data/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final books = [
    const Book('Hush!', 'Minfong Ho'),
    const Book('A Tree is Nice', ''),
    const Book('Weird, "Title"', 'Author, "Quoted"'),
  ];

  group('encodeJson', () {
    test('matches the desktop shape', () {
      final s = encodeJson(books);
      expect(s, contains('"title": "Hush!"'));
      expect(s, contains('"author": "Minfong Ho"'));
      expect(s, startsWith('['));
    });
  });

  group('encodeCsv', () {
    test('quotes fields with commas/quotes', () {
      final s = encodeCsv(books);
      expect(s.split('\n').first, 'title,author');
      expect(s, contains('Hush!,Minfong Ho'));
      expect(s, contains('A Tree is Nice,'));
      expect(s, contains('"Weird, ""Title""","Author, ""Quoted"""'));
    });
  });

  group('encodeText', () {
    test('renders title by author per line', () {
      final s = encodeText(books);
      expect(s, 'Hush! by Minfong Ho\n'
          'A Tree is Nice\n'
          'Weird, "Title" by Author, "Quoted"');
    });

    test('omits "by" when there is no author', () {
      expect(encodeText(const [Book('A Tree is Nice', '')]), 'A Tree is Nice');
    });
  });

  group('parseBooksJson', () {
    test('accepts a single object', () {
      final r = parseBooksJson('{"title": "X", "author": "Y"}');
      expect(r.single.title, 'X');
      expect(r.single.author, 'Y');
    });

    test('accepts an array with optional author', () {
      final r = parseBooksJson(
          '[{"title": "X"}, {"title": "Y", "author": "A"}]');
      expect(r.length, 2);
      expect(r.first.author, '');
    });

    test('rejects unknown fields', () {
      expect(() => parseBooksJson('{"title": "X", "year": 2020}'),
          throwsA(isA<ImportException>()));
    });

    test('rejects missing or empty title', () {
      expect(() => parseBooksJson('{"author": "A"}'),
          throwsA(isA<ImportException>()));
      expect(() => parseBooksJson('[{"title": "  "}]'),
          throwsA(isA<ImportException>()));
    });

    test('rejects non-object entries and invalid JSON', () {
      expect(() => parseBooksJson('["nope"]'), throwsA(isA<ImportException>()));
      expect(() => parseBooksJson('not json'), throwsA(isA<ImportException>()));
    });

    test('round-trips json -> parse', () {
      final s = encodeJson(books);
      final parsed = parseBooksJson(s);
      expect(parsed, books);
    });
  });
}

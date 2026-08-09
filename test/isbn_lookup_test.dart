import 'package:bookshelf/src/core/isbn.dart';
import 'package:bookshelf/src/core/open_library.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Isbn', () {
    test('normalizes and validates ISBN-13', () {
      expect(Isbn.normalize('978-0-306-40615-7'), '9780306406157');
      expect(Isbn.normalize('9780306406157'), '9780306406157');
      expect(Isbn.normalize('9780306406158'), isNull); // bad check digit
    });

    test('normalizes and validates ISBN-10', () {
      expect(Isbn.normalize('0-306-40615-2'), '0306406152');
      expect(Isbn.normalize('0306406152'), '0306406152');
      expect(Isbn.normalize('0306406150'), isNull);
    });

    test('rejects garbage', () {
      expect(Isbn.normalize('not-a-barcode'), isNull);
      expect(Isbn.normalize(''), isNull);
    });

    test('converts UPC-A to ISBN-13', () {
      expect(Isbn.normalize('780306406157'), '9780306406157');
      expect(Isbn.upcToIsbn13('780306406157'), '9780306406157');
      expect(Isbn.isValidIsbn13('9780306406157'), isTrue);
    });

    test('converts UPC-A reported as EAN-13 with a leading zero', () {
      expect(Isbn.normalize('0780306406157'), '9780306406157');
    });

    test('rejects UPC-A that does not form a valid ISBN-13', () {
      expect(Isbn.upcToIsbn13('780306406158'), isNull);
      expect(Isbn.normalize('780306406158'), isNull);
    });
  });

  group('unwrapBooksResponse', () {
    test('unwraps the /api/books envelope', () {
      final payload = {
        'ISBN:9780060256654': {
          'title': 'The Giving Tree',
          'authors': [
            {'key': '/authors/OL548174A'},
          ],
        },
      };
      final entry = unwrapBooksResponse(payload, 'ISBN:9780060256654');
      expect(entry, isNotNull);
      expect(entry!['title'], 'The Giving Tree');
      expect(entry['authors'], isA<List>());
    });

    test('returns null when the ISBN is missing from the envelope', () {
      expect(unwrapBooksResponse({}, 'ISBN:9780060256654'), isNull);
      expect(unwrapBooksResponse('not a map', 'ISBN:9780060256654'), isNull);
    });
  });

  group('OpenLibraryClient', () {
    test('joins all authors', () async {
      final client = OpenLibraryClient(
        fetch: (isbn) async => {
          'title': 'Swimmy',
          'authors': [
            {'key': '/authors/OL123A', 'name': 'Leo Lionni'},
            {'name': 'Someone Else'},
          ],
        },
      );
      final book = await client.lookup('9780306406157');
      expect(book, isNotNull);
      expect(book!.title, 'Swimmy');
      expect(book.author, 'Leo Lionni and Someone Else');
    });

    test('joins three authors with Oxford comma and skips empty names', () async {
      final client = OpenLibraryClient(
        fetch: (isbn) async => {
          'title': 'Trio',
          'authors': [
            {'name': 'Leo Lionni'},
            {'key': '/authors/OLX', 'name': ''},
            {'name': 'Maurice Sendak'},
            {'name': 'Mo Willems'},
          ],
        },
      );
      final book = await client.lookup('9780306406157');
      expect(book!.author, 'Leo Lionni, Maurice Sendak, and Mo Willems');
    });

    test('handles missing author', () async {
      final client = OpenLibraryClient(
        fetch: (isbn) async => {'title': 'No Author'},
      );
      final book = await client.lookup('9780306406157');
      expect(book!.author, '');
    });

    test('returns null for invalid isbn or not found', () async {
      final client = OpenLibraryClient(
        fetch: (isbn) async => {'title': 'X'},
      );
      expect(await client.lookup('garbage'), isNull);

      final notFound = OpenLibraryClient(fetch: (isbn) async => null);
      expect(await notFound.lookup('9780306406157'), isNull);
    });

    test('caches lookups', () async {
      var calls = 0;
      final client = OpenLibraryClient(
        fetch: (isbn) async {
          calls++;
          return {'title': 'T$isbn'};
        },
      );
      await client.lookup('9780306406157');
      await client.lookup('9780306406157');
      expect(calls, 1);
    });

    test('tolerates network and unexpected fetch failures', () async {
      final network = OpenLibraryClient(
        fetch: (isbn) async =>
            throw DioException(requestOptions: RequestOptions(path: '')),
      );
      expect(await network.lookup('9780306406157'), isNull);

      final unexpected = OpenLibraryClient(
        fetch: (isbn) async => throw StateError('boom'),
      );
      expect(await unexpected.lookup('9780306406157'), isNull);
    });

    test('returns null for malformed responses', () async {
      final noTitle = OpenLibraryClient(fetch: (isbn) async => {'authors': []});
      expect(await noTitle.lookup('9780306406157'), isNull);

      final blankTitle =
          OpenLibraryClient(fetch: (isbn) async => {'title': '   '});
      expect(await blankTitle.lookup('9780306406157'), isNull);
    });
  });
}

import 'package:bookshelf/src/core/trie.dart';
import 'package:bookshelf/src/data/models.dart';
import 'package:flutter_test/flutter_test.dart';

List<CheckEntry> _entries(List<String> titles) => [
      for (var i = 0; i < titles.length; i++)
        CheckEntry(
          id: i,
          book: Book(titles[i], ''),
          addedAt: DateTime(2026),
        ),
    ];

void main() {
  final entries = _entries([
    'The Old Truck',
    'The Giving Tree',
    'Little Blue Truck',
    'Little Blue Truck a board book',
    'Swimmy',
    'Swirl by Swirl',
  ]);
  final trie = TitleTrie.buildFrom([
    for (final e in entries) (e.id, e.book.title),
  ]);

  group('wishlist search', () {
    test('narrows as letters are typed', () {
      final t = searchWishlistEntries(entries, trie, 't');
      final th = searchWishlistEntries(entries, trie, 'th');
      final the = searchWishlistEntries(entries, trie, 'the');
      expect(t.length, greaterThanOrEqualTo(th.length));
      expect(th.length, greaterThanOrEqualTo(the.length));
      expect(the.map((e) => e.book.title),
          containsAll(['The Old Truck', 'The Giving Tree']));
    });

    test('matches words anywhere in the title', () {
      final hits = searchWishlistEntries(entries, trie, 'truck');
      expect(hits.map((e) => e.book.title),
          containsAll(['Little Blue Truck', 'Little Blue Truck a board book']));
    });

    test('multi-word query intersects', () {
      final hits = searchWishlistEntries(entries, trie, 'little blue');
      expect(hits.length, 2);
    });

    test('merges fuzzy suggestions for typos', () {
      final hits = searchWishlistEntries(entries, trie, 'swimyy');
      expect(hits, isNotEmpty);
      expect(hits.first.book.title, 'Swimmy');
    });

    test('dedupes when trie and fuzzy agree', () {
      final hits = searchWishlistEntries(entries, trie, 'swim');
      expect(hits.map((e) => e.book.title), ['Swimmy']);
    });

    test('empty query returns everything', () {
      expect(searchWishlistEntries(entries, trie, ''), entries);
    });

    test('no match returns empty', () {
      expect(searchWishlistEntries(entries, trie, 'zzzz'), isEmpty);
    });
  });

  group('generic hybrid search', () {
    test('works over any id/title type', () {
      final items = [
        ('The Old Truck', 10),
        ('Little Blue Truck', 11),
        ('Swimmy', 12),
      ];
      final genericTrie = TitleTrie.buildFrom(
          [for (final e in items) (e.$2, e.$1)]);
      final hits = hybridSearch(
        items,
        (e) => e.$1,
        (e) => e.$2,
        genericTrie,
        'truck',
      );
      expect(hits.map((e) => e.$2), [10, 11]);
    });
  });
}

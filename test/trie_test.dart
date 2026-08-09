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

  test('narrows as letters are typed', () {
    final trie = TitleTrie.build(entries);
    final t = searchWishlistEntries(entries, trie, 't');
    final th = searchWishlistEntries(entries, trie, 'th');
    final the = searchWishlistEntries(entries, trie, 'the');
    expect(t.length, greaterThanOrEqualTo(th.length));
    expect(th.length, greaterThanOrEqualTo(the.length));
    expect(the.map((e) => e.book.title),
        containsAll(['The Old Truck', 'The Giving Tree']));
  });

  test('matches words anywhere in the title', () {
    final trie = TitleTrie.build(entries);
    final hits = searchWishlistEntries(entries, trie, 'truck');
    expect(hits.map((e) => e.book.title),
        containsAll(['Little Blue Truck', 'Little Blue Truck a board book']));
  });

  test('multi-word query intersects', () {
    final trie = TitleTrie.build(entries);
    final hits = searchWishlistEntries(entries, trie, 'little blue');
    expect(hits.length, 2);
  });

  test('merges fuzzy suggestions for typos', () {
    final trie = TitleTrie.build(entries);
    final hits = searchWishlistEntries(entries, trie, 'swimyy');
    expect(hits, isNotEmpty);
    expect(hits.first.book.title, 'Swimmy');
  });

  test('dedupes when trie and fuzzy agree', () {
    final trie = TitleTrie.build(entries);
    final hits = searchWishlistEntries(entries, trie, 'swim');
    expect(hits.map((e) => e.book.title), ['Swimmy']);
  });

  test('empty query returns everything', () {
    final trie = TitleTrie.build(entries);
    expect(searchWishlistEntries(entries, trie, ''), entries);
  });

  test('no match returns empty', () {
    final trie = TitleTrie.build(entries);
    expect(searchWishlistEntries(entries, trie, 'zzzz'), isEmpty);
  });
}

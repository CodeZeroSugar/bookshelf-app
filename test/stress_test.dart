import 'dart:io';

import 'package:bookshelf/src/core/export.dart';
import 'package:bookshelf/src/core/import.dart';
import 'package:bookshelf/src/core/trie.dart';
import 'package:bookshelf/src/data/books_repository.dart';
import 'package:bookshelf/src/data/database.dart';
import 'package:bookshelf/src/data/models.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Performance stress benchmarks. Sized via the `STRESS_SIZE` environment
/// variable (e.g. `STRESS_SIZE=10000 flutter test test/stress_test.dart`);
/// defaults to a small size so the normal `flutter test` run stays quick.
/// Timings are printed; assertions are functional (correct counts, no
/// exceptions) rather than timing ceilings.
void main() {
  final n = int.tryParse(Platform.environment['STRESS_SIZE'] ?? '') ?? 100;

  Future<(AppDatabase, BooksRepository)> fresh() async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    return (db, BooksRepository(db));
  }

  String title(int i) => 'Book $i';

  test('batch import: library', () async {
    final (db, repo) = await fresh();
    addTearDown(db.close);
    final books = [for (var i = 0; i < n; i++) Book(title(i), 'Author $i')];
    final sw = Stopwatch()..start();
    final (added, skipped) = await repo.importToLibrary(books);
    sw.stop();
    // ignore: avoid_print
    print('import library batch ($n): ${sw.elapsedMilliseconds} ms');
    expect(added, n);
    expect(skipped, 0);
    expect((await repo.allLibrary()).length, n);
  });

  test('batch import: wishlist', () async {
    final (db, repo) = await fresh();
    addTearDown(db.close);
    final books = [for (var i = 0; i < n; i++) Book(title(i), '')];
    final sw = Stopwatch()..start();
    final (added, skipped) = await repo.importToWishlist(books);
    sw.stop();
    // ignore: avoid_print
    print('import wishlist batch ($n): ${sw.elapsedMilliseconds} ms');
    expect(added, n);
    expect(skipped, 0);
    expect((await repo.allCheckAgainst()).length, n);
  });

  test('single add + sync at scale', () async {
    final (db, repo) = await fresh();
    addTearDown(db.close);
    await repo.importToLibrary([for (var i = 0; i < n; i++) Book(title(i), '')]);
    final sw = Stopwatch()..start();
    await repo.addToLibrary(const Book('One More', ''));
    sw.stop();
    // ignore: avoid_print
    print('single add + sync ($n existing): ${sw.elapsedMilliseconds} ms');
    expect((await repo.allLibrary()).length, n + 1);
  });

  test('trie build and search', () async {
    final (db, repo) = await fresh();
    addTearDown(db.close);
    await repo.importToWishlist([for (var i = 0; i < n; i++) Book(title(i), '')]);
    final entries = await repo.allCheckAgainst();

    final build = Stopwatch()..start();
    final trie = wishlistTrie(entries);
    build.stop();
    // ignore: avoid_print
    print('trie build ($n): ${build.elapsedMilliseconds} ms');

    final hit = Stopwatch()..start();
    final hitResult = searchWishlistEntries(entries, trie, 'book 500');
    hit.stop();
    // ignore: avoid_print
    print('trie search (hit, $n): ${hit.elapsedMilliseconds} ms');
    expect(hitResult, isNotEmpty);

    final typo = Stopwatch()..start();
    final typoResult = searchWishlistEntries(entries, trie, 'book 50o');
    typo.stop();
    // ignore: avoid_print
    print('trie search (typo/fuzzy, $n): ${typo.elapsedMilliseconds} ms');
    expect(typoResult, isNotEmpty);
  });

  test('export encode', () async {
    final books = [for (var i = 0; i < n; i++) Book(title(i), 'Author $i')];
    for (final (name, fn) in [
      ('json', encodeJson),
      ('csv', encodeCsv),
      ('text', encodeText),
    ]) {
      final sw = Stopwatch()..start();
      final out = fn(books);
      sw.stop();
      // ignore: avoid_print
      print('encode $name ($n): ${sw.elapsedMilliseconds} ms, ${out.length} chars');
      expect(out, isNotEmpty);
    }
  });

  test('large JSON parse', () async {
    final books = [for (var i = 0; i < n; i++) Book(title(i), 'Author $i')];
    final json = encodeJson(books);
    final sw = Stopwatch()..start();
    final parsed = parseBooksJson(json);
    sw.stop();
    // ignore: avoid_print
    print('parseBooksJson ($n): ${sw.elapsedMilliseconds} ms');
    expect(parsed.length, n);
  });

  test('compare at scale', () async {
    final (db, repo) = await fresh();
    addTearDown(db.close);
    final books = [for (var i = 0; i < n; i++) Book(title(i), '')];
    final seed = Stopwatch()..start();
    await repo.importToLibrary(books);
    await repo.importToWishlist(books);
    seed.stop();
    // ignore: avoid_print
    print('seed library+wishlist batch ($n each): ${seed.elapsedMilliseconds} ms');

    final sw = Stopwatch()..start();
    final matches = await repo.compare();
    sw.stop();
    // ignore: avoid_print
    print('compare ($n each): ${sw.elapsedMilliseconds} ms, ${matches.length} matches');
    expect(matches.length, n);
  });
}

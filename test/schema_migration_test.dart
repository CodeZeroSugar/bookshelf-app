import 'dart:io';

import 'package:bookshelf/src/data/books_repository.dart';
import 'package:bookshelf/src/data/database.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('v1 to v2 migration preserves data and adds wishlist tables', () async {
    final dir = await Directory.systemTemp.createTemp('bookshelf_mig');
    final file = File(p.join(dir.path, 'migrate.sqlite'));
    addTearDown(() async {
      if (file.existsSync()) await file.delete();
      await dir.delete(recursive: true);
    });

    final raw = sqlite.sqlite3.open(file.path);
    raw.execute('PRAGMA user_version = 1');
    raw.execute(
      'CREATE TABLE check_against ('
      'id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      'title TEXT NOT NULL, '
      'author TEXT NOT NULL DEFAULT \'\', '
      'normalized_title TEXT NOT NULL UNIQUE, '
      'added_at INTEGER NOT NULL DEFAULT (strftime(\'%s\',\'now\')))',
    );
    raw.execute(
      'CREATE TABLE user_library ('
      'id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      'title TEXT NOT NULL, '
      'author TEXT NOT NULL DEFAULT \'\', '
      'normalized_title TEXT NOT NULL UNIQUE, '
      'isbn TEXT, '
      'added_at INTEGER NOT NULL DEFAULT (strftime(\'%s\',\'now\')))',
    );
    raw.execute(
      'CREATE TABLE matches ('
      'id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      'library_book_id INTEGER NOT NULL REFERENCES user_library (id) '
      'ON DELETE CASCADE, '
      'check_book_id INTEGER NOT NULL REFERENCES check_against (id) '
      'ON DELETE CASCADE, '
      'matched_at INTEGER NOT NULL DEFAULT (strftime(\'%s\',\'now\')), '
      'UNIQUE (library_book_id, check_book_id))',
    );
    raw.execute(
      "INSERT INTO check_against (title, author, normalized_title) "
      "VALUES ('Existing', '', 'existing')",
    );
    raw.close();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(db.close);
    final repo = BooksRepository(db);

    final books = await repo.allCheckAgainst();
    expect(books, hasLength(1));
    expect(books.single.book.title, 'Existing');

    final wishlistId = await repo.createWishlist('Migrated List');
    await repo.addBookToWishlist(wishlistId, 'Existing');
    expect(await repo.booksInWishlist(wishlistId), hasLength(1));
    expect((await repo.wishlistCounts()).single.count, 1);
  });
}

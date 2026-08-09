import 'package:drift/drift.dart';

import '../core/matching.dart';
import 'database.dart';
import 'models.dart';

/// Ports the desktop CLI's `store.Store` semantics onto the local drift
/// database: normalized-title matching, duplicate-aware adds with
/// check-against hit reporting, close-match suggestions, compare, and more.
class BooksRepository {
  final AppDatabase db;

  BooksRepository(this.db);

  // --- check-against list ------------------------------------------------

  Future<AddResult> addToCheck(Book book) async {
    final norm = normalize(book.title);
    if (norm.isEmpty) return const AddResult();
    final existing =
        await _getCheckRow(norm);
    if (existing != null) {
      return AddResult(
        skipped: 1,
        existing: ExistingEntry(
          Book(existing.title, existing.author),
          existing.addedAt,
        ),
      );
    }
    await db.into(db.checkAgainst).insert(
          CheckAgainstCompanion.insert(
            title: book.title,
            author: Value(book.author),
            normalizedTitle: norm,
          ),
        );
    await _syncMatches();
    return const AddResult(added: 1);
  }

  Future<AddResult> addToLibrary(Book book, {String? isbn}) async {
    final norm = normalize(book.title);
    if (norm.isEmpty) return const AddResult();
    final existing = await _getLibraryRow(norm);
    if (existing != null) {
      final hit = await _checkHit(norm);
      return AddResult(
        skipped: 1,
        existing: ExistingEntry(
          Book(existing.title, existing.author),
          existing.addedAt,
        ),
        hit: hit,
      );
    }
    await db.into(db.userLibrary).insert(
          UserLibraryCompanion.insert(
            title: book.title,
            author: Value(book.author),
            normalizedTitle: norm,
            isbn: Value(isbn),
          ),
        );
    await _syncMatches();
    return AddResult(added: 1, hit: await _checkHit(norm));
  }

  // --- bulk import --------------------------------------------------------

  /// Bulk-adds books to the library. Returns (added, skipped). Skips exact
  /// normalized-title duplicates (already present or repeated in the batch)
  /// and re-syncs matches once at the end.
  Future<(int, int)> importToLibrary(List<Book> books) =>
      _importTo(books, isLibrary: true);

  /// Bulk-adds books to the wishlist. Returns (added, skipped). Skips exact
  /// normalized-title duplicates (already present or repeated in the batch)
  /// and re-syncs matches once at the end.
  Future<(int, int)> importToWishlist(List<Book> books) =>
      _importTo(books, isLibrary: false);

  Future<(int, int)> _importTo(List<Book> books,
      {required bool isLibrary}) async {
    if (books.isEmpty) return (0, 0);
    final norms = [for (final b in books) normalize(b.title)];

    final seen = isLibrary
        ? <String>{
            for (final r in await (db.select(db.userLibrary)
              ..where((t) => t.normalizedTitle.isIn(norms)))
                .get())
              r.normalizedTitle,
          }
        : <String>{
            for (final r in await (db.select(db.checkAgainst)
              ..where((t) => t.normalizedTitle.isIn(norms)))
                .get())
              r.normalizedTitle,
          };

    var added = 0;
    var skipped = 0;
    await db.transaction(() async {
      for (var i = 0; i < books.length; i++) {
        final norm = norms[i];
        if (norm.isEmpty || !seen.add(norm)) {
          skipped++;
          continue;
        }
        final b = books[i];
        if (isLibrary) {
          await db.into(db.userLibrary).insert(
                UserLibraryCompanion.insert(
                  title: b.title,
                  author: Value(b.author),
                  normalizedTitle: norm,
                ),
              );
        } else {
          await db.into(db.checkAgainst).insert(
                CheckAgainstCompanion.insert(
                  title: b.title,
                  author: Value(b.author),
                  normalizedTitle: norm,
                ),
              );
        }
        added++;
      }
    });

    await _syncMatches();
    return (added, skipped);
  }

  Future<MatchHit?> _checkHit(String norm) async {
    final row = await _getCheckRow(norm);
    if (row == null) return null;
    return MatchHit(
      libraryTitle: row.title,
      checkTitle: row.title,
      checkAuthor: row.author,
    );
  }

  // --- updates / removals -------------------------------------------------

  /// Edits a library book's title and/or author. The title is the uniqueness
  /// key, so an empty or duplicate title is rejected.
  Future<(EditStatus, List<Book>)> updateLibrary(Book current, Book updated) {
    return _update('user_library', current, updated);
  }

  /// Edits a wishlist (check-against) book's title and/or author.
  Future<(EditStatus, List<Book>)> updateCheck(Book current, Book updated) {
    return _update('check_against', current, updated);
  }

  Future<(EditStatus, List<Book>)> _update(
      String table, Book current, Book updated) async {
    final curNorm = normalize(current.title);
    final newNorm = normalize(updated.title);
    if (newNorm.isEmpty) return (EditStatus.emptyTitle, const <Book>[]);

    if (table == 'user_library') {
      final row = await _getLibraryRow(curNorm);
      if (row == null) {
        return (EditStatus.notFound, await _closeMatches('user_library', curNorm));
      }
      if (newNorm != curNorm) {
        final clash = await (db.select(db.userLibrary)
              ..where((t) =>
                  t.normalizedTitle.equals(newNorm) & t.id.isNotValue(row.id)))
            .getSingleOrNull();
        if (clash != null) return (EditStatus.duplicate, const <Book>[]);
      }
      await (db.update(db.userLibrary)
            ..where((t) => t.normalizedTitle.equals(curNorm)))
          .write(UserLibraryCompanion(
            title: Value(updated.title),
            author: Value(updated.author),
            normalizedTitle: Value(newNorm),
          ));
    } else {
      final row = await _getCheckRow(curNorm);
      if (row == null) {
        return (EditStatus.notFound, await _closeMatches('check_against', curNorm));
      }
      if (newNorm != curNorm) {
        final clash = await (db.select(db.checkAgainst)
              ..where((t) =>
                  t.normalizedTitle.equals(newNorm) & t.id.isNotValue(row.id)))
            .getSingleOrNull();
        if (clash != null) return (EditStatus.duplicate, const <Book>[]);
      }
      await (db.update(db.checkAgainst)
            ..where((t) => t.normalizedTitle.equals(curNorm)))
          .write(CheckAgainstCompanion(
            title: Value(updated.title),
            author: Value(updated.author),
            normalizedTitle: Value(newNorm),
          ));
    }

    await _syncMatches();
    return (EditStatus.ok, const <Book>[]);
  }

  Future<(bool, List<Book>)> removeFromLibrary(String title) async {
    final norm = normalize(title);
    final deleted = await (db.delete(db.userLibrary)
          ..where((t) => t.normalizedTitle.equals(norm)))
        .go();
    if (deleted > 0) {
      await _syncMatches();
      return (true, const <Book>[]);
    }
    return (false, await _closeMatches('user_library', norm));
  }

  Future<(bool, List<Book>)> removeFromCheck(String title) async {
    final norm = normalize(title);
    final deleted = await (db.delete(db.checkAgainst)
          ..where((t) => t.normalizedTitle.equals(norm)))
        .go();
    if (deleted > 0) {
      await _syncMatches();
      return (true, const <Book>[]);
    }
    return (false, await _closeMatches('check_against', norm));
  }

  // --- lookups ------------------------------------------------------------

  Future<(Book?, List<Book>)> lookupInLibrary(String title) async {
    final norm = normalize(title);
    final row = await _getLibraryRow(norm);
    if (row != null) {
      return (Book(row.title, row.author), const <Book>[]);
    }
    return (null, await _closeMatches('user_library', norm));
  }

  Future<(Book?, List<Book>)> lookupInCheck(String title) async {
    final norm = normalize(title);
    final row = await _getCheckRow(norm);
    if (row != null) {
      return (Book(row.title, row.author), const <Book>[]);
    }
    return (null, await _closeMatches('check_against', norm));
  }

  // --- add previews -------------------------------------------------------

  /// Close matches for a book about to be added to the library. Empty when
  /// the book already exists exactly.
  Future<List<Book>> closeMatchesInLibrary(Book book) async {
    final norm = normalize(book.title);
    if (norm.isEmpty) return const <Book>[];
    if (await _getLibraryRow(norm) != null) return const <Book>[];
    return _duplicateMatches('user_library', norm);
  }

  /// Close matches for a book about to be added to the wishlist. Empty when
  /// the book already exists exactly.
  Future<List<Book>> closeMatchesInCheck(Book book) async {
    final norm = normalize(book.title);
    if (norm.isEmpty) return const <Book>[];
    if (await _getCheckRow(norm) != null) return const <Book>[];
    return _duplicateMatches('check_against', norm);
  }

  /// Close matches for a book about to be added to a named wishlist, scoped to
  /// the books already in that wishlist. Empty when the book already exists
  /// there exactly.
  Future<List<Book>> closeMatchesInWishlist(int wishlistId, Book book) async {
    final norm = normalize(book.title);
    if (norm.isEmpty) return const <Book>[];
    final rows = (await booksInWishlist(wishlistId)).map((e) => e.book).toList();
    if (rows.any((b) => normalize(b.title) == norm)) return const <Book>[];
    final titles = rows.map((b) => normalize(b.title)).toList();
    final matches = duplicateMatches(norm, titles);
    return [
      for (final t in matches)
        for (final b in rows)
          if (normalize(b.title) == t) b,
    ];
  }

  // --- listings -----------------------------------------------------------

  Future<List<CheckEntry>> allCheckAgainst() async {
    final rows = await (db.select(db.checkAgainst)..orderBy([(t) => OrderingTerm(expression: t.title, mode: OrderingMode.asc)])).get();
    return rows.map((r) => CheckEntry(id: r.id, book: Book(r.title, r.author), addedAt: r.addedAt)).toList();
  }

  Future<List<LibraryEntry>> allLibrary() async {
    final rows = await (db.select(db.userLibrary)..orderBy([(t) => OrderingTerm(expression: t.title, mode: OrderingMode.asc)])).get();
    return rows.map(_toLibraryEntry).toList();
  }

  /// Check-against books the user does not own.
  Future<List<CheckEntry>> missing() async {
    final ownedNorms = db.userLibrary.normalizedTitle;
    final query = db.select(db.checkAgainst).join([
      leftOuterJoin(
        db.userLibrary,
        db.userLibrary.normalizedTitle.equalsExp(db.checkAgainst.normalizedTitle),
      ),
    ])
      ..where(ownedNorms.isNull())
      ..orderBy([OrderingTerm(expression: db.checkAgainst.title, mode: OrderingMode.asc)]);
    final rows = await query.get();
    return rows.map((r) {
      final c = r.readTable(db.checkAgainst);
      return CheckEntry(id: c.id, book: Book(c.title, c.author), addedAt: c.addedAt);
    }).toList();
  }

  // --- compare / matches --------------------------------------------------

  /// Recomputes and stores library/check-against overlaps, then returns them.
  /// Also run internally after every mutation so matches stay in sync.
  Future<List<Match>> compare() async {
    await _syncMatches();
    return matches();
  }

  Future<void> _syncMatches() async {
    final checkRows = await db.select(db.checkAgainst).get();
    final checkByNorm = {for (final c in checkRows) c.normalizedTitle: c};

    final libraryRows = await db.select(db.userLibrary).get();
    for (final l in libraryRows) {
      final c = checkByNorm[l.normalizedTitle];
      if (c != null) {
        await db.into(db.matches).insert(
              MatchesCompanion.insert(
                libraryBookId: l.id,
                checkBookId: c.id,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
    }

    await _pruneStaleMatches();
  }

  Future<List<Match>> matches() async {
    final query = db.select(db.matches).join([
      innerJoin(db.userLibrary, db.userLibrary.id.equalsExp(db.matches.libraryBookId)),
      innerJoin(db.checkAgainst, db.checkAgainst.id.equalsExp(db.matches.checkBookId)),
    ])..orderBy([OrderingTerm(expression: db.userLibrary.title, mode: OrderingMode.asc)]);
    final rows = await query.get();
    return rows.map((r) {
      final l = r.readTable(db.userLibrary);
      final c = r.readTable(db.checkAgainst);
      return Match(
        library: _toLibraryEntry(l),
        check: CheckEntry(id: c.id, book: Book(c.title, c.author), addedAt: c.addedAt),
      );
    }).toList();
  }

  Future<void> _pruneStaleMatches() async {
    // Drop matches whose rows no longer share a normalized title.
    await db.customStatement(
      'DELETE FROM matches WHERE EXISTS ('
      'SELECT 1 FROM user_library l, check_against c '
      'WHERE matches.library_book_id = l.id AND matches.check_book_id = c.id '
      'AND l.normalized_title <> c.normalized_title)',
    );
  }

  // --- named wishlists ----------------------------------------------------

  /// Creates a named wishlist. Throws [ArgumentError] for a blank or
  /// duplicate name.
  Future<int> createWishlist(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError('Wishlist name is required');
    final existing = await db.select(db.wishlists).get();
    for (final w in existing) {
      if (w.name.toLowerCase() == trimmed.toLowerCase()) {
        throw ArgumentError('A wishlist named "$trimmed" already exists');
      }
    }
    return db.into(db.wishlists).insert(WishlistsCompanion.insert(name: trimmed));
  }

  Future<void> deleteWishlist(int wishlistId) async {
    await (db.delete(db.wishlists)..where((w) => w.id.equals(wishlistId))).go();
  }

  /// Named wishlists ordered alphabetically by name.
  Future<List<Wishlist>> allWishlists() async {
    final rows = await (db.select(db.wishlists)
          ..orderBy([(w) => OrderingTerm(expression: w.name, mode: OrderingMode.asc)]))
        .get();
    return rows.map((r) => Wishlist(id: r.id, name: r.name)).toList();
  }

  /// Named wishlists with their book counts, ordered alphabetically.
  Future<List<WishlistCount>> wishlistCounts() async {
    final wishlists = await allWishlists();
    if (wishlists.isEmpty) return const <WishlistCount>[];
    final membership = await db.select(db.wishlistBooks).get();
    final counts = <int, int>{};
    for (final m in membership) {
      counts[m.wishlistId] = (counts[m.wishlistId] ?? 0) + 1;
    }
    return [
      for (final w in wishlists)
        WishlistCount(id: w.id, name: w.name, count: counts[w.id] ?? 0),
    ];
  }

  /// The books in a named wishlist, ordered by title.
  Future<List<CheckEntry>> booksInWishlist(int wishlistId) async {
    final rows = await (db.select(db.checkAgainst).join([
      innerJoin(
        db.wishlistBooks,
        db.wishlistBooks.checkBookId.equalsExp(db.checkAgainst.id),
      ),
    ])
      ..where(db.wishlistBooks.wishlistId.equals(wishlistId))
      ..orderBy([OrderingTerm(expression: db.checkAgainst.title, mode: OrderingMode.asc)]))
      .get();
    return rows.map((r) {
      final c = r.readTable(db.checkAgainst);
      return CheckEntry(id: c.id, book: Book(c.title, c.author), addedAt: c.addedAt);
    }).toList();
  }

  /// Adds a book (by title) to a named wishlist. The book must already be in
  /// the all wishlist list; re-adding is a no-op.
  Future<void> addBookToWishlist(int wishlistId, String title) async {
    final norm = normalize(title);
    if (norm.isEmpty) return;
    final row = await _getCheckRow(norm);
    if (row == null) return;
    await db.into(db.wishlistBooks).insert(
          WishlistBooksCompanion.insert(
            wishlistId: wishlistId,
            checkBookId: row.id,
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  Future<void> removeBooksFromWishlist(
      int wishlistId, List<int> checkBookIds) async {
    if (checkBookIds.isEmpty) return;
    await (db.delete(db.wishlistBooks)
          ..where((wb) =>
              wb.wishlistId.equals(wishlistId) &
              wb.checkBookId.isIn(checkBookIds)))
        .go();
  }

  /// check_against row id -> the ids of the named wishlists it belongs to.
  Future<Map<int, List<int>>> wishlistMemberships() async {
    final rows = await db.select(db.wishlistBooks).get();
    final map = <int, List<int>>{};
    for (final r in rows) {
      map.putIfAbsent(r.checkBookId, () => <int>[]).add(r.wishlistId);
    }
    return map;
  }

  // --- status / clear -----------------------------------------------------

  Future<Counts> counts() async {
    final c = await db.select(db.checkAgainst).get().then((r) => r.length);
    final l = await db.select(db.userLibrary).get().then((r) => r.length);
    final m = await db.select(db.matches).get().then((r) => r.length);
    return Counts(c, l, m);
  }

  Future<int> clear(String scope) async {
    switch (scope) {
      case 'check':
        final deleted = await db.delete(db.checkAgainst).go();
        await _syncMatches();
        return deleted;
      case 'library':
        final deleted = await db.delete(db.userLibrary).go();
        await _syncMatches();
        return deleted;
      case 'all':
        final c = await db.delete(db.checkAgainst).go();
        final l = await db.delete(db.userLibrary).go();
        await _syncMatches();
        return c + l;
      default:
        throw ArgumentError('unknown scope: $scope');
    }
  }

  // --- internals ----------------------------------------------------------

  Future<CheckAgainstData?> _getCheckRow(String norm) =>
      (db.select(db.checkAgainst)..where((t) => t.normalizedTitle.equals(norm)))
          .getSingleOrNull();

  Future<UserLibraryData?> _getLibraryRow(String norm) =>
      (db.select(db.userLibrary)..where((t) => t.normalizedTitle.equals(norm)))
          .getSingleOrNull();

  LibraryEntry _toLibraryEntry(UserLibraryData r) => LibraryEntry(
        id: r.id,
        book: Book(r.title, r.author),
        isbn: r.isbn,
        addedAt: r.addedAt,
      );

  Future<List<Book>> _closeMatches(String table, String norm) async {
    final all = await db.select(db.userLibrary).get();
    if (table == 'check_against') {
      final rows = await db.select(db.checkAgainst).get();
      final titles = rows.map((r) => r.normalizedTitle).toList();
      final matches = closeMatches(norm, titles);
      return [
        for (final t in matches)
          for (final r in rows)
            if (r.normalizedTitle == t) Book(r.title, r.author),
      ];
    }
    final titles = all.map((r) => r.normalizedTitle).toList();
    final matches = closeMatches(norm, titles);
    return [
      for (final t in matches)
        for (final r in all)
          if (r.normalizedTitle == t) Book(r.title, r.author),
    ];
  }

  /// Strict same-book matches used by the add-validation gates, mirroring
  /// [_closeMatches] but filtering with [duplicateMatches].
  Future<List<Book>> _duplicateMatches(String table, String norm) async {
    if (table == 'check_against') {
      final rows = await db.select(db.checkAgainst).get();
      final titles = rows.map((r) => r.normalizedTitle).toList();
      final matches = duplicateMatches(norm, titles);
      return [
        for (final t in matches)
          for (final r in rows)
            if (r.normalizedTitle == t) Book(r.title, r.author),
      ];
    }
    final rows = await db.select(db.userLibrary).get();
    final titles = rows.map((r) => r.normalizedTitle).toList();
    final matches = duplicateMatches(norm, titles);
    return [
      for (final t in matches)
        for (final r in rows)
          if (r.normalizedTitle == t) Book(r.title, r.author),
    ];
  }
}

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
      return const AddResult(skipped: 1);
    }
    await db.into(db.checkAgainst).insert(
          CheckAgainstCompanion.insert(
            title: book.title,
            author: Value(book.author),
            normalizedTitle: norm,
          ),
        );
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
    return AddResult(added: 1, hit: await _checkHit(norm));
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

  /// Returns (displayTitle, found); on a miss returns close matches instead.
  Future<(String?, bool, List<Book>)> updateLibraryAuthor(
    String title,
    String newAuthor,
  ) async {
    final norm = normalize(title);
    final row = await _getLibraryRow(norm);
    if (row == null) {
      return (null, false, await _closeMatches('user_library', norm));
    }
    await (db.update(db.userLibrary)..where((t) => t.normalizedTitle.equals(norm)))
        .write(UserLibraryCompanion(author: Value(newAuthor)));
    return (row.title, true, const <Book>[]);
  }

  Future<(bool, List<Book>)> removeFromLibrary(String title) async {
    final norm = normalize(title);
    final deleted = await (db.delete(db.userLibrary)
          ..where((t) => t.normalizedTitle.equals(norm)))
        .go();
    if (deleted > 0) return (true, const <Book>[]);
    return (false, await _closeMatches('user_library', norm));
  }

  Future<(bool, List<Book>)> removeFromCheck(String title) async {
    final norm = normalize(title);
    final deleted = await (db.delete(db.checkAgainst)
          ..where((t) => t.normalizedTitle.equals(norm)))
        .go();
    if (deleted > 0) return (true, const <Book>[]);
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

  // --- listings -----------------------------------------------------------

  Future<List<CheckEntry>> allCheckAgainst() async {
    final rows = await (db.select(db.checkAgainst)..orderBy([(t) => OrderingTerm(expression: t.title, mode: OrderingMode.asc)])).get();
    return rows.map((r) => CheckEntry(id: r.id, book: Book(r.title, r.author))).toList();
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
      return CheckEntry(id: c.id, book: Book(c.title, c.author));
    }).toList();
  }

  // --- compare / matches --------------------------------------------------

  /// Recomputes and stores library/check-against overlaps, then returns them.
  Future<List<Match>> compare() async {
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
    return matches();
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
        check: CheckEntry(id: c.id, book: Book(c.title, c.author)),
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
        return deleted;
      case 'library':
        final deleted = await db.delete(db.userLibrary).go();
        return deleted;
      case 'all':
        final c = await db.delete(db.checkAgainst).go();
        final l = await db.delete(db.userLibrary).go();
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
}

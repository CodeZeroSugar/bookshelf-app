import 'package:bookshelf/src/data/books_repository.dart';
import 'package:bookshelf/src/data/database.dart';
import 'package:bookshelf/src/data/models.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late BooksRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = BooksRepository(db);
  });

  tearDown(() => db.close());

  test('duplicate library add reports existing and re-reports check hit',
      () async {
    await repo.addToCheck(const Book('Swirl by Swirl', 'Joyce Sidman'));
    final first = await repo.addToLibrary(const Book('Swirl by Swirl', ''));
    expect(first.added, 1);
    expect(first.hit, isNotNull);

    final dup = await repo.addToLibrary(const Book('swirl by swirl!', 'Other'));
    expect(dup.added, 0);
    expect(dup.skipped, 1);
    expect(dup.existing, isNotNull);
    expect(dup.existing!.book.title, 'Swirl by Swirl');
    expect(dup.existing!.book.author, '');
    expect(dup.hit, isNotNull);
    expect(dup.hit!.checkTitle, 'Swirl by Swirl');

    final (book, _) = await repo.lookupInLibrary('swirl by swirl');
    expect(book, isNotNull);
    expect(book!.author, '');
  });

  test('update sets, clears, and retitles a library book', () async {
    await repo.addToLibrary(const Book('The Old Truck', ''));

    var (status, _) = await repo.updateLibrary(
      const Book('The Old Truck', ''),
      const Book('The Old Truck', 'Jerome Pumphrey'),
    );
    expect(status, EditStatus.ok);
    var (book, _) = await repo.lookupInLibrary('The Old Truck');
    expect(book!.author, 'Jerome Pumphrey');

    (status, _) = await repo.updateLibrary(
      const Book('The Old Truck', 'Jerome Pumphrey'),
      const Book('The Old Truck', ''),
    );
    expect(status, EditStatus.ok);
    (book, _) = await repo.lookupInLibrary('The Old Truck');
    expect(book!.author, '');

    (status, _) = await repo.updateLibrary(
      const Book('The Old Truck', ''),
      const Book('The Old Truck II', 'Someone'),
    );
    expect(status, EditStatus.ok);
    (book, _) = await repo.lookupInLibrary('The Old Truck II');
    expect(book, isNotNull);
    expect(book!.author, 'Someone');
    final (old, _) = await repo.lookupInLibrary('The Old Truck');
    expect(old, isNull);
  });

  test('update rejects blank title', () async {
    await repo.addToLibrary(const Book('The Old Truck', ''));
    final (status, _) = await repo.updateLibrary(
      const Book('The Old Truck', ''),
      const Book('   ', 'Jerome Pumphrey'),
    );
    expect(status, EditStatus.emptyTitle);
  });

  test('update rejects a duplicate title', () async {
    await repo.addToLibrary(const Book('The Old Truck', ''));
    await repo.addToLibrary(const Book('Swimmy', 'Leo Lionni'));
    final (status, _) = await repo.updateLibrary(
      const Book('The Old Truck', ''),
      const Book('swimmy!', 'Other'),
    );
    expect(status, EditStatus.duplicate);
  });

  test('update miss returns close matches', () async {
    await repo.addToLibrary(const Book('The Old Truck', ''));
    final (status, close) = await repo.updateLibrary(
      const Book('the old truk', ''),
      const Book('the old truk', 'X'),
    );
    expect(status, EditStatus.notFound);
    expect(close.map((b) => b.title), contains('The Old Truck'));
  });

  test('update wishlist edits title and re-syncs matches', () async {
    await repo.addToCheck(const Book('A', ''));
    await repo.addToLibrary(const Book('A', ''));

    var m = await repo.matches();
    expect(m.length, 1);

    final (status, _) = await repo.updateCheck(
      const Book('A', ''),
      const Book('B', 'Author'),
    );
    expect(status, EditStatus.ok);

    final (book, _) = await repo.lookupInCheck('B');
    expect(book, isNotNull);
    expect(book!.author, 'Author');

    m = await repo.matches();
    expect(m.length, 0);
  });

  test('remove exact and via close-match suggestion', () async {
    await repo.addToLibrary(const Book('Swimmy', 'Leo Lionni'));
    var (removed, _) = await repo.removeFromLibrary('swimmy');
    expect(removed, isTrue);

    await repo.addToLibrary(const Book('Swimmy', 'Leo Lionni'));
    (removed, _) = await repo.removeFromLibrary('swimm');
    expect(removed, isFalse);
    final (_, close) = await repo.lookupInLibrary('swimm');
    expect(close.length, greaterThan(0));
  });

  test('compare stores overlaps and missing is the inverse', () async {
    await repo.addToCheck(const Book('A', ''));
    await repo.addToCheck(const Book('B', ''));
    await repo.addToLibrary(const Book('A', ''));

    final m = await repo.compare();
    expect(m.length, 1);
    expect(m.single.check.book.title, 'A');

    final missing = await repo.missing();
    expect(missing.length, 1);
    expect(missing.single.book.title, 'B');

    final c = await repo.counts();
    expect(c.check, 2);
    expect(c.library, 1);
    expect(c.matches, 1);
  });

  test('clearing library cascades matches', () async {
    await repo.addToCheck(const Book('A', ''));
    await repo.addToLibrary(const Book('A', ''));
    await repo.compare();
    await repo.clear('library');
    final c = await repo.counts();
    expect(c.library, 0);
    expect(c.matches, 0);
  });

  test('closeMatchesInLibrary finds no, exact, and subtitle variants', () async {
    await repo.addToLibrary(const Book('Little Blue Truck', ''));

    var close = await repo.closeMatchesInLibrary(const Book('Swimmy', ''));
    expect(close, isEmpty);

    close = await repo.closeMatchesInLibrary(const Book('little blue truck!', ''));
    expect(close, isEmpty);

    close = await repo.closeMatchesInLibrary(
        const Book('Little Blue Truck a board book', ''));
    expect(close.map((b) => b.title), contains('Little Blue Truck'));
  });

  test('closeMatchesInCheck finds no, exact, and subtitle variants', () async {
    await repo.addToCheck(const Book('Little Blue Truck', ''));

    var close = await repo.closeMatchesInCheck(const Book('Swimmy', ''));
    expect(close, isEmpty);

    close = await repo.closeMatchesInCheck(const Book('Little Blue Truck', ''));
    expect(close, isEmpty);

    close = await repo.closeMatchesInCheck(
        const Book('Little Blue Truck a board book', ''));
    expect(close.map((b) => b.title), contains('Little Blue Truck'));
  });

  test('duplicate wishlist add reports the existing entry', () async {
    await repo.addToCheck(const Book('Swirl by Swirl', 'Joyce Sidman'));
    final dup = await repo.addToCheck(const Book('swirl by swirl!', ''));
    expect(dup.added, 0);
    expect(dup.skipped, 1);
    expect(dup.existing, isNotNull);
    expect(dup.existing!.book.title, 'Swirl by Swirl');
  });
}

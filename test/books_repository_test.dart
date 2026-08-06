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

  test('update author sets, fixes, and clears', () async {
    await repo.addToLibrary(const Book('The Old Truck', ''));

    final (t, found, _) =
        await repo.updateLibraryAuthor('the old truck', 'Jerome Pumphrey');
    expect(found, isTrue);
    expect(t, 'The Old Truck');

    var (book, _) = await repo.lookupInLibrary('The Old Truck');
    expect(book!.author, 'Jerome Pumphrey');

    await repo.updateLibraryAuthor('The Old Truck', 'Correct Author');
    (book, _) = await repo.lookupInLibrary('the old truck');
    expect(book!.author, 'Correct Author');

    await repo.updateLibraryAuthor('the old truck', '');
    (book, _) = await repo.lookupInLibrary('the old truck');
    expect(book!.author, '');
  });

  test('update miss returns close matches', () async {
    await repo.addToLibrary(const Book('The Old Truck', ''));
    final (_, found, close) =
        await repo.updateLibraryAuthor('the old truk', 'X');
    expect(found, isFalse);
    expect(close.map((b) => b.title), contains('The Old Truck'));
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
}

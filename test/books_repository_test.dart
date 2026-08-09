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

  test('closeMatchesInLibrary ignores distinct rhyming titles', () async {
    await repo.addToLibrary(const Book('Raccoon on the Moon', ''));
    await repo.addToLibrary(const Book('Crow in the Snow', ''));
    await repo.addToLibrary(const Book('Who is on the Farm?', ''));

    final close = await repo.closeMatchesInLibrary(
        const Book('Room on the Broom', ''));
    expect(close, isEmpty);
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

  test('wishlist create, list, and counts', () async {
    await repo.addToCheck(const Book('Alpha', ''));
    await repo.addToCheck(const Book('Beta', ''));

    final zulu = await repo.createWishlist('Zulu');
    final alpha = await repo.createWishlist('Alpha List');

    await repo.addBookToWishlist(zulu, 'Alpha');
    await repo.addBookToWishlist(zulu, 'Beta');
    await repo.addBookToWishlist(alpha, 'Alpha');

    final lists = await repo.allWishlists();
    expect(lists.map((w) => w.name), ['Alpha List', 'Zulu']);

    final counts = await repo.wishlistCounts();
    expect(counts, hasLength(2));
    expect(counts.first.name, 'Alpha List');
    expect(counts.first.count, 1);
    expect(counts.last.name, 'Zulu');
    expect(counts.last.count, 2);

    final zuluBooks = await repo.booksInWishlist(zulu);
    expect(zuluBooks.map((e) => e.book.title), containsAll(['Alpha', 'Beta']));
  });

  test('wishlist rejects blank and duplicate names', () async {
    await expectLater(repo.createWishlist('   '), throwsArgumentError);
    await repo.createWishlist('Favorites');
    await expectLater(repo.createWishlist('favorites'), throwsArgumentError);
  });

  test('adding to a wishlist is idempotent and only for existing books', () async {
    final id = await repo.createWishlist('Read Soon');
    await repo.addBookToWishlist(id, 'Missing Book');
    expect(await repo.booksInWishlist(id), isEmpty);

    await repo.addToCheck(const Book('A', ''));
    await repo.addBookToWishlist(id, 'A');
    await repo.addBookToWishlist(id, 'a!');
    expect((await repo.booksInWishlist(id)).length, 1);
  });

  test('wishlist memberships and removal', () async {
    await repo.addToCheck(const Book('A', ''));
    await repo.addToCheck(const Book('B', ''));
    final one = await repo.createWishlist('One');
    final two = await repo.createWishlist('Two');

    await repo.addBookToWishlist(one, 'A');
    await repo.addBookToWishlist(two, 'A');
    await repo.addBookToWishlist(two, 'B');

    final memberships = await repo.wishlistMemberships();
    final aRow = (await repo.allCheckAgainst()).firstWhere((e) => e.book.title == 'A');
    final bRow = (await repo.allCheckAgainst()).firstWhere((e) => e.book.title == 'B');
    expect(memberships[aRow.id], unorderedEquals([one, two]));
    expect(memberships[bRow.id], unorderedEquals([two]));

    await repo.removeBooksFromWishlist(two, [aRow.id]);
    expect((await repo.wishlistMemberships())[aRow.id], [one]);
  });

  test('deleting a wishlist keeps the books and their membership in others', () async {
    await repo.addToCheck(const Book('A', ''));
    final keep = await repo.createWishlist('Keep');
    final drop = await repo.createWishlist('Drop');
    await repo.addBookToWishlist(keep, 'A');
    await repo.addBookToWishlist(drop, 'A');

    await repo.deleteWishlist(drop);

    expect(await repo.allWishlists(), hasLength(1));
    expect((await repo.booksInWishlist(keep)).length, 1);
    expect((await repo.allCheckAgainst()).length, 1);
  });

  test('removing a wishlist book cascades it out of named lists', () async {
    await repo.addToCheck(const Book('A', ''));
    final list = await repo.createWishlist('List');
    await repo.addBookToWishlist(list, 'A');

    await repo.removeFromCheck('A');

    expect(await repo.allCheckAgainst(), isEmpty);
    expect(await repo.booksInWishlist(list), isEmpty);
    expect(await repo.wishlistMemberships(), isEmpty);
  });

  test('closeMatchesInWishlist finds no, exact, and subtitle variants', () async {
    await repo.addToCheck(const Book('Little Blue Truck', ''));
    await repo.addToCheck(const Book('Swimmy', 'Leo Lionni'));
    final list = await repo.createWishlist('Kids');
    await repo.addBookToWishlist(list, 'Little Blue Truck');

    var close = await repo.closeMatchesInWishlist(
        list, const Book('Swimmy', ''));
    expect(close, isEmpty);

    close = await repo.closeMatchesInWishlist(
        list, const Book('little blue truck!', ''));
    expect(close, isEmpty);

    close = await repo.closeMatchesInWishlist(
        list, const Book('Little Blue Truck a board book', ''));
    expect(close.map((b) => b.title), contains('Little Blue Truck'));
  });

  test('closeMatchesInWishlist ignores books only in the all list', () async {
    await repo.addToCheck(const Book('Little Blue Truck', ''));
    await repo.addToCheck(const Book('Swimmy', 'Leo Lionni'));
    final list = await repo.createWishlist('Kids');
    await repo.addBookToWishlist(list, 'Swimmy');

    // Little Blue Truck is in the all list but not this wishlist; even though
    // the query is a close match to it, it must not surface.
    final close = await repo.closeMatchesInWishlist(
        list, const Book('Little Blue Truck a board book', ''));
    expect(close, isEmpty);
  });

  test('importToLibrary adds all new books', () async {
    final books = [
      const Book('Alpha', ''),
      const Book('Beta', 'Author'),
      const Book('Gamma', ''),
    ];
    final (added, skipped) = await repo.importToLibrary(books);
    expect(added, 3);
    expect(skipped, 0);
    expect((await repo.allLibrary()).length, 3);
  });

  test('importToLibrary skips existing and in-batch duplicates', () async {
    await repo.addToLibrary(const Book('Alpha', ''));
    final (added, skipped) = await repo.importToLibrary(const [
      Book('alpha!', ''),
      Book('Beta', ''),
      Book('BETA', ''),
    ]);
    expect(added, 1);
    expect(skipped, 2);
    expect((await repo.allLibrary()).length, 2);
  });

  test('importToLibrary re-syncs matches once', () async {
    await repo.addToCheck(const Book('Alpha', ''));
    await repo.addToCheck(const Book('Beta', ''));
    final (added, skipped) = await repo.importToLibrary(const [
      Book('Alpha', ''),
      Book('Beta', ''),
      Book('Gamma', ''),
    ]);
    expect(added, 3);
    expect(skipped, 0);
    final m = await repo.matches();
    expect(m.length, 2);
  });

  test('importToWishlist adds and skips duplicates', () async {
    await repo.addToCheck(const Book('Alpha', ''));
    final (added, skipped) = await repo.importToWishlist(const [
      Book('alpha!', ''),
      Book('Beta', ''),
    ]);
    expect(added, 1);
    expect(skipped, 1);
    expect((await repo.allCheckAgainst()).length, 2);
  });

  test('imports handle an empty list', () async {
    final (a, s) = await repo.importToLibrary(const []);
    expect(a, 0);
    expect(s, 0);
  });
}

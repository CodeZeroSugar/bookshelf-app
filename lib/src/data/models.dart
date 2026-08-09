/// Plain data models used across the app. Deliberately free of drift imports
/// so UI and logic layers stay simple.
class Book {
  final String title;
  final String author;

  const Book(this.title, this.author);

  String get display => author.isEmpty ? title : '$title by $author';

  @override
  bool operator ==(Object other) =>
      other is Book && other.title == title && other.author == author;

  @override
  int get hashCode => Object.hash(title, author);

  @override
  String toString() => display;
}

/// A library row, including the date it was added and its ISBN if known.
class LibraryEntry {
  final int id;
  final Book book;
  final String? isbn;
  final DateTime addedAt;

  const LibraryEntry({
    required this.id,
    required this.book,
    this.isbn,
    required this.addedAt,
  });
}

/// A check-against row.
class CheckEntry {
  final int id;
  final Book book;
  final DateTime addedAt;

  const CheckEntry({
    required this.id,
    required this.book,
    required this.addedAt,
  });
}

/// A record of a book the user owns that is also on the check-against list.
class Match {
  final LibraryEntry library;
  final CheckEntry check;

  const Match({required this.library, required this.check});
}

class AddResult {
  final int added;
  final int skipped;
  final ExistingEntry? existing;
  final MatchHit? hit;

  const AddResult({
    this.added = 0,
    this.skipped = 0,
    this.existing,
    this.hit,
  });
}

class ExistingEntry {
  final Book book;
  final DateTime addedAt;

  const ExistingEntry(this.book, this.addedAt);
}

/// A check-against match found while adding to the library.
class MatchHit {
  final String libraryTitle;
  final String checkTitle;
  final String checkAuthor;

  const MatchHit({
    required this.libraryTitle,
    required this.checkTitle,
    required this.checkAuthor,
  });
}

class Counts {
  final int check;
  final int library;
  final int matches;

  const Counts(this.check, this.library, this.matches);
}

/// Result of editing a book's title/author.
enum EditStatus { ok, notFound, duplicate, emptyTitle }

/// A named wishlist: a grouping over the "all wishlist books" list.
class Wishlist {
  final int id;
  final String name;

  const Wishlist({required this.id, required this.name});
}

/// A named wishlist with its current book count.
class WishlistCount {
  final int id;
  final String name;
  final int count;

  const WishlistCount({required this.id, required this.name, required this.count});
}

/// Result of a successful barcode scan + Open Library lookup.
class ScannedBook {
  final String title;
  final String author;
  final String isbn;

  const ScannedBook({
    required this.title,
    required this.author,
    required this.isbn,
  });
}

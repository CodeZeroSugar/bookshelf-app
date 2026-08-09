# Bookshelf

Check what books you already own against a wishlist so you don't buy the same
book twice. **Local-first Android app**: all data lives on-device in SQLite, so
there's no server, account, or network needed for day-to-day use.

Mobile sibling of [bookshelf-db](https://github.com/CodeZeroSugar/bookshelf-db)
(a Go CLI + Postgres tool for desktop bulk ingestion; the app's "wishlist" is
its "check-against" list). The two interoperate through a shared JSON shape,
and the matching semantics are identical.

## Features

- **Dashboard** — live counts of your library, wishlist, and overlaps; tap a
  card to jump to that section. Search, Compare, and Settings live here.
- **Library** and **Wishlist** — add, edit, and remove books; adding a
  duplicate reports the existing entry and re-alerts any wishlist hit.
  Long-press for multi-select delete.
- **Named wishlists** — organize wishlist books into custom lists (a book can
  live in several); long-press multi-select to add to or remove from a list
- **Close-match detection** — adding a near-duplicate (e.g. a scan that returns
  "Little Blue Truck a board book" when you own "Little Blue Truck") prompts
  "Add anyway / Cancel" before it slips in
- **Barcode scanning** — scan EAN-13/ISBN-13 or UPC-A barcodes, look up
  title/authors via the free keyless Open Library API, and auto-fill the add
  form (ISBN is cached per book, so re-scans skip the network)
- **Autocomplete search** — trie-based search that narrows as you type:
  Library and Wishlist filter in place from their own app bars, while the
  dashboard search covers both lists at once. Fuzzy suggestions catch typos.
- **Compare** — records library/wishlist overlaps (updates automatically);
  matches and missing are grouped into expandable per-wishlist sections
- **Amazon price search** — from any book, jump to its Amazon results in the
  Amazon app (browser fallback) to check pricing
- **Export / Import** — JSON, CSV, and Text export (including individual named
  wishlists) and strict JSON import, shareable between devices and with the
  desktop tool
- **About & Help** — installed version, changelog, and an open-source
  libraries page with licenses
- **Theme** — System / Light / Dark choice in Settings

## Getting started

```sh
flutter pub get
flutter analyze          # must be clean
flutter test             # unit + widget tests
flutter build apk --debug   # validate the Android build
```

Android builds need a JDK ≤17 (AGP 9 / Gradle 9.1):

```sh
flutter config --jdk-dir /usr/lib/jvm/java-17-openjdk
```

The app starts with an empty database; add books by hand, scan barcodes, or
import a JSON file from Settings.

## Data & matching

Uniqueness is by **normalized title**: lowercased, punctuation stripped,
whitespace collapsed. Adding a book that's already present reports the
existing entry (and any wishlist hit); a title that doesn't match exactly
offers close matches by edit-distance similarity — both on add and inside
named wishlists. This mirrors the desktop tool's matching exactly, so the two
stay consistent.

Rows store `title`, `author` (optional), and — for library books — a nullable
`isbn` captured from barcode scans. Named wishlists are groupings over the
single "All Wishlist Books" list: adding to a named list also adds to the all
list, and deleting a book from the all list removes it everywhere.

## Privacy & network

Bookshelf is offline-first: your data never leaves the device except when you
choose to share an export. The only network calls are opt-in lookups —
barcode scans send an ISBN to Open Library to fetch title/authors, and
"Search on Amazon" opens Amazon in your browser or the Amazon app.

## JSON format

Export produces, and import expects, the same shape as `bookshelf-db`:

```json
[
  { "title": "The Old Truck", "author": "Jerome and Jarrett Pumphrey" },
  { "title": "Swirl by Swirl", "author": "Joyce Sidman" },
  { "title": "No Author Listed" }
]
```

Import is strict: `title` is required and non-empty, `author` is optional,
and unknown keys reject the whole file.

## Project layout

```
lib/
  main.dart                        entry point
  src/
    app.dart                       MaterialApp.router + GoRouter routes
    core/
      matching.dart                normalize(), levenshtein, similarity, closeMatches
      trie.dart                    TitleTrie + hybridSearch (autocomplete search)
      amazon.dart                  Amazon search deep link (url_launcher)
      export.dart / import.dart    JSON/CSV/Text write + strict JSON parse
      isbn.dart                    ISBN-13/EAN-13 + ISBN-10 + UPC-A conversion
      open_library.dart            Open Library client (dio, in-memory cache)
      providers.dart               Riverpod providers
    data/
      database.dart                drift schema (CheckAgainst, UserLibrary,
                                   Matches, Wishlists, WishlistBooks)
      database.g.dart              GENERATED — do not edit by hand
      books_repository.dart        repository ported from bookshelf-db store.Store
      models.dart                  plain Dart models
    features/
      home_shell.dart              bottom nav + Home app bar (search/compare/settings)
      dashboard/ library/ search/ compare/ settings/ scan/
      library/                     book_actions (shared book sheet), wishlist
                                   overview + book lists, multi-select, in-place
                                   search; Library and Wishlist have their own
                                   app bars (back-to-home + search)
      settings/                    settings (theme choice, exports, about) +
                                   help and changelog screens
    widgets/                       shared UI: add sheet, result dialog, close
                                   match dialogs, book tile, wishlist dialogs
test/                              matching, trie, repository, export/import,
                                   isbn lookup, schema migration, widget tests
```

## License

[MIT](LICENSE)

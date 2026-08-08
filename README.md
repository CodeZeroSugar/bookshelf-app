# Bookshelf

Check what books you already own against a wishlist so you don't buy the same
book twice. Local-first Android app: all data lives on-device in SQLite, so
there's no server, account, or network needed for day-to-day use.

Mobile sibling of [bookshelf-db](https://github.com/CodeZeroSugar/bookshelf-db)
(a Go CLI + Postgres tool for desktop bulk ingestion; the app's "wishlist" is
its "check-against" list). The two interoperate through a shared JSON shape,
and the matching semantics are identical.

## Features

- **Dashboard** — live counts of your library, wishlist, and overlaps; tap a
  card to jump to that section
- **Library** and **Wishlist** — add, edit, and remove books; adding a
  duplicate reports the existing entry and re-alerts any wishlist hit
- **Search** — fuzzy title search with close-match suggestions for typos
- **Compare** — records library/wishlist overlaps and lists them (updates
  automatically)
- **Missing** — wishlist books you don't own yet
- **Barcode scanning** — scan an EAN-13/ISBN-13 barcode, look up title/author
  via the free keyless Open Library API, and auto-fill the add form
  (ISBN is cached per book, so re-scans skip the network)
- **Export / Import** — JSON/CSV export and strict JSON import, shareable
  between devices and with the desktop tool
- Light and dark Material 3 themes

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

The app starts with an empty database; add books by hand or import a JSON file
from Settings.

## Data & matching

Uniqueness is by **normalized title**: lowercased, punctuation stripped,
whitespace collapsed. Adding a book that's already present reports the
existing entry (and any wishlist hit); a title that doesn't match
exactly offers close matches by edit-distance similarity. This mirrors the
desktop tool's matching exactly, so the two stay consistent.

Rows store `title`, `author` (optional), and — for library books — a nullable
`isbn` captured from barcode scans.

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
      export.dart / import.dart    JSON/CSV write + strict JSON parse
      isbn.dart                    ISBN-13/EAN-13 + ISBN-10 validation/normalization
      open_library.dart            Open Library client (dio, in-memory cache)
      providers.dart               Riverpod providers
    data/
      database.dart                drift schema (CheckAgainst, UserLibrary, Matches)
      database.g.dart              GENERATED — do not edit by hand
      books_repository.dart        repository ported from bookshelf-db store.Store
      models.dart                  plain Dart models
    features/                      home shell + dashboard/library/search/compare/settings/scan
    widgets/                       shared UI: add sheet, result dialog, match picker, tiles
test/                              matching, repository, export/import, isbn lookup, widgets
```

## License

[MIT](LICENSE)

# AGENTS.md

## Overview

Bookshelf is a **local-first, offline Android** Flutter app: check books you
own against a wishlist so you don't buy the same book twice. All data lives
on-device in SQLite (drift); no server, auth, or network is required for core
features. Barcode scanning uses the free keyless Open Library API for
ISBN → title lookups.

It is the mobile sibling of `bookshelf-db`, a Go CLI + Postgres tool used for
desktop bulk ingestion (its "check-against" list is the app's "wishlist"). The
two interoperate through a shared JSON shape (`{"title", "author"}`), and the
matching semantics are ported 1:1 into Dart.

## Commands

```sh
flutter pub get                                     # install deps
flutter analyze                                     # must be clean
flutter test                                        # unit + widget tests
dart run build_runner build --delete-conflicting-outputs   # regen database.g.dart after schema edits
flutter build apk --debug                            # validate the Android build
flutter build apk --release                          # signed release APK
flutter config --jdk-dir /usr/lib/jvm/java-17-openjdk  # required: AGP 9 / Gradle 9.1 need Java ≤17
```

Android builds require `flutter config --jdk-dir` pointed at a JDK ≤17; do not
"fix" the Java version mismatch by upgrading the AGP/Gradle template. A build
warning that plugins (file_picker, mobile_scanner, share_plus) apply KGP is
expected and non-fatal until Flutter enforces Built-in Kotlin.

## Layout

```
lib/
  main.dart                        entry point
  src/
    app.dart                       MaterialApp.router + GoRouter routes
    core/
      matching.dart                normalize(), levenshtein, similarity, closeMatches
      export.dart / import.dart    JSON/CSV write + strict JSON parse (Go-compatible shape)
      isbn.dart                    ISBN-13/EAN-13 + ISBN-10 validation/normalization
      open_library.dart            Open Library client (dio, in-memory cache, User-Agent w/ contact email)
      providers.dart               Riverpod providers (db, repository, futures)
    data/
      database.dart                drift schema (CheckAgainst, UserLibrary, Matches, Wishlists, WishlistBooks)
      database.g.dart              GENERATED — do not edit by hand
      books_repository.dart        BooksRepository: port of bookshelf-db store.Store + named wishlists
      models.dart                  plain Dart models (no drift imports)
    features/
      home_shell.dart              3 tabs: Dashboard, Library, Wishlist
      dashboard/ library/ search/ compare/ settings/ scan/
      library/ contains book_actions.dart (shared book sheet), wishlist_tab.dart,
              wishlist_books_screen.dart (multi-select add/remove per wishlist)
    widgets/                       shared UI: add_book_sheet, add_result_dialog, close_match_picker, book_tile, wishlist_dialogs
test/                              matching, repository, export/import, isbn lookup, schema migration, widget tests
```

## Hard rules

- **Matching semantics must stay aligned with `bookshelf-db`**: uniqueness is
  by normalized title; adding a duplicate reports the existing entry plus any
  check-against hit (the app's "wishlist"); misses return close-match
  suggestions.
- **Matches are derived data**: `BooksRepository` re-syncs the matches table
  after every mutation (`addToLibrary`, `addToCheck`, removals, `clear`), so
  the UI never runs compare manually. Keep that invariant when changing the
  repository.
- **Models stay drift-free**: `lib/src/data/models.dart` has no drift imports.
- **Named wishlists are groupings, not a second store**: the `check_against`
  table is the single "All Wishlist Books" list; `WishlistBooks` only maps
  check rows into named `Wishlists`, so a book can be in many lists and
  deleting it from the all-list cascades everywhere. Keep that invariant.
- **Schema changes**: bump `schemaVersion`, add an `onUpgrade` step in
  `database.dart`, run build_runner to regen `database.g.dart`, and update tests.
- **JSON import/export shape must match the Go CLI**: array of
  `{"title", "author"}`; `title` required and non-empty; `author` optional;
  unknown keys rejected.
- **Never commit `android/build/`** (gitignored).
- **Don't change the Open Library `User-Agent` contact email** constant in
  `open_library.dart` (currently `bookshelftheapp@gmail.com`) — Open Library
  asks clients to identify themselves and rewards it with a higher rate limit.
- Keep this codebase free of comments unless they earn their place; match the
  style of the surrounding file.

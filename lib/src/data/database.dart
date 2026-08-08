import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

class CheckAgainst extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1)();
  TextColumn get author => text().withDefault(const Constant(''))();
  TextColumn get normalizedTitle => text().unique()();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();
}

class UserLibrary extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1)();
  TextColumn get author => text().withDefault(const Constant(''))();
  TextColumn get normalizedTitle => text().unique()();
  TextColumn get isbn => text().nullable()();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();
}

class Matches extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get libraryBookId =>
      integer().references(UserLibrary, #id, onDelete: KeyAction.cascade)();
  IntColumn get checkBookId =>
      integer().references(CheckAgainst, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get matchedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {libraryBookId, checkBookId},
      ];
}

/// A named wishlist; a grouping over the "all wishlist books" (check_against)
/// list.
@DataClassName('WishlistsData')
class Wishlists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Membership of a wishlist book in a named wishlist.
@DataClassName('WishlistBooksData')
class WishlistBooks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get wishlistId =>
      integer().references(Wishlists, #id, onDelete: KeyAction.cascade)();
  IntColumn get checkBookId =>
      integer().references(CheckAgainst, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {wishlistId, checkBookId},
      ];
}

@DriftDatabase(tables: [CheckAgainst, UserLibrary, Matches, Wishlists, WishlistBooks])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(wishlists);
            await m.createTable(wishlistBooks);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'bookshelf.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

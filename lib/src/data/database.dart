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

@DriftDatabase(tables: [CheckAgainst, UserLibrary, Matches])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          // Future migrations added here, e.g. isbn column on user_library.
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

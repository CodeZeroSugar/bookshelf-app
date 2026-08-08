// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $CheckAgainstTable extends CheckAgainst
    with TableInfo<$CheckAgainstTable, CheckAgainstData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CheckAgainstTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _normalizedTitleMeta = const VerificationMeta(
    'normalizedTitle',
  );
  @override
  late final GeneratedColumn<String> normalizedTitle = GeneratedColumn<String>(
    'normalized_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    author,
    normalizedTitle,
    addedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'check_against';
  @override
  VerificationContext validateIntegrity(
    Insertable<CheckAgainstData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('normalized_title')) {
      context.handle(
        _normalizedTitleMeta,
        normalizedTitle.isAcceptableOrUnknown(
          data['normalized_title']!,
          _normalizedTitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedTitleMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CheckAgainstData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CheckAgainstData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      )!,
      normalizedTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_title'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $CheckAgainstTable createAlias(String alias) {
    return $CheckAgainstTable(attachedDatabase, alias);
  }
}

class CheckAgainstData extends DataClass
    implements Insertable<CheckAgainstData> {
  final int id;
  final String title;
  final String author;
  final String normalizedTitle;
  final DateTime addedAt;
  const CheckAgainstData({
    required this.id,
    required this.title,
    required this.author,
    required this.normalizedTitle,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['author'] = Variable<String>(author);
    map['normalized_title'] = Variable<String>(normalizedTitle);
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  CheckAgainstCompanion toCompanion(bool nullToAbsent) {
    return CheckAgainstCompanion(
      id: Value(id),
      title: Value(title),
      author: Value(author),
      normalizedTitle: Value(normalizedTitle),
      addedAt: Value(addedAt),
    );
  }

  factory CheckAgainstData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CheckAgainstData(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      author: serializer.fromJson<String>(json['author']),
      normalizedTitle: serializer.fromJson<String>(json['normalizedTitle']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'author': serializer.toJson<String>(author),
      'normalizedTitle': serializer.toJson<String>(normalizedTitle),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  CheckAgainstData copyWith({
    int? id,
    String? title,
    String? author,
    String? normalizedTitle,
    DateTime? addedAt,
  }) => CheckAgainstData(
    id: id ?? this.id,
    title: title ?? this.title,
    author: author ?? this.author,
    normalizedTitle: normalizedTitle ?? this.normalizedTitle,
    addedAt: addedAt ?? this.addedAt,
  );
  CheckAgainstData copyWithCompanion(CheckAgainstCompanion data) {
    return CheckAgainstData(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      author: data.author.present ? data.author.value : this.author,
      normalizedTitle: data.normalizedTitle.present
          ? data.normalizedTitle.value
          : this.normalizedTitle,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CheckAgainstData(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('normalizedTitle: $normalizedTitle, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, author, normalizedTitle, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CheckAgainstData &&
          other.id == this.id &&
          other.title == this.title &&
          other.author == this.author &&
          other.normalizedTitle == this.normalizedTitle &&
          other.addedAt == this.addedAt);
}

class CheckAgainstCompanion extends UpdateCompanion<CheckAgainstData> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> author;
  final Value<String> normalizedTitle;
  final Value<DateTime> addedAt;
  const CheckAgainstCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.author = const Value.absent(),
    this.normalizedTitle = const Value.absent(),
    this.addedAt = const Value.absent(),
  });
  CheckAgainstCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.author = const Value.absent(),
    required String normalizedTitle,
    this.addedAt = const Value.absent(),
  }) : title = Value(title),
       normalizedTitle = Value(normalizedTitle);
  static Insertable<CheckAgainstData> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? author,
    Expression<String>? normalizedTitle,
    Expression<DateTime>? addedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (author != null) 'author': author,
      if (normalizedTitle != null) 'normalized_title': normalizedTitle,
      if (addedAt != null) 'added_at': addedAt,
    });
  }

  CheckAgainstCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? author,
    Value<String>? normalizedTitle,
    Value<DateTime>? addedAt,
  }) {
    return CheckAgainstCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      normalizedTitle: normalizedTitle ?? this.normalizedTitle,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (normalizedTitle.present) {
      map['normalized_title'] = Variable<String>(normalizedTitle.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CheckAgainstCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('normalizedTitle: $normalizedTitle, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }
}

class $UserLibraryTable extends UserLibrary
    with TableInfo<$UserLibraryTable, UserLibraryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserLibraryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _normalizedTitleMeta = const VerificationMeta(
    'normalizedTitle',
  );
  @override
  late final GeneratedColumn<String> normalizedTitle = GeneratedColumn<String>(
    'normalized_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _isbnMeta = const VerificationMeta('isbn');
  @override
  late final GeneratedColumn<String> isbn = GeneratedColumn<String>(
    'isbn',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    author,
    normalizedTitle,
    isbn,
    addedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_library';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserLibraryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('normalized_title')) {
      context.handle(
        _normalizedTitleMeta,
        normalizedTitle.isAcceptableOrUnknown(
          data['normalized_title']!,
          _normalizedTitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedTitleMeta);
    }
    if (data.containsKey('isbn')) {
      context.handle(
        _isbnMeta,
        isbn.isAcceptableOrUnknown(data['isbn']!, _isbnMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserLibraryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserLibraryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      )!,
      normalizedTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_title'],
      )!,
      isbn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}isbn'],
      ),
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $UserLibraryTable createAlias(String alias) {
    return $UserLibraryTable(attachedDatabase, alias);
  }
}

class UserLibraryData extends DataClass implements Insertable<UserLibraryData> {
  final int id;
  final String title;
  final String author;
  final String normalizedTitle;
  final String? isbn;
  final DateTime addedAt;
  const UserLibraryData({
    required this.id,
    required this.title,
    required this.author,
    required this.normalizedTitle,
    this.isbn,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['author'] = Variable<String>(author);
    map['normalized_title'] = Variable<String>(normalizedTitle);
    if (!nullToAbsent || isbn != null) {
      map['isbn'] = Variable<String>(isbn);
    }
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  UserLibraryCompanion toCompanion(bool nullToAbsent) {
    return UserLibraryCompanion(
      id: Value(id),
      title: Value(title),
      author: Value(author),
      normalizedTitle: Value(normalizedTitle),
      isbn: isbn == null && nullToAbsent ? const Value.absent() : Value(isbn),
      addedAt: Value(addedAt),
    );
  }

  factory UserLibraryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserLibraryData(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      author: serializer.fromJson<String>(json['author']),
      normalizedTitle: serializer.fromJson<String>(json['normalizedTitle']),
      isbn: serializer.fromJson<String?>(json['isbn']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'author': serializer.toJson<String>(author),
      'normalizedTitle': serializer.toJson<String>(normalizedTitle),
      'isbn': serializer.toJson<String?>(isbn),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  UserLibraryData copyWith({
    int? id,
    String? title,
    String? author,
    String? normalizedTitle,
    Value<String?> isbn = const Value.absent(),
    DateTime? addedAt,
  }) => UserLibraryData(
    id: id ?? this.id,
    title: title ?? this.title,
    author: author ?? this.author,
    normalizedTitle: normalizedTitle ?? this.normalizedTitle,
    isbn: isbn.present ? isbn.value : this.isbn,
    addedAt: addedAt ?? this.addedAt,
  );
  UserLibraryData copyWithCompanion(UserLibraryCompanion data) {
    return UserLibraryData(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      author: data.author.present ? data.author.value : this.author,
      normalizedTitle: data.normalizedTitle.present
          ? data.normalizedTitle.value
          : this.normalizedTitle,
      isbn: data.isbn.present ? data.isbn.value : this.isbn,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserLibraryData(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('normalizedTitle: $normalizedTitle, ')
          ..write('isbn: $isbn, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, author, normalizedTitle, isbn, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserLibraryData &&
          other.id == this.id &&
          other.title == this.title &&
          other.author == this.author &&
          other.normalizedTitle == this.normalizedTitle &&
          other.isbn == this.isbn &&
          other.addedAt == this.addedAt);
}

class UserLibraryCompanion extends UpdateCompanion<UserLibraryData> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> author;
  final Value<String> normalizedTitle;
  final Value<String?> isbn;
  final Value<DateTime> addedAt;
  const UserLibraryCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.author = const Value.absent(),
    this.normalizedTitle = const Value.absent(),
    this.isbn = const Value.absent(),
    this.addedAt = const Value.absent(),
  });
  UserLibraryCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.author = const Value.absent(),
    required String normalizedTitle,
    this.isbn = const Value.absent(),
    this.addedAt = const Value.absent(),
  }) : title = Value(title),
       normalizedTitle = Value(normalizedTitle);
  static Insertable<UserLibraryData> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? author,
    Expression<String>? normalizedTitle,
    Expression<String>? isbn,
    Expression<DateTime>? addedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (author != null) 'author': author,
      if (normalizedTitle != null) 'normalized_title': normalizedTitle,
      if (isbn != null) 'isbn': isbn,
      if (addedAt != null) 'added_at': addedAt,
    });
  }

  UserLibraryCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? author,
    Value<String>? normalizedTitle,
    Value<String?>? isbn,
    Value<DateTime>? addedAt,
  }) {
    return UserLibraryCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      normalizedTitle: normalizedTitle ?? this.normalizedTitle,
      isbn: isbn ?? this.isbn,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (normalizedTitle.present) {
      map['normalized_title'] = Variable<String>(normalizedTitle.value);
    }
    if (isbn.present) {
      map['isbn'] = Variable<String>(isbn.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserLibraryCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('normalizedTitle: $normalizedTitle, ')
          ..write('isbn: $isbn, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }
}

class $MatchesTable extends Matches with TableInfo<$MatchesTable, Matche> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _libraryBookIdMeta = const VerificationMeta(
    'libraryBookId',
  );
  @override
  late final GeneratedColumn<int> libraryBookId = GeneratedColumn<int>(
    'library_book_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES user_library (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _checkBookIdMeta = const VerificationMeta(
    'checkBookId',
  );
  @override
  late final GeneratedColumn<int> checkBookId = GeneratedColumn<int>(
    'check_book_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES check_against (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _matchedAtMeta = const VerificationMeta(
    'matchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> matchedAt = GeneratedColumn<DateTime>(
    'matched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    libraryBookId,
    checkBookId,
    matchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'matches';
  @override
  VerificationContext validateIntegrity(
    Insertable<Matche> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('library_book_id')) {
      context.handle(
        _libraryBookIdMeta,
        libraryBookId.isAcceptableOrUnknown(
          data['library_book_id']!,
          _libraryBookIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_libraryBookIdMeta);
    }
    if (data.containsKey('check_book_id')) {
      context.handle(
        _checkBookIdMeta,
        checkBookId.isAcceptableOrUnknown(
          data['check_book_id']!,
          _checkBookIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_checkBookIdMeta);
    }
    if (data.containsKey('matched_at')) {
      context.handle(
        _matchedAtMeta,
        matchedAt.isAcceptableOrUnknown(data['matched_at']!, _matchedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {libraryBookId, checkBookId},
  ];
  @override
  Matche map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Matche(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      libraryBookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}library_book_id'],
      )!,
      checkBookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}check_book_id'],
      )!,
      matchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}matched_at'],
      )!,
    );
  }

  @override
  $MatchesTable createAlias(String alias) {
    return $MatchesTable(attachedDatabase, alias);
  }
}

class Matche extends DataClass implements Insertable<Matche> {
  final int id;
  final int libraryBookId;
  final int checkBookId;
  final DateTime matchedAt;
  const Matche({
    required this.id,
    required this.libraryBookId,
    required this.checkBookId,
    required this.matchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['library_book_id'] = Variable<int>(libraryBookId);
    map['check_book_id'] = Variable<int>(checkBookId);
    map['matched_at'] = Variable<DateTime>(matchedAt);
    return map;
  }

  MatchesCompanion toCompanion(bool nullToAbsent) {
    return MatchesCompanion(
      id: Value(id),
      libraryBookId: Value(libraryBookId),
      checkBookId: Value(checkBookId),
      matchedAt: Value(matchedAt),
    );
  }

  factory Matche.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Matche(
      id: serializer.fromJson<int>(json['id']),
      libraryBookId: serializer.fromJson<int>(json['libraryBookId']),
      checkBookId: serializer.fromJson<int>(json['checkBookId']),
      matchedAt: serializer.fromJson<DateTime>(json['matchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'libraryBookId': serializer.toJson<int>(libraryBookId),
      'checkBookId': serializer.toJson<int>(checkBookId),
      'matchedAt': serializer.toJson<DateTime>(matchedAt),
    };
  }

  Matche copyWith({
    int? id,
    int? libraryBookId,
    int? checkBookId,
    DateTime? matchedAt,
  }) => Matche(
    id: id ?? this.id,
    libraryBookId: libraryBookId ?? this.libraryBookId,
    checkBookId: checkBookId ?? this.checkBookId,
    matchedAt: matchedAt ?? this.matchedAt,
  );
  Matche copyWithCompanion(MatchesCompanion data) {
    return Matche(
      id: data.id.present ? data.id.value : this.id,
      libraryBookId: data.libraryBookId.present
          ? data.libraryBookId.value
          : this.libraryBookId,
      checkBookId: data.checkBookId.present
          ? data.checkBookId.value
          : this.checkBookId,
      matchedAt: data.matchedAt.present ? data.matchedAt.value : this.matchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Matche(')
          ..write('id: $id, ')
          ..write('libraryBookId: $libraryBookId, ')
          ..write('checkBookId: $checkBookId, ')
          ..write('matchedAt: $matchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, libraryBookId, checkBookId, matchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Matche &&
          other.id == this.id &&
          other.libraryBookId == this.libraryBookId &&
          other.checkBookId == this.checkBookId &&
          other.matchedAt == this.matchedAt);
}

class MatchesCompanion extends UpdateCompanion<Matche> {
  final Value<int> id;
  final Value<int> libraryBookId;
  final Value<int> checkBookId;
  final Value<DateTime> matchedAt;
  const MatchesCompanion({
    this.id = const Value.absent(),
    this.libraryBookId = const Value.absent(),
    this.checkBookId = const Value.absent(),
    this.matchedAt = const Value.absent(),
  });
  MatchesCompanion.insert({
    this.id = const Value.absent(),
    required int libraryBookId,
    required int checkBookId,
    this.matchedAt = const Value.absent(),
  }) : libraryBookId = Value(libraryBookId),
       checkBookId = Value(checkBookId);
  static Insertable<Matche> custom({
    Expression<int>? id,
    Expression<int>? libraryBookId,
    Expression<int>? checkBookId,
    Expression<DateTime>? matchedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (libraryBookId != null) 'library_book_id': libraryBookId,
      if (checkBookId != null) 'check_book_id': checkBookId,
      if (matchedAt != null) 'matched_at': matchedAt,
    });
  }

  MatchesCompanion copyWith({
    Value<int>? id,
    Value<int>? libraryBookId,
    Value<int>? checkBookId,
    Value<DateTime>? matchedAt,
  }) {
    return MatchesCompanion(
      id: id ?? this.id,
      libraryBookId: libraryBookId ?? this.libraryBookId,
      checkBookId: checkBookId ?? this.checkBookId,
      matchedAt: matchedAt ?? this.matchedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (libraryBookId.present) {
      map['library_book_id'] = Variable<int>(libraryBookId.value);
    }
    if (checkBookId.present) {
      map['check_book_id'] = Variable<int>(checkBookId.value);
    }
    if (matchedAt.present) {
      map['matched_at'] = Variable<DateTime>(matchedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatchesCompanion(')
          ..write('id: $id, ')
          ..write('libraryBookId: $libraryBookId, ')
          ..write('checkBookId: $checkBookId, ')
          ..write('matchedAt: $matchedAt')
          ..write(')'))
        .toString();
  }
}

class $WishlistsTable extends Wishlists
    with TableInfo<$WishlistsTable, WishlistsData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WishlistsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wishlists';
  @override
  VerificationContext validateIntegrity(
    Insertable<WishlistsData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WishlistsData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WishlistsData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $WishlistsTable createAlias(String alias) {
    return $WishlistsTable(attachedDatabase, alias);
  }
}

class WishlistsData extends DataClass implements Insertable<WishlistsData> {
  final int id;
  final String name;
  final DateTime createdAt;
  const WishlistsData({
    required this.id,
    required this.name,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  WishlistsCompanion toCompanion(bool nullToAbsent) {
    return WishlistsCompanion(
      id: Value(id),
      name: Value(name),
      createdAt: Value(createdAt),
    );
  }

  factory WishlistsData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WishlistsData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  WishlistsData copyWith({int? id, String? name, DateTime? createdAt}) =>
      WishlistsData(
        id: id ?? this.id,
        name: name ?? this.name,
        createdAt: createdAt ?? this.createdAt,
      );
  WishlistsData copyWithCompanion(WishlistsCompanion data) {
    return WishlistsData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WishlistsData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WishlistsData &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAt == this.createdAt);
}

class WishlistsCompanion extends UpdateCompanion<WishlistsData> {
  final Value<int> id;
  final Value<String> name;
  final Value<DateTime> createdAt;
  const WishlistsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  WishlistsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<WishlistsData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  WishlistsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DateTime>? createdAt,
  }) {
    return WishlistsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WishlistsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $WishlistBooksTable extends WishlistBooks
    with TableInfo<$WishlistBooksTable, WishlistBooksData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WishlistBooksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _wishlistIdMeta = const VerificationMeta(
    'wishlistId',
  );
  @override
  late final GeneratedColumn<int> wishlistId = GeneratedColumn<int>(
    'wishlist_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES wishlists (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _checkBookIdMeta = const VerificationMeta(
    'checkBookId',
  );
  @override
  late final GeneratedColumn<int> checkBookId = GeneratedColumn<int>(
    'check_book_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES check_against (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, wishlistId, checkBookId, addedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wishlist_books';
  @override
  VerificationContext validateIntegrity(
    Insertable<WishlistBooksData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('wishlist_id')) {
      context.handle(
        _wishlistIdMeta,
        wishlistId.isAcceptableOrUnknown(data['wishlist_id']!, _wishlistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wishlistIdMeta);
    }
    if (data.containsKey('check_book_id')) {
      context.handle(
        _checkBookIdMeta,
        checkBookId.isAcceptableOrUnknown(
          data['check_book_id']!,
          _checkBookIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_checkBookIdMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {wishlistId, checkBookId},
  ];
  @override
  WishlistBooksData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WishlistBooksData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      wishlistId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wishlist_id'],
      )!,
      checkBookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}check_book_id'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $WishlistBooksTable createAlias(String alias) {
    return $WishlistBooksTable(attachedDatabase, alias);
  }
}

class WishlistBooksData extends DataClass
    implements Insertable<WishlistBooksData> {
  final int id;
  final int wishlistId;
  final int checkBookId;
  final DateTime addedAt;
  const WishlistBooksData({
    required this.id,
    required this.wishlistId,
    required this.checkBookId,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['wishlist_id'] = Variable<int>(wishlistId);
    map['check_book_id'] = Variable<int>(checkBookId);
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  WishlistBooksCompanion toCompanion(bool nullToAbsent) {
    return WishlistBooksCompanion(
      id: Value(id),
      wishlistId: Value(wishlistId),
      checkBookId: Value(checkBookId),
      addedAt: Value(addedAt),
    );
  }

  factory WishlistBooksData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WishlistBooksData(
      id: serializer.fromJson<int>(json['id']),
      wishlistId: serializer.fromJson<int>(json['wishlistId']),
      checkBookId: serializer.fromJson<int>(json['checkBookId']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'wishlistId': serializer.toJson<int>(wishlistId),
      'checkBookId': serializer.toJson<int>(checkBookId),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  WishlistBooksData copyWith({
    int? id,
    int? wishlistId,
    int? checkBookId,
    DateTime? addedAt,
  }) => WishlistBooksData(
    id: id ?? this.id,
    wishlistId: wishlistId ?? this.wishlistId,
    checkBookId: checkBookId ?? this.checkBookId,
    addedAt: addedAt ?? this.addedAt,
  );
  WishlistBooksData copyWithCompanion(WishlistBooksCompanion data) {
    return WishlistBooksData(
      id: data.id.present ? data.id.value : this.id,
      wishlistId: data.wishlistId.present
          ? data.wishlistId.value
          : this.wishlistId,
      checkBookId: data.checkBookId.present
          ? data.checkBookId.value
          : this.checkBookId,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WishlistBooksData(')
          ..write('id: $id, ')
          ..write('wishlistId: $wishlistId, ')
          ..write('checkBookId: $checkBookId, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, wishlistId, checkBookId, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WishlistBooksData &&
          other.id == this.id &&
          other.wishlistId == this.wishlistId &&
          other.checkBookId == this.checkBookId &&
          other.addedAt == this.addedAt);
}

class WishlistBooksCompanion extends UpdateCompanion<WishlistBooksData> {
  final Value<int> id;
  final Value<int> wishlistId;
  final Value<int> checkBookId;
  final Value<DateTime> addedAt;
  const WishlistBooksCompanion({
    this.id = const Value.absent(),
    this.wishlistId = const Value.absent(),
    this.checkBookId = const Value.absent(),
    this.addedAt = const Value.absent(),
  });
  WishlistBooksCompanion.insert({
    this.id = const Value.absent(),
    required int wishlistId,
    required int checkBookId,
    this.addedAt = const Value.absent(),
  }) : wishlistId = Value(wishlistId),
       checkBookId = Value(checkBookId);
  static Insertable<WishlistBooksData> custom({
    Expression<int>? id,
    Expression<int>? wishlistId,
    Expression<int>? checkBookId,
    Expression<DateTime>? addedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (wishlistId != null) 'wishlist_id': wishlistId,
      if (checkBookId != null) 'check_book_id': checkBookId,
      if (addedAt != null) 'added_at': addedAt,
    });
  }

  WishlistBooksCompanion copyWith({
    Value<int>? id,
    Value<int>? wishlistId,
    Value<int>? checkBookId,
    Value<DateTime>? addedAt,
  }) {
    return WishlistBooksCompanion(
      id: id ?? this.id,
      wishlistId: wishlistId ?? this.wishlistId,
      checkBookId: checkBookId ?? this.checkBookId,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (wishlistId.present) {
      map['wishlist_id'] = Variable<int>(wishlistId.value);
    }
    if (checkBookId.present) {
      map['check_book_id'] = Variable<int>(checkBookId.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WishlistBooksCompanion(')
          ..write('id: $id, ')
          ..write('wishlistId: $wishlistId, ')
          ..write('checkBookId: $checkBookId, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CheckAgainstTable checkAgainst = $CheckAgainstTable(this);
  late final $UserLibraryTable userLibrary = $UserLibraryTable(this);
  late final $MatchesTable matches = $MatchesTable(this);
  late final $WishlistsTable wishlists = $WishlistsTable(this);
  late final $WishlistBooksTable wishlistBooks = $WishlistBooksTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    checkAgainst,
    userLibrary,
    matches,
    wishlists,
    wishlistBooks,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'user_library',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('matches', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'check_against',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('matches', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'wishlists',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('wishlist_books', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'check_against',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('wishlist_books', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$CheckAgainstTableCreateCompanionBuilder =
    CheckAgainstCompanion Function({
      Value<int> id,
      required String title,
      Value<String> author,
      required String normalizedTitle,
      Value<DateTime> addedAt,
    });
typedef $$CheckAgainstTableUpdateCompanionBuilder =
    CheckAgainstCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> author,
      Value<String> normalizedTitle,
      Value<DateTime> addedAt,
    });

final class $$CheckAgainstTableReferences
    extends
        BaseReferences<_$AppDatabase, $CheckAgainstTable, CheckAgainstData> {
  $$CheckAgainstTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MatchesTable, List<Matche>> _matchesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.matches,
    aliasName: 'check_against__id__matches__check_book_id',
  );

  $$MatchesTableProcessedTableManager get matchesRefs {
    final manager = $$MatchesTableTableManager(
      $_db,
      $_db.matches,
    ).filter((f) => f.checkBookId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_matchesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WishlistBooksTable, List<WishlistBooksData>>
  _wishlistBooksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.wishlistBooks,
    aliasName: 'check_against__id__wishlist_books__check_book_id',
  );

  $$WishlistBooksTableProcessedTableManager get wishlistBooksRefs {
    final manager = $$WishlistBooksTableTableManager(
      $_db,
      $_db.wishlistBooks,
    ).filter((f) => f.checkBookId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_wishlistBooksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CheckAgainstTableFilterComposer
    extends Composer<_$AppDatabase, $CheckAgainstTable> {
  $$CheckAgainstTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedTitle => $composableBuilder(
    column: $table.normalizedTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> matchesRefs(
    Expression<bool> Function($$MatchesTableFilterComposer f) f,
  ) {
    final $$MatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.checkBookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableFilterComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> wishlistBooksRefs(
    Expression<bool> Function($$WishlistBooksTableFilterComposer f) f,
  ) {
    final $$WishlistBooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wishlistBooks,
      getReferencedColumn: (t) => t.checkBookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WishlistBooksTableFilterComposer(
            $db: $db,
            $table: $db.wishlistBooks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CheckAgainstTableOrderingComposer
    extends Composer<_$AppDatabase, $CheckAgainstTable> {
  $$CheckAgainstTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedTitle => $composableBuilder(
    column: $table.normalizedTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CheckAgainstTableAnnotationComposer
    extends Composer<_$AppDatabase, $CheckAgainstTable> {
  $$CheckAgainstTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get normalizedTitle => $composableBuilder(
    column: $table.normalizedTitle,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  Expression<T> matchesRefs<T extends Object>(
    Expression<T> Function($$MatchesTableAnnotationComposer a) f,
  ) {
    final $$MatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.checkBookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> wishlistBooksRefs<T extends Object>(
    Expression<T> Function($$WishlistBooksTableAnnotationComposer a) f,
  ) {
    final $$WishlistBooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wishlistBooks,
      getReferencedColumn: (t) => t.checkBookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WishlistBooksTableAnnotationComposer(
            $db: $db,
            $table: $db.wishlistBooks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CheckAgainstTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CheckAgainstTable,
          CheckAgainstData,
          $$CheckAgainstTableFilterComposer,
          $$CheckAgainstTableOrderingComposer,
          $$CheckAgainstTableAnnotationComposer,
          $$CheckAgainstTableCreateCompanionBuilder,
          $$CheckAgainstTableUpdateCompanionBuilder,
          (CheckAgainstData, $$CheckAgainstTableReferences),
          CheckAgainstData,
          PrefetchHooks Function({bool matchesRefs, bool wishlistBooksRefs})
        > {
  $$CheckAgainstTableTableManager(_$AppDatabase db, $CheckAgainstTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CheckAgainstTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CheckAgainstTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CheckAgainstTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> author = const Value.absent(),
                Value<String> normalizedTitle = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
              }) => CheckAgainstCompanion(
                id: id,
                title: title,
                author: author,
                normalizedTitle: normalizedTitle,
                addedAt: addedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                Value<String> author = const Value.absent(),
                required String normalizedTitle,
                Value<DateTime> addedAt = const Value.absent(),
              }) => CheckAgainstCompanion.insert(
                id: id,
                title: title,
                author: author,
                normalizedTitle: normalizedTitle,
                addedAt: addedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CheckAgainstTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({matchesRefs = false, wishlistBooksRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (matchesRefs) db.matches,
                    if (wishlistBooksRefs) db.wishlistBooks,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (matchesRefs)
                        await $_getPrefetchedData<
                          CheckAgainstData,
                          $CheckAgainstTable,
                          Matche
                        >(
                          currentTable: table,
                          referencedTable: $$CheckAgainstTableReferences
                              ._matchesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CheckAgainstTableReferences(
                                db,
                                table,
                                p0,
                              ).matchesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.checkBookId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (wishlistBooksRefs)
                        await $_getPrefetchedData<
                          CheckAgainstData,
                          $CheckAgainstTable,
                          WishlistBooksData
                        >(
                          currentTable: table,
                          referencedTable: $$CheckAgainstTableReferences
                              ._wishlistBooksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CheckAgainstTableReferences(
                                db,
                                table,
                                p0,
                              ).wishlistBooksRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.checkBookId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CheckAgainstTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CheckAgainstTable,
      CheckAgainstData,
      $$CheckAgainstTableFilterComposer,
      $$CheckAgainstTableOrderingComposer,
      $$CheckAgainstTableAnnotationComposer,
      $$CheckAgainstTableCreateCompanionBuilder,
      $$CheckAgainstTableUpdateCompanionBuilder,
      (CheckAgainstData, $$CheckAgainstTableReferences),
      CheckAgainstData,
      PrefetchHooks Function({bool matchesRefs, bool wishlistBooksRefs})
    >;
typedef $$UserLibraryTableCreateCompanionBuilder =
    UserLibraryCompanion Function({
      Value<int> id,
      required String title,
      Value<String> author,
      required String normalizedTitle,
      Value<String?> isbn,
      Value<DateTime> addedAt,
    });
typedef $$UserLibraryTableUpdateCompanionBuilder =
    UserLibraryCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> author,
      Value<String> normalizedTitle,
      Value<String?> isbn,
      Value<DateTime> addedAt,
    });

final class $$UserLibraryTableReferences
    extends BaseReferences<_$AppDatabase, $UserLibraryTable, UserLibraryData> {
  $$UserLibraryTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MatchesTable, List<Matche>> _matchesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.matches,
    aliasName: 'user_library__id__matches__library_book_id',
  );

  $$MatchesTableProcessedTableManager get matchesRefs {
    final manager = $$MatchesTableTableManager(
      $_db,
      $_db.matches,
    ).filter((f) => f.libraryBookId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_matchesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UserLibraryTableFilterComposer
    extends Composer<_$AppDatabase, $UserLibraryTable> {
  $$UserLibraryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedTitle => $composableBuilder(
    column: $table.normalizedTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get isbn => $composableBuilder(
    column: $table.isbn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> matchesRefs(
    Expression<bool> Function($$MatchesTableFilterComposer f) f,
  ) {
    final $$MatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.libraryBookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableFilterComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UserLibraryTableOrderingComposer
    extends Composer<_$AppDatabase, $UserLibraryTable> {
  $$UserLibraryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedTitle => $composableBuilder(
    column: $table.normalizedTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get isbn => $composableBuilder(
    column: $table.isbn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserLibraryTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserLibraryTable> {
  $$UserLibraryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get normalizedTitle => $composableBuilder(
    column: $table.normalizedTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get isbn =>
      $composableBuilder(column: $table.isbn, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  Expression<T> matchesRefs<T extends Object>(
    Expression<T> Function($$MatchesTableAnnotationComposer a) f,
  ) {
    final $$MatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.libraryBookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UserLibraryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserLibraryTable,
          UserLibraryData,
          $$UserLibraryTableFilterComposer,
          $$UserLibraryTableOrderingComposer,
          $$UserLibraryTableAnnotationComposer,
          $$UserLibraryTableCreateCompanionBuilder,
          $$UserLibraryTableUpdateCompanionBuilder,
          (UserLibraryData, $$UserLibraryTableReferences),
          UserLibraryData,
          PrefetchHooks Function({bool matchesRefs})
        > {
  $$UserLibraryTableTableManager(_$AppDatabase db, $UserLibraryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserLibraryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserLibraryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserLibraryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> author = const Value.absent(),
                Value<String> normalizedTitle = const Value.absent(),
                Value<String?> isbn = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
              }) => UserLibraryCompanion(
                id: id,
                title: title,
                author: author,
                normalizedTitle: normalizedTitle,
                isbn: isbn,
                addedAt: addedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                Value<String> author = const Value.absent(),
                required String normalizedTitle,
                Value<String?> isbn = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
              }) => UserLibraryCompanion.insert(
                id: id,
                title: title,
                author: author,
                normalizedTitle: normalizedTitle,
                isbn: isbn,
                addedAt: addedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$UserLibraryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({matchesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (matchesRefs) db.matches],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (matchesRefs)
                    await $_getPrefetchedData<
                      UserLibraryData,
                      $UserLibraryTable,
                      Matche
                    >(
                      currentTable: table,
                      referencedTable: $$UserLibraryTableReferences
                          ._matchesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$UserLibraryTableReferences(
                            db,
                            table,
                            p0,
                          ).matchesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.libraryBookId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$UserLibraryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserLibraryTable,
      UserLibraryData,
      $$UserLibraryTableFilterComposer,
      $$UserLibraryTableOrderingComposer,
      $$UserLibraryTableAnnotationComposer,
      $$UserLibraryTableCreateCompanionBuilder,
      $$UserLibraryTableUpdateCompanionBuilder,
      (UserLibraryData, $$UserLibraryTableReferences),
      UserLibraryData,
      PrefetchHooks Function({bool matchesRefs})
    >;
typedef $$MatchesTableCreateCompanionBuilder =
    MatchesCompanion Function({
      Value<int> id,
      required int libraryBookId,
      required int checkBookId,
      Value<DateTime> matchedAt,
    });
typedef $$MatchesTableUpdateCompanionBuilder =
    MatchesCompanion Function({
      Value<int> id,
      Value<int> libraryBookId,
      Value<int> checkBookId,
      Value<DateTime> matchedAt,
    });

final class $$MatchesTableReferences
    extends BaseReferences<_$AppDatabase, $MatchesTable, Matche> {
  $$MatchesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UserLibraryTable _libraryBookIdTable(_$AppDatabase db) =>
      db.userLibrary.createAlias('matches__library_book_id__user_library__id');

  $$UserLibraryTableProcessedTableManager get libraryBookId {
    final $_column = $_itemColumn<int>('library_book_id')!;

    final manager = $$UserLibraryTableTableManager(
      $_db,
      $_db.userLibrary,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_libraryBookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CheckAgainstTable _checkBookIdTable(_$AppDatabase db) =>
      db.checkAgainst.createAlias('matches__check_book_id__check_against__id');

  $$CheckAgainstTableProcessedTableManager get checkBookId {
    final $_column = $_itemColumn<int>('check_book_id')!;

    final manager = $$CheckAgainstTableTableManager(
      $_db,
      $_db.checkAgainst,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_checkBookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MatchesTableFilterComposer
    extends Composer<_$AppDatabase, $MatchesTable> {
  $$MatchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get matchedAt => $composableBuilder(
    column: $table.matchedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$UserLibraryTableFilterComposer get libraryBookId {
    final $$UserLibraryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryBookId,
      referencedTable: $db.userLibrary,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserLibraryTableFilterComposer(
            $db: $db,
            $table: $db.userLibrary,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CheckAgainstTableFilterComposer get checkBookId {
    final $$CheckAgainstTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.checkBookId,
      referencedTable: $db.checkAgainst,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CheckAgainstTableFilterComposer(
            $db: $db,
            $table: $db.checkAgainst,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $MatchesTable> {
  $$MatchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get matchedAt => $composableBuilder(
    column: $table.matchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$UserLibraryTableOrderingComposer get libraryBookId {
    final $$UserLibraryTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryBookId,
      referencedTable: $db.userLibrary,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserLibraryTableOrderingComposer(
            $db: $db,
            $table: $db.userLibrary,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CheckAgainstTableOrderingComposer get checkBookId {
    final $$CheckAgainstTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.checkBookId,
      referencedTable: $db.checkAgainst,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CheckAgainstTableOrderingComposer(
            $db: $db,
            $table: $db.checkAgainst,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MatchesTable> {
  $$MatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get matchedAt =>
      $composableBuilder(column: $table.matchedAt, builder: (column) => column);

  $$UserLibraryTableAnnotationComposer get libraryBookId {
    final $$UserLibraryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libraryBookId,
      referencedTable: $db.userLibrary,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserLibraryTableAnnotationComposer(
            $db: $db,
            $table: $db.userLibrary,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CheckAgainstTableAnnotationComposer get checkBookId {
    final $$CheckAgainstTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.checkBookId,
      referencedTable: $db.checkAgainst,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CheckAgainstTableAnnotationComposer(
            $db: $db,
            $table: $db.checkAgainst,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MatchesTable,
          Matche,
          $$MatchesTableFilterComposer,
          $$MatchesTableOrderingComposer,
          $$MatchesTableAnnotationComposer,
          $$MatchesTableCreateCompanionBuilder,
          $$MatchesTableUpdateCompanionBuilder,
          (Matche, $$MatchesTableReferences),
          Matche,
          PrefetchHooks Function({bool libraryBookId, bool checkBookId})
        > {
  $$MatchesTableTableManager(_$AppDatabase db, $MatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> libraryBookId = const Value.absent(),
                Value<int> checkBookId = const Value.absent(),
                Value<DateTime> matchedAt = const Value.absent(),
              }) => MatchesCompanion(
                id: id,
                libraryBookId: libraryBookId,
                checkBookId: checkBookId,
                matchedAt: matchedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int libraryBookId,
                required int checkBookId,
                Value<DateTime> matchedAt = const Value.absent(),
              }) => MatchesCompanion.insert(
                id: id,
                libraryBookId: libraryBookId,
                checkBookId: checkBookId,
                matchedAt: matchedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MatchesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({libraryBookId = false, checkBookId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (libraryBookId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.libraryBookId,
                                    referencedTable: $$MatchesTableReferences
                                        ._libraryBookIdTable(db),
                                    referencedColumn: $$MatchesTableReferences
                                        ._libraryBookIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (checkBookId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.checkBookId,
                                    referencedTable: $$MatchesTableReferences
                                        ._checkBookIdTable(db),
                                    referencedColumn: $$MatchesTableReferences
                                        ._checkBookIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$MatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MatchesTable,
      Matche,
      $$MatchesTableFilterComposer,
      $$MatchesTableOrderingComposer,
      $$MatchesTableAnnotationComposer,
      $$MatchesTableCreateCompanionBuilder,
      $$MatchesTableUpdateCompanionBuilder,
      (Matche, $$MatchesTableReferences),
      Matche,
      PrefetchHooks Function({bool libraryBookId, bool checkBookId})
    >;
typedef $$WishlistsTableCreateCompanionBuilder =
    WishlistsCompanion Function({
      Value<int> id,
      required String name,
      Value<DateTime> createdAt,
    });
typedef $$WishlistsTableUpdateCompanionBuilder =
    WishlistsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<DateTime> createdAt,
    });

final class $$WishlistsTableReferences
    extends BaseReferences<_$AppDatabase, $WishlistsTable, WishlistsData> {
  $$WishlistsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$WishlistBooksTable, List<WishlistBooksData>>
  _wishlistBooksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.wishlistBooks,
    aliasName: 'wishlists__id__wishlist_books__wishlist_id',
  );

  $$WishlistBooksTableProcessedTableManager get wishlistBooksRefs {
    final manager = $$WishlistBooksTableTableManager(
      $_db,
      $_db.wishlistBooks,
    ).filter((f) => f.wishlistId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_wishlistBooksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WishlistsTableFilterComposer
    extends Composer<_$AppDatabase, $WishlistsTable> {
  $$WishlistsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> wishlistBooksRefs(
    Expression<bool> Function($$WishlistBooksTableFilterComposer f) f,
  ) {
    final $$WishlistBooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wishlistBooks,
      getReferencedColumn: (t) => t.wishlistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WishlistBooksTableFilterComposer(
            $db: $db,
            $table: $db.wishlistBooks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WishlistsTableOrderingComposer
    extends Composer<_$AppDatabase, $WishlistsTable> {
  $$WishlistsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WishlistsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WishlistsTable> {
  $$WishlistsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> wishlistBooksRefs<T extends Object>(
    Expression<T> Function($$WishlistBooksTableAnnotationComposer a) f,
  ) {
    final $$WishlistBooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wishlistBooks,
      getReferencedColumn: (t) => t.wishlistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WishlistBooksTableAnnotationComposer(
            $db: $db,
            $table: $db.wishlistBooks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WishlistsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WishlistsTable,
          WishlistsData,
          $$WishlistsTableFilterComposer,
          $$WishlistsTableOrderingComposer,
          $$WishlistsTableAnnotationComposer,
          $$WishlistsTableCreateCompanionBuilder,
          $$WishlistsTableUpdateCompanionBuilder,
          (WishlistsData, $$WishlistsTableReferences),
          WishlistsData,
          PrefetchHooks Function({bool wishlistBooksRefs})
        > {
  $$WishlistsTableTableManager(_$AppDatabase db, $WishlistsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WishlistsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WishlistsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WishlistsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) =>
                  WishlistsCompanion(id: id, name: name, createdAt: createdAt),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<DateTime> createdAt = const Value.absent(),
              }) => WishlistsCompanion.insert(
                id: id,
                name: name,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$WishlistsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wishlistBooksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (wishlistBooksRefs) db.wishlistBooks,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (wishlistBooksRefs)
                    await $_getPrefetchedData<
                      WishlistsData,
                      $WishlistsTable,
                      WishlistBooksData
                    >(
                      currentTable: table,
                      referencedTable: $$WishlistsTableReferences
                          ._wishlistBooksRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$WishlistsTableReferences(
                            db,
                            table,
                            p0,
                          ).wishlistBooksRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.wishlistId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$WishlistsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WishlistsTable,
      WishlistsData,
      $$WishlistsTableFilterComposer,
      $$WishlistsTableOrderingComposer,
      $$WishlistsTableAnnotationComposer,
      $$WishlistsTableCreateCompanionBuilder,
      $$WishlistsTableUpdateCompanionBuilder,
      (WishlistsData, $$WishlistsTableReferences),
      WishlistsData,
      PrefetchHooks Function({bool wishlistBooksRefs})
    >;
typedef $$WishlistBooksTableCreateCompanionBuilder =
    WishlistBooksCompanion Function({
      Value<int> id,
      required int wishlistId,
      required int checkBookId,
      Value<DateTime> addedAt,
    });
typedef $$WishlistBooksTableUpdateCompanionBuilder =
    WishlistBooksCompanion Function({
      Value<int> id,
      Value<int> wishlistId,
      Value<int> checkBookId,
      Value<DateTime> addedAt,
    });

final class $$WishlistBooksTableReferences
    extends
        BaseReferences<_$AppDatabase, $WishlistBooksTable, WishlistBooksData> {
  $$WishlistBooksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WishlistsTable _wishlistIdTable(_$AppDatabase db) =>
      db.wishlists.createAlias('wishlist_books__wishlist_id__wishlists__id');

  $$WishlistsTableProcessedTableManager get wishlistId {
    final $_column = $_itemColumn<int>('wishlist_id')!;

    final manager = $$WishlistsTableTableManager(
      $_db,
      $_db.wishlists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wishlistIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CheckAgainstTable _checkBookIdTable(_$AppDatabase db) => db
      .checkAgainst
      .createAlias('wishlist_books__check_book_id__check_against__id');

  $$CheckAgainstTableProcessedTableManager get checkBookId {
    final $_column = $_itemColumn<int>('check_book_id')!;

    final manager = $$CheckAgainstTableTableManager(
      $_db,
      $_db.checkAgainst,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_checkBookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WishlistBooksTableFilterComposer
    extends Composer<_$AppDatabase, $WishlistBooksTable> {
  $$WishlistBooksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WishlistsTableFilterComposer get wishlistId {
    final $$WishlistsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wishlistId,
      referencedTable: $db.wishlists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WishlistsTableFilterComposer(
            $db: $db,
            $table: $db.wishlists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CheckAgainstTableFilterComposer get checkBookId {
    final $$CheckAgainstTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.checkBookId,
      referencedTable: $db.checkAgainst,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CheckAgainstTableFilterComposer(
            $db: $db,
            $table: $db.checkAgainst,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WishlistBooksTableOrderingComposer
    extends Composer<_$AppDatabase, $WishlistBooksTable> {
  $$WishlistBooksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WishlistsTableOrderingComposer get wishlistId {
    final $$WishlistsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wishlistId,
      referencedTable: $db.wishlists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WishlistsTableOrderingComposer(
            $db: $db,
            $table: $db.wishlists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CheckAgainstTableOrderingComposer get checkBookId {
    final $$CheckAgainstTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.checkBookId,
      referencedTable: $db.checkAgainst,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CheckAgainstTableOrderingComposer(
            $db: $db,
            $table: $db.checkAgainst,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WishlistBooksTableAnnotationComposer
    extends Composer<_$AppDatabase, $WishlistBooksTable> {
  $$WishlistBooksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  $$WishlistsTableAnnotationComposer get wishlistId {
    final $$WishlistsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wishlistId,
      referencedTable: $db.wishlists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WishlistsTableAnnotationComposer(
            $db: $db,
            $table: $db.wishlists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CheckAgainstTableAnnotationComposer get checkBookId {
    final $$CheckAgainstTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.checkBookId,
      referencedTable: $db.checkAgainst,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CheckAgainstTableAnnotationComposer(
            $db: $db,
            $table: $db.checkAgainst,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WishlistBooksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WishlistBooksTable,
          WishlistBooksData,
          $$WishlistBooksTableFilterComposer,
          $$WishlistBooksTableOrderingComposer,
          $$WishlistBooksTableAnnotationComposer,
          $$WishlistBooksTableCreateCompanionBuilder,
          $$WishlistBooksTableUpdateCompanionBuilder,
          (WishlistBooksData, $$WishlistBooksTableReferences),
          WishlistBooksData,
          PrefetchHooks Function({bool wishlistId, bool checkBookId})
        > {
  $$WishlistBooksTableTableManager(_$AppDatabase db, $WishlistBooksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WishlistBooksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WishlistBooksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WishlistBooksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> wishlistId = const Value.absent(),
                Value<int> checkBookId = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
              }) => WishlistBooksCompanion(
                id: id,
                wishlistId: wishlistId,
                checkBookId: checkBookId,
                addedAt: addedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int wishlistId,
                required int checkBookId,
                Value<DateTime> addedAt = const Value.absent(),
              }) => WishlistBooksCompanion.insert(
                id: id,
                wishlistId: wishlistId,
                checkBookId: checkBookId,
                addedAt: addedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$WishlistBooksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wishlistId = false, checkBookId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (wishlistId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.wishlistId,
                                referencedTable: $$WishlistBooksTableReferences
                                    ._wishlistIdTable(db),
                                referencedColumn: $$WishlistBooksTableReferences
                                    ._wishlistIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (checkBookId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.checkBookId,
                                referencedTable: $$WishlistBooksTableReferences
                                    ._checkBookIdTable(db),
                                referencedColumn: $$WishlistBooksTableReferences
                                    ._checkBookIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$WishlistBooksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WishlistBooksTable,
      WishlistBooksData,
      $$WishlistBooksTableFilterComposer,
      $$WishlistBooksTableOrderingComposer,
      $$WishlistBooksTableAnnotationComposer,
      $$WishlistBooksTableCreateCompanionBuilder,
      $$WishlistBooksTableUpdateCompanionBuilder,
      (WishlistBooksData, $$WishlistBooksTableReferences),
      WishlistBooksData,
      PrefetchHooks Function({bool wishlistId, bool checkBookId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CheckAgainstTableTableManager get checkAgainst =>
      $$CheckAgainstTableTableManager(_db, _db.checkAgainst);
  $$UserLibraryTableTableManager get userLibrary =>
      $$UserLibraryTableTableManager(_db, _db.userLibrary);
  $$MatchesTableTableManager get matches =>
      $$MatchesTableTableManager(_db, _db.matches);
  $$WishlistsTableTableManager get wishlists =>
      $$WishlistsTableTableManager(_db, _db.wishlists);
  $$WishlistBooksTableTableManager get wishlistBooks =>
      $$WishlistBooksTableTableManager(_db, _db.wishlistBooks);
}

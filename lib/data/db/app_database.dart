import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Key-value preferences stored locally (excluding API keys).
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Installed content packs (`srd-5.1`, `my-content`, and imported `.brompack.json`).
class ContentPacks extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get version => text()();
  TextColumn get rulesVersion => text()();
  TextColumn get catalogId => text().nullable()();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  BoolColumn get isBuiltIn => boolean().withDefault(const Constant(false))();
  BoolColumn get isMyContent => boolean().withDefault(const Constant(false))();
  TextColumn get manifestJson => text()();
  DateTimeColumn get importedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Individual entries (spells, items) belonging to a [ContentPacks] row.
class ContentEntries extends Table {
  TextColumn get id => text()();
  TextColumn get packId => text()();
  TextColumn get type => text()();
  TextColumn get nameEn => text()();
  TextColumn get namePt => text()();
  TextColumn get searchText => text()();
  TextColumn get dataJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// User-starred compendium entry IDs.
class Favorites extends Table {
  TextColumn get entryId => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {entryId};
}

/// Saved player characters (choices + mutable state; derived values never stored).
class Characters extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get summary => text()();
  IntColumn get totalLevel => integer()();
  TextColumn get documentJson => text()();
  IntColumn get schemaVersion => integer().withDefault(const Constant(1))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [AppSettings, ContentPacks, ContentEntries, Favorites, Characters],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Constructor for unit and widget tests using an in-memory [QueryExecutor].
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(contentPacks);
        await m.createTable(contentEntries);
        await m.createTable(favorites);
      }
      if (from < 3) {
        await m.createTable(characters);
      }
    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'brom_db',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    );
  }

  Future<String?> getSetting(String key) async {
    final query = select(appSettings)..where((t) => t.key.equals(key));
    final row = await query.getSingleOrNull();
    return row?.value;
  }

  Future<void> setSetting(String key, String value) async {
    await into(appSettings).insertOnConflictUpdate(
      AppSettingsCompanion.insert(key: key, value: value),
    );
  }
}

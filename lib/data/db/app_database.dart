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

/// Saved campaigns (`RF-CAM-001`..`006`).
class Campaigns extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get status => text()();
  TextColumn get documentJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Join table linking local editable characters to campaigns.
class CampaignCharacters extends Table {
  TextColumn get campaignId => text()();
  TextColumn get characterId => text()();

  @override
  Set<Column<Object>> get primaryKey => {campaignId, characterId};
}

/// Session diary entries belonging to a campaign (`RF-CAM-004`).
class SessionLogs extends Table {
  TextColumn get id => text()();
  TextColumn get campaignId => text()();
  IntColumn get sessionNumber => integer()();
  DateTimeColumn get sessionDate => dateTime()();
  TextColumn get title => text()();
  TextColumn get documentJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Structured campaign notes: NPCs, locations, quests, factions, notes (`RF-CAM-005`).
class CampaignNotes extends Table {
  TextColumn get id => text()();
  TextColumn get campaignId => text()();
  TextColumn get kind => text()();
  TextColumn get title => text()();
  TextColumn get documentJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Persisted Brom Conselheiro consultation threads (`RF-BRM-018`).
class AdvisorThreads extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get characterId => text().nullable()();
  TextColumn get campaignId => text().nullable()();
  TextColumn get messagesJson => text()();
  IntColumn get totalInputTokens => integer().withDefault(const Constant(0))();
  IntColumn get totalOutputTokens => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Persisted Brom one-shot / campaign adventures (`RF-BRM-010`).
class Adventures extends Table {
  TextColumn get id => text()();
  TextColumn get mode => text().withDefault(const Constant('oneShot'))();
  TextColumn get title => text()();
  TextColumn get characterId => text()();
  TextColumn get campaignId => text().nullable()();
  TextColumn get status => text()();
  TextColumn get documentJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Long-term memory entries for Brom campaigns (`RF-BRM-021`, `RF-BRM-022`).
@DataClassName('MemoryEntryRow')
class MemoryEntries extends Table {
  TextColumn get id => text()();
  TextColumn get scopeId => text()();
  TextColumn get kind => text()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get keywordsJson => text()();
  IntColumn get sessionIndex => integer().withDefault(const Constant(1))();
  BoolColumn get editedByUser => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Tombstones recording local deletions so offline deletes propagate to Supabase.
class SyncTombstones extends Table {
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  DateTimeColumn get deletedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {entityType, entityId};
}

@DriftDatabase(
  tables: [
    AppSettings,
    ContentPacks,
    ContentEntries,
    Favorites,
    Characters,
    Campaigns,
    CampaignCharacters,
    SessionLogs,
    CampaignNotes,
    AdvisorThreads,
    Adventures,
    MemoryEntries,
    SyncTombstones,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Constructor for unit and widget tests using an in-memory [QueryExecutor].
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 8;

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
      if (from < 4) {
        await m.createTable(campaigns);
        await m.createTable(campaignCharacters);
        await m.createTable(sessionLogs);
        await m.createTable(campaignNotes);
      }
      if (from < 5) {
        await m.createTable(advisorThreads);
      }
      if (from < 6) {
        await m.createTable(adventures);
      }
      if (from < 7) {
        await m.createTable(memoryEntries);
      }
      if (from < 8) {
        await m.createTable(syncTombstones);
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

  Future<void> recordTombstone(
    String entityType,
    String entityId, {
    DateTime? deletedAt,
  }) async {
    await into(syncTombstones).insertOnConflictUpdate(
      SyncTombstonesCompanion.insert(
        entityType: entityType,
        entityId: entityId,
        deletedAt: deletedAt ?? DateTime.now().toUtc(),
      ),
    );
  }

  Future<List<SyncTombstone>> getTombstones([String? entityType]) {
    if (entityType == null) {
      return select(syncTombstones).get();
    }
    return (select(
      syncTombstones,
    )..where((t) => t.entityType.equals(entityType))).get();
  }

  Future<void> clearTombstone(String entityType, String entityId) async {
    await (delete(syncTombstones)..where(
          (t) => t.entityType.equals(entityType) & t.entityId.equals(entityId),
        ))
        .go();
  }
}

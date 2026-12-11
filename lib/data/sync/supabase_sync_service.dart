import 'dart:convert';

import 'package:brom/data/brom/adventure_repository.dart';
import 'package:brom/data/brom/advisor_repository.dart';
import 'package:brom/data/brom/memory_repository.dart';
import 'package:brom/data/campaigns/campaign_repository.dart';
import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/data/content/content_repository.dart';
import 'package:brom/data/db/app_database.dart';
import 'package:brom/data/sync/cloud_sync_backend.dart';
import 'package:brom_ai/brom_ai.dart';
import 'package:content_model/content_model.dart';

/// Outcome counters from a bidirectional cloud sync pass.
class SyncReport {
  const SyncReport({
    required this.pushedCount,
    required this.pulledCount,
    required this.deletedCount,
    required this.syncedAt,
  });

  final int pushedCount;
  final int pulledCount;
  final int deletedCount;
  final DateTime syncedAt;

  int get totalChanges => pushedCount + pulledCount + deletedCount;
}

/// Last-write-wins bidirectional sync between local Drift SQLite and Supabase Postgres.
///
/// By design this service never reads or syncs BYOK LLM API keys (`SecureKeyStore`).
class SupabaseSyncService {
  SupabaseSyncService({
    required this.db,
    required this.backend,
    required ContentRepository contentRepository,
    required CharacterRepository characterRepository,
    required CampaignRepository campaignRepository,
    required AdvisorRepository advisorRepository,
    required AdventureRepository adventureRepository,
    required MemoryRepository memoryRepository,
  }) : _content = contentRepository,
       _characters = characterRepository,
       _campaigns = campaignRepository,
       _advisors = advisorRepository,
       _adventures = adventureRepository,
       _memories = memoryRepository;

  static const String lastSyncSettingKey = 'last_cloud_sync_at';
  static const String _profileUpdatedSettingKey = 'profile_prefs_updated_at';
  static const List<String> _syncedPreferenceKeys = [
    'theme_mode',
    'unit_system',
    'onboarding_completed',
    'ai_config_json',
  ];

  final AppDatabase db;
  final CloudSyncBackend backend;
  final ContentRepository _content;
  final CharacterRepository _characters;
  final CampaignRepository _campaigns;
  final AdvisorRepository _advisors;
  final AdventureRepository _adventures;
  final MemoryRepository _memories;

  Future<DateTime?> getLastSyncAt() async {
    final raw = await db.getSetting(lastSyncSettingKey);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  /// Marks non-secret user preferences as locally modified for LWW profile sync.
  Future<void> markProfilePreferencesChanged() {
    return db.setSetting(
      _profileUpdatedSettingKey,
      DateTime.now().toUtc().toIso8601String(),
    );
  }

  Future<SyncReport> syncAll(String userId) async {
    var pushed = 0;
    var pulled = 0;
    var deleted = 0;

    final tombstones = await db.getTombstones();
    final tombByTable = <String, Map<String, DateTime>>{};
    for (final t in tombstones) {
      (tombByTable[t.entityType] ??= <String, DateTime>{})[t.entityId] = t
          .deletedAt
          .toUtc();
    }

    // 1. Non-secret preferences (never touches SecureKeyStore).
    final profDelta = await _syncProfile(userId);
    pushed += profDelta.pushed;
    pulled += profDelta.pulled;

    // 2. Content packs (my-content + imported packs).
    final packDelta = await _syncContentPacks(
      userId,
      tombByTable['user_content_packs'] ?? const {},
    );
    pushed += packDelta.pushed;
    pulled += packDelta.pulled;
    deleted += packDelta.deleted;

    // 3. Favorites.
    final favDelta = await _syncFavorites(
      userId,
      tombByTable['user_favorites'] ?? const {},
    );
    pushed += favDelta.pushed;
    pulled += favDelta.pulled;
    deleted += favDelta.deleted;

    // 4. Characters.
    final summariesById = await _characters.getAllSummariesById();
    final charDelta = await _syncCollection<CharacterDocument>(
      userId: userId,
      table: 'characters',
      onConflict: 'user_id,id',
      localItems: await _characters.getAllDocuments(),
      tombstones: tombByTable['characters'] ?? const {},
      idOf: (c) => c.id,
      updatedAtOf: (c) => c.updatedAt.toUtc(),
      toRemote: (c) => {
        'user_id': userId,
        'id': c.id,
        'name': c.name,
        'summary': summariesById[c.id] ?? c.name,
        'total_level': c.levels.isEmpty ? 1 : c.levels.length,
        'schema_version': c.schemaVersion,
        'document_json': _toJsonMap(c.toJson()),
        'updated_at': c.updatedAt.toUtc().toIso8601String(),
        'deleted_at': null,
      },
      fromRemote: (row) {
        final json = _asMap(row['document_json']);
        return json == null ? null : CharacterDocument.fromJson(json);
      },
      saveLocal: (doc, row) async {
        final summary = (row['summary'] as String?)?.trim();
        await _characters.save(
          doc,
          summary: (summary != null && summary.isNotEmpty) ? summary : doc.name,
        );
      },
      deleteLocal: (id) => _characters.delete(id, recordTombstone: false),
    );
    pushed += charDelta.pushed;
    pulled += charDelta.pulled;
    deleted += charDelta.deleted;

    // 5. Campaigns (must sync before session_logs and campaign_notes for FK integrity).
    final campDelta = await _syncCollection<CampaignDocument>(
      userId: userId,
      table: 'campaigns',
      onConflict: 'user_id,id',
      localItems: await _campaigns.getAllDocuments(),
      tombstones: tombByTable['campaigns'] ?? const {},
      idOf: (c) => c.id,
      updatedAtOf: (c) => c.updatedAt.toUtc(),
      toRemote: (c) => {
        'user_id': userId,
        'id': c.id,
        'name': c.name,
        'status': c.status.name,
        'document_json': _toJsonMap(c.toJson()),
        'updated_at': c.updatedAt.toUtc().toIso8601String(),
        'deleted_at': null,
      },
      fromRemote: (row) {
        final json = _asMap(row['document_json']);
        return json == null ? null : CampaignDocument.fromJson(json);
      },
      saveLocal: (doc, _) => _campaigns.save(doc),
      deleteLocal: (id) => _campaigns.delete(id, recordTombstone: false),
    );
    pushed += campDelta.pushed;
    pulled += campDelta.pulled;
    deleted += campDelta.deleted;

    final liveCampaignIds = {
      for (final c in await _campaigns.getAllDocuments()) c.id,
    };

    // 6. Session logs (scoped to live parent campaigns).
    final sessionDelta = await _syncCollection<SessionLogDocument>(
      userId: userId,
      table: 'session_logs',
      onConflict: 'user_id,id',
      localItems: [
        for (final s in await _campaigns.getAllSessions())
          if (liveCampaignIds.contains(s.campaignId)) s,
      ],
      tombstones: tombByTable['session_logs'] ?? const {},
      idOf: (s) => s.id,
      updatedAtOf: (s) => s.updatedAt.toUtc(),
      toRemote: (s) => {
        'user_id': userId,
        'id': s.id,
        'campaign_id': s.campaignId,
        'session_number': s.number,
        'session_date': s.date.toUtc().toIso8601String(),
        'title': s.title,
        'document_json': _toJsonMap(s.toJson()),
        'updated_at': s.updatedAt.toUtc().toIso8601String(),
        'deleted_at': null,
      },
      fromRemote: (row) {
        final json = _asMap(row['document_json']);
        return json == null ? null : SessionLogDocument.fromJson(json);
      },
      canAcceptRemote: (row) => liveCampaignIds.contains(row['campaign_id']),
      saveLocal: (doc, _) => _campaigns.saveSession(doc),
      deleteLocal: (id) => _campaigns.deleteSession(id, recordTombstone: false),
    );
    pushed += sessionDelta.pushed;
    pulled += sessionDelta.pulled;
    deleted += sessionDelta.deleted;

    // 7. Campaign notes (scoped to live parent campaigns).
    final noteDelta = await _syncCollection<CampaignNoteDocument>(
      userId: userId,
      table: 'campaign_notes',
      onConflict: 'user_id,id',
      localItems: [
        for (final n in await _campaigns.getAllNotes())
          if (liveCampaignIds.contains(n.campaignId)) n,
      ],
      tombstones: tombByTable['campaign_notes'] ?? const {},
      idOf: (n) => n.id,
      updatedAtOf: (n) => n.updatedAt.toUtc(),
      toRemote: (n) => {
        'user_id': userId,
        'id': n.id,
        'campaign_id': n.campaignId,
        'kind': n.kind.name,
        'title': n.title,
        'document_json': _toJsonMap(n.toJson()),
        'updated_at': n.updatedAt.toUtc().toIso8601String(),
        'deleted_at': null,
      },
      fromRemote: (row) {
        final json = _asMap(row['document_json']);
        return json == null ? null : CampaignNoteDocument.fromJson(json);
      },
      canAcceptRemote: (row) => liveCampaignIds.contains(row['campaign_id']),
      saveLocal: (doc, _) => _campaigns.saveNote(doc),
      deleteLocal: (id) => _campaigns.deleteNote(id, recordTombstone: false),
    );
    pushed += noteDelta.pushed;
    pulled += noteDelta.pulled;
    deleted += noteDelta.deleted;

    // 8. Advisor threads.
    final advDelta = await _syncCollection<AdvisorThreadDocument>(
      userId: userId,
      table: 'advisor_threads',
      onConflict: 'user_id,id',
      localItems: await _advisors.getAllThreads(),
      tombstones: tombByTable['advisor_threads'] ?? const {},
      idOf: (t) => t.id,
      updatedAtOf: (t) => t.updatedAt.toUtc(),
      toRemote: (t) => {
        'user_id': userId,
        'id': t.id,
        'title': t.title,
        'character_id': t.characterId,
        'campaign_id': t.campaignId,
        'messages_json': _toJsonList([for (final m in t.messages) m.toJson()]),
        'total_input_tokens': t.totalInputTokens,
        'total_output_tokens': t.totalOutputTokens,
        'updated_at': t.updatedAt.toUtc().toIso8601String(),
        'deleted_at': null,
      },
      fromRemote: (row) => _advisorFromRemote(row),
      saveLocal: (doc, _) => _advisors.save(doc),
      deleteLocal: (id) => _advisors.delete(id, recordTombstone: false),
    );
    pushed += advDelta.pushed;
    pulled += advDelta.pulled;
    deleted += advDelta.deleted;

    // 9. Brom adventures.
    final adventureDelta = await _syncCollection<AdventureDocument>(
      userId: userId,
      table: 'adventures',
      onConflict: 'user_id,id',
      localItems: await _adventures.getAllDocuments(),
      tombstones: tombByTable['adventures'] ?? const {},
      idOf: (a) => a.id,
      updatedAtOf: (a) => a.updatedAt.toUtc(),
      toRemote: (a) => {
        'user_id': userId,
        'id': a.id,
        'mode': a.mode,
        'title': a.title,
        'character_id': a.characterId,
        'campaign_id': a.campaignId,
        'status': a.status.name,
        'document_json': _toJsonMap(a.toJson()),
        'updated_at': a.updatedAt.toUtc().toIso8601String(),
        'deleted_at': null,
      },
      fromRemote: (row) {
        final json = _asMap(row['document_json']);
        return json == null ? null : AdventureDocument.fromJson(json);
      },
      saveLocal: (doc, _) => _adventures.save(doc),
      deleteLocal: (id) => _adventures.delete(id, recordTombstone: false),
    );
    pushed += adventureDelta.pushed;
    pulled += adventureDelta.pulled;
    deleted += adventureDelta.deleted;

    // 10. Brom campaign/adventure long-term memories.
    final memoryDelta = await _syncCollection<MemoryEntry>(
      userId: userId,
      table: 'memory_entries',
      onConflict: 'user_id,id',
      localItems: await _memories.getAllEntries(),
      tombstones: tombByTable['memory_entries'] ?? const {},
      idOf: (m) => m.id,
      updatedAtOf: (m) => m.updatedAt.toUtc(),
      toRemote: (m) => {
        'user_id': userId,
        'id': m.id,
        'scope_id': m.scopeId,
        'kind': m.kind.name,
        'title': m.title,
        'body': m.body,
        'keywords': m.keywords,
        'session_index': m.sessionIndex,
        'edited_by_user': m.editedByUser,
        'updated_at': m.updatedAt.toUtc().toIso8601String(),
        'deleted_at': null,
      },
      fromRemote: _memoryFromRemote,
      saveLocal: (doc, _) => _memories.save(doc),
      deleteLocal: (id) => _memories.delete(id, recordTombstone: false),
    );
    pushed += memoryDelta.pushed;
    pulled += memoryDelta.pulled;
    deleted += memoryDelta.deleted;

    final now = DateTime.now().toUtc();
    await db.setSetting(lastSyncSettingKey, now.toIso8601String());

    return SyncReport(
      pushedCount: pushed,
      pulledCount: pulled,
      deletedCount: deleted,
      syncedAt: now,
    );
  }

  Future<({int pushed, int pulled})> _syncProfile(String userId) async {
    final localPrefs = <String, String>{};
    for (final key in _syncedPreferenceKeys) {
      final val = await db.getSetting(key);
      if (val != null) {
        localPrefs[key] = val;
      }
    }
    final localUpdatedRaw = await db.getSetting(_profileUpdatedSettingKey);
    final localUpdatedAt =
        (localUpdatedRaw == null ? null : DateTime.tryParse(localUpdatedRaw))
            ?.toUtc() ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

    final remote = await backend.fetchProfile(userId);
    if (remote == null) {
      if (localPrefs.isEmpty) return (pushed: 0, pulled: 0);
      final pushAt = localUpdatedAt.millisecondsSinceEpoch > 0
          ? localUpdatedAt
          : DateTime.now().toUtc();
      await backend.upsertProfile({
        'id': userId,
        'preferences': localPrefs,
        'updated_at': pushAt.toIso8601String(),
      });
      await db.setSetting(_profileUpdatedSettingKey, pushAt.toIso8601String());
      return (pushed: 1, pulled: 0);
    }

    final remoteUpdatedAt =
        _parseDate(remote['updated_at']) ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    if (remoteUpdatedAt.isAfter(localUpdatedAt)) {
      final remotePrefs = _asMap(remote['preferences']) ?? const {};
      for (final key in _syncedPreferenceKeys) {
        final v = remotePrefs[key];
        if (v is String) {
          await db.setSetting(key, v);
        }
      }
      await db.setSetting(
        _profileUpdatedSettingKey,
        remoteUpdatedAt.toIso8601String(),
      );
      return (pushed: 0, pulled: 1);
    }

    if (localUpdatedAt.isAfter(remoteUpdatedAt) && localPrefs.isNotEmpty) {
      await backend.upsertProfile({
        'id': userId,
        'preferences': localPrefs,
        'updated_at': localUpdatedAt.toIso8601String(),
      });
      return (pushed: 1, pulled: 0);
    }
    return (pushed: 0, pulled: 0);
  }

  Future<({int pushed, int pulled, int deleted})> _syncContentPacks(
    String userId,
    Map<String, DateTime> tombstones,
  ) async {
    var pushed = 0;
    var pulled = 0;
    var deleted = 0;

    final remoteRows = await backend.fetchTable('user_content_packs', userId);
    final remoteById = {
      for (final r in remoteRows)
        if (r['id'] is String) r['id']! as String: r,
    };

    final localPacks = (await _content.getAllPacks())
        .where((p) => !p.isBuiltIn)
        .toList();
    final localById = {for (final p in localPacks) p.id: p};
    final toPush = <Map<String, dynamic>>[];

    for (final pack in localPacks) {
      final doc = await _content.getPackDocument(pack.id);
      if (doc == null) continue;
      if (pack.isMyContent) {
        final recordedUpdatedAt = await _content.getPackUpdatedAt(pack.id);
        final hasContent = doc.spells.isNotEmpty || doc.items.isNotEmpty;
        if (!hasContent &&
            pack.enabled &&
            recordedUpdatedAt == null &&
            !remoteById.containsKey(pack.id)) {
          continue;
        }
      }

      final localUpdatedAt = await _content.ensurePackUpdatedAt(pack.id);
      final remote = remoteById[pack.id];
      final localTombAt = tombstones[pack.id];

      if (localTombAt != null && !localUpdatedAt.isAfter(localTombAt)) {
        continue;
      }

      if (remote == null) {
        toPush.add(_packToRemote(userId, pack, doc, localUpdatedAt));
        continue;
      }

      final remoteUpdatedAt =
          _parseDate(remote['updated_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
      final remoteDeletedAt = _parseDate(remote['deleted_at']);

      if (remoteDeletedAt != null && !localUpdatedAt.isAfter(remoteDeletedAt)) {
        if (!pack.isMyContent) {
          await _content.deleteImportedPack(pack.id, recordTombstone: false);
          deleted++;
        }
      } else if (remoteDeletedAt == null &&
          remoteUpdatedAt.isAfter(localUpdatedAt)) {
        await _applyRemotePack(remote, remoteUpdatedAt);
        pulled++;
      } else if (localUpdatedAt.isAfter(remoteUpdatedAt) ||
          (remoteDeletedAt != null &&
              localUpdatedAt.isAfter(remoteDeletedAt))) {
        toPush.add(_packToRemote(userId, pack, doc, localUpdatedAt));
      }
    }

    for (final entry in tombstones.entries) {
      final id = entry.key;
      if (localById.containsKey(id)) continue;
      final remote = remoteById[id];
      if (remote == null) {
        await db.clearTombstone('user_content_packs', id);
        continue;
      }
      final remoteUpdatedAt =
          _parseDate(remote['updated_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
      final remoteDeletedAt = _parseDate(remote['deleted_at']);
      if (remoteDeletedAt == null && entry.value.isAfter(remoteUpdatedAt)) {
        final tombstoneRow = Map<String, dynamic>.from(remote)
          ..['user_id'] = userId
          ..['deleted_at'] = entry.value.toUtc().toIso8601String()
          ..['updated_at'] = entry.value.toUtc().toIso8601String();
        toPush.add(tombstoneRow);
      } else if (remoteDeletedAt != null) {
        await db.clearTombstone('user_content_packs', id);
      }
    }

    for (final entry in remoteById.entries) {
      final id = entry.key;
      final remote = entry.value;
      if (localById.containsKey(id)) continue;
      final remoteDeletedAt = _parseDate(remote['deleted_at']);
      if (remoteDeletedAt != null) continue;
      final remoteUpdatedAt =
          _parseDate(remote['updated_at']) ?? DateTime.now().toUtc();
      final tombAt = tombstones[id];
      if (tombAt != null && !remoteUpdatedAt.isAfter(tombAt)) continue;
      await _applyRemotePack(remote, remoteUpdatedAt);
      await db.clearTombstone('user_content_packs', id);
      pulled++;
    }

    if (toPush.isNotEmpty) {
      await backend.upsertRows(
        'user_content_packs',
        toPush,
        onConflict: 'user_id,id',
      );
      pushed += toPush.length;
      for (final row in toPush) {
        if (row['deleted_at'] != null && row['id'] is String) {
          await db.clearTombstone('user_content_packs', row['id']! as String);
        }
      }
    }

    return (pushed: pushed, pulled: pulled, deleted: deleted);
  }

  Map<String, dynamic> _packToRemote(
    String userId,
    ContentPackInfo pack,
    ContentPackDocument doc,
    DateTime updatedAt,
  ) {
    return {
      'user_id': userId,
      'id': pack.id,
      'name': pack.name,
      'version': pack.version,
      'rules_version': pack.rulesVersion,
      'catalog_id': pack.catalogId,
      'enabled': pack.enabled,
      'is_my_content': pack.isMyContent,
      'manifest_json': _toJsonMap(doc.manifest.toJson()),
      'entries_json': {
        'spells': _toJsonList([for (final s in doc.spells) s.toJson()]),
        'items': _toJsonList([for (final i in doc.items) i.toJson()]),
      },
      'updated_at': updatedAt.toUtc().toIso8601String(),
      'deleted_at': null,
    };
  }

  Future<void> _applyRemotePack(
    Map<String, dynamic> row,
    DateTime remoteUpdatedAt,
  ) async {
    final manifestMap = _asMap(row['manifest_json']);
    if (manifestMap == null) return;
    final entriesMap = _asMap(row['entries_json']) ?? const {};
    final manifest = ContentPackManifest.fromJson(manifestMap);
    final doc = ContentPackDocument(
      manifest: manifest,
      spells: [
        for (final s in (entriesMap['spells'] as List<Object?>? ?? const []))
          if (_asMap(s) != null) SpellEntry.fromJson(_asMap(s)!),
      ],
      items: [
        for (final i in (entriesMap['items'] as List<Object?>? ?? const []))
          if (_asMap(i) != null) ItemEntry.fromJson(_asMap(i)!),
      ],
    );
    final enabled = (row['enabled'] as bool?) ?? true;
    final isMyContent =
        (row['is_my_content'] as bool?) ??
        (manifest.id == ContentRepository.myContentPackId);
    if (isMyContent) {
      await _content.replaceMyContentFromSync(
        doc: doc,
        enabled: enabled,
        updatedAt: remoteUpdatedAt,
      );
      return;
    }

    await _content.importPackJson(
      jsonEncode(doc.toJson()),
      overwriteExisting: true,
    );
    await _content.setPackEnabled(manifest.id, enabled, markUpdated: false);
    await _content.setPackUpdatedAt(manifest.id, remoteUpdatedAt);
  }

  Future<({int pushed, int pulled, int deleted})> _syncFavorites(
    String userId,
    Map<String, DateTime> tombstones,
  ) async {
    var pushed = 0;
    var pulled = 0;
    var deleted = 0;

    final remoteRows = await backend.fetchTable('user_favorites', userId);
    final remoteById = {
      for (final r in remoteRows)
        if (r['entry_id'] is String) r['entry_id']! as String: r,
    };

    final localFavs = await _content.getFavoritesWithTimestamps();
    final localById = {for (final f in localFavs) f.entryId: f};
    final toPush = <Map<String, dynamic>>[];

    for (final fav in localFavs) {
      final id = fav.entryId;
      final localTime = fav.createdAt.toUtc();
      final remote = remoteById[id];
      if (remote == null) {
        toPush.add({
          'user_id': userId,
          'entry_id': id,
          'created_at': localTime.toIso8601String(),
          'updated_at': localTime.toIso8601String(),
          'deleted_at': null,
        });
        continue;
      }

      final remoteDeletedAt = _parseDate(remote['deleted_at']);
      if (remoteDeletedAt != null && !localTime.isAfter(remoteDeletedAt)) {
        await _content.deleteFavoriteForSync(id);
        deleted++;
      } else if (remoteDeletedAt != null &&
          localTime.isAfter(remoteDeletedAt)) {
        toPush.add({
          'user_id': userId,
          'entry_id': id,
          'created_at': localTime.toIso8601String(),
          'updated_at': localTime.toIso8601String(),
          'deleted_at': null,
        });
      }
    }

    for (final entry in tombstones.entries) {
      final id = entry.key;
      if (localById.containsKey(id)) continue;
      final remote = remoteById[id];
      if (remote == null) {
        await db.clearTombstone('user_favorites', id);
        continue;
      }
      final remoteUpdatedAt =
          _parseDate(remote['updated_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
      final remoteDeletedAt = _parseDate(remote['deleted_at']);
      if (remoteDeletedAt == null && entry.value.isAfter(remoteUpdatedAt)) {
        toPush.add({
          'user_id': userId,
          'entry_id': id,
          'created_at': remote['created_at'] ?? entry.value.toIso8601String(),
          'updated_at': entry.value.toUtc().toIso8601String(),
          'deleted_at': entry.value.toUtc().toIso8601String(),
        });
      } else if (remoteDeletedAt != null) {
        await db.clearTombstone('user_favorites', id);
      }
    }

    for (final entry in remoteById.entries) {
      final id = entry.key;
      final remote = entry.value;
      if (localById.containsKey(id)) continue;
      final remoteDeletedAt = _parseDate(remote['deleted_at']);
      if (remoteDeletedAt != null) continue;
      final remoteUpdatedAt =
          _parseDate(remote['updated_at']) ?? DateTime.now().toUtc();
      final tombAt = tombstones[id];
      if (tombAt != null && !remoteUpdatedAt.isAfter(tombAt)) continue;
      final createdAt = _parseDate(remote['created_at']) ?? remoteUpdatedAt;
      await _content.upsertFavoriteForSync(id, createdAt);
      pulled++;
    }

    if (toPush.isNotEmpty) {
      await backend.upsertRows(
        'user_favorites',
        toPush,
        onConflict: 'user_id,entry_id',
      );
      pushed += toPush.length;
      for (final row in toPush) {
        if (row['deleted_at'] != null && row['entry_id'] is String) {
          await db.clearTombstone('user_favorites', row['entry_id']! as String);
        }
      }
    }

    return (pushed: pushed, pulled: pulled, deleted: deleted);
  }

  Future<({int pushed, int pulled, int deleted})> _syncCollection<T>({
    required String userId,
    required String table,
    required String onConflict,
    required List<T> localItems,
    required Map<String, DateTime> tombstones,
    required String Function(T item) idOf,
    required DateTime Function(T item) updatedAtOf,
    required Map<String, dynamic> Function(T item) toRemote,
    required T? Function(Map<String, dynamic> row) fromRemote,
    required Future<void> Function(T item, Map<String, dynamic> remoteRow)
    saveLocal,
    required Future<void> Function(String id) deleteLocal,
    bool Function(Map<String, dynamic> row)? canAcceptRemote,
  }) async {
    var pushed = 0;
    var pulled = 0;
    var deleted = 0;

    final remoteRows = await backend.fetchTable(table, userId);
    final remoteById = {
      for (final r in remoteRows)
        if (r['id'] is String) r['id']! as String: r,
    };

    final localById = {for (final item in localItems) idOf(item): item};
    final toPush = <Map<String, dynamic>>[];

    for (final item in localItems) {
      final id = idOf(item);
      final localTime = updatedAtOf(item).toUtc();
      final remote = remoteById[id];
      if (remote == null) {
        toPush.add(toRemote(item));
        continue;
      }

      final remoteUpdatedAt =
          _parseDate(remote['updated_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
      final remoteDeletedAt = _parseDate(remote['deleted_at']);

      if (remoteDeletedAt != null && !localTime.isAfter(remoteDeletedAt)) {
        await deleteLocal(id);
        deleted++;
      } else if (remoteDeletedAt != null &&
          localTime.isAfter(remoteDeletedAt)) {
        toPush.add(toRemote(item));
      } else if (remoteDeletedAt == null &&
          remoteUpdatedAt.isAfter(localTime)) {
        if (canAcceptRemote == null || canAcceptRemote(remote)) {
          final parsed = fromRemote(remote);
          if (parsed != null) {
            await saveLocal(parsed, remote);
            pulled++;
          }
        }
      } else if (localTime.isAfter(remoteUpdatedAt)) {
        toPush.add(toRemote(item));
      }
    }

    for (final entry in tombstones.entries) {
      final id = entry.key;
      if (localById.containsKey(id)) continue;
      final remote = remoteById[id];
      if (remote == null) {
        await db.clearTombstone(table, id);
        continue;
      }
      final remoteUpdatedAt =
          _parseDate(remote['updated_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
      final remoteDeletedAt = _parseDate(remote['deleted_at']);
      if (remoteDeletedAt == null && entry.value.isAfter(remoteUpdatedAt)) {
        final tombstoneRow = Map<String, dynamic>.from(remote)
          ..['user_id'] = userId
          ..['deleted_at'] = entry.value.toUtc().toIso8601String()
          ..['updated_at'] = entry.value.toUtc().toIso8601String();
        toPush.add(tombstoneRow);
      } else if (remoteDeletedAt != null) {
        await db.clearTombstone(table, id);
      }
    }

    for (final entry in remoteById.entries) {
      final id = entry.key;
      final remote = entry.value;
      if (localById.containsKey(id)) continue;
      final remoteDeletedAt = _parseDate(remote['deleted_at']);
      if (remoteDeletedAt != null) continue;
      if (canAcceptRemote != null && !canAcceptRemote(remote)) continue;

      final remoteUpdatedAt =
          _parseDate(remote['updated_at']) ?? DateTime.now().toUtc();
      final tombAt = tombstones[id];
      if (tombAt != null && !remoteUpdatedAt.isAfter(tombAt)) continue;

      final parsed = fromRemote(remote);
      if (parsed == null) continue;
      await saveLocal(parsed, remote);
      await db.clearTombstone(table, id);
      pulled++;
    }

    if (toPush.isNotEmpty) {
      await backend.upsertRows(table, toPush, onConflict: onConflict);
      pushed += toPush.length;
      for (final row in toPush) {
        if (row['deleted_at'] != null && row['id'] is String) {
          await db.clearTombstone(table, row['id']! as String);
        }
      }
    }

    return (pushed: pushed, pulled: pulled, deleted: deleted);
  }

  static AdvisorThreadDocument? _advisorFromRemote(Map<String, dynamic> row) {
    final id = row['id'];
    final title = row['title'];
    if (id is! String || title is! String) return null;
    final rawMsgs = row['messages_json'];
    final messages = <AdvisorTurnRecord>[
      if (rawMsgs is List<Object?>)
        for (final m in rawMsgs)
          if (_asMap(m) != null) AdvisorTurnRecord.fromJson(_asMap(m)!),
    ];
    return AdvisorThreadDocument(
      id: id,
      title: title,
      characterId: row['character_id'] as String?,
      campaignId: row['campaign_id'] as String?,
      messages: messages,
      totalInputTokens: (row['total_input_tokens'] as int?) ?? 0,
      totalOutputTokens: (row['total_output_tokens'] as int?) ?? 0,
      updatedAt: _parseDate(row['updated_at']) ?? DateTime.now().toUtc(),
    );
  }

  static MemoryEntry? _memoryFromRemote(Map<String, dynamic> row) {
    final id = row['id'];
    final scopeId = row['scope_id'];
    final kindRaw = row['kind'];
    final title = row['title'];
    final body = row['body'];
    if (id is! String ||
        scopeId is! String ||
        kindRaw is! String ||
        title is! String ||
        body is! String) {
      return null;
    }
    final kind = MemoryEntryKind.values.firstWhere(
      (k) => k.name == kindRaw,
      orElse: () => MemoryEntryKind.fact,
    );
    final rawKeywords = row['keywords'];
    final keywords = <String>[
      if (rawKeywords is List<Object?>)
        for (final k in rawKeywords)
          if (k is String) k,
    ];
    return MemoryEntry(
      id: id,
      scopeId: scopeId,
      kind: kind,
      title: title,
      body: body,
      keywords: keywords,
      sessionIndex: (row['session_index'] as int?) ?? 1,
      editedByUser: (row['edited_by_user'] as bool?) ?? false,
      updatedAt: _parseDate(row['updated_at']) ?? DateTime.now().toUtc(),
    );
  }

  static Map<String, dynamic> _toJsonMap(Map<String, dynamic> raw) {
    return Map<String, dynamic>.from(
      jsonDecode(jsonEncode(raw)) as Map<String, Object?>,
    );
  }

  static List<dynamic> _toJsonList(List<dynamic> raw) {
    return List<dynamic>.from(jsonDecode(jsonEncode(raw)) as List<Object?>);
  }

  static Map<String, dynamic>? _asMap(Object? raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return null;
  }

  static DateTime? _parseDate(Object? raw) {
    if (raw is DateTime) return raw.toUtc();
    if (raw is String && raw.isNotEmpty) return DateTime.tryParse(raw)?.toUtc();
    return null;
  }
}

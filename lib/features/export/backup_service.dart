import 'dart:convert';

import 'package:brom/data/brom/adventure_repository.dart';
import 'package:brom/data/brom/memory_repository.dart';
import 'package:brom/data/campaigns/campaign_repository.dart';
import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/data/content/content_repository.dart';
import 'package:brom/data/db/app_database.dart';
import 'package:brom/features/export/character_json_service.dart';
import 'package:brom_ai/brom_ai.dart';
import 'package:content_model/content_model.dart';
import 'package:drift/drift.dart';

const String backupFormat = 'brom.backup';
const int currentBackupSchemaVersion = 1;
const String lastBackupSettingKey = 'last_backup_at';
const String backupReminderDismissedSettingKey = 'backup_reminder_dismissed_at';

enum BackupRestoreMode { mergeByUuid, replaceAll }

class BackupPackPayload {
  const BackupPackPayload({
    required this.manifest,
    required this.enabled,
    required this.spells,
    required this.items,
  });

  final ContentPackManifest manifest;
  final bool enabled;
  final List<SpellEntry> spells;
  final List<ItemEntry> items;

  Map<String, dynamic> toJson() => {
    ...manifest.toJson(),
    'enabled': enabled,
    'entries': {
      'spells': spells.map((s) => s.toJson()).toList(),
      'items': items.map((i) => i.toJson()).toList(),
    },
  };
}

class BackupCampaignPayload {
  const BackupCampaignPayload({
    required this.campaign,
    required this.sessions,
    required this.notes,
  });

  final CampaignDocument campaign;
  final List<SessionLogDocument> sessions;
  final List<CampaignNoteDocument> notes;

  Map<String, dynamic> toJson() => {
    'campaign': campaign.toJson(),
    'sessionLogs': sessions.map((s) => s.toJson()).toList(),
    'notes': notes.map((n) => n.toJson()).toList(),
  };
}

class BackupDocument {
  const BackupDocument({
    required this.schemaVersion,
    required this.exportedAt,
    required this.appVersion,
    required this.importedPacks,
    required this.mySpells,
    required this.myItems,
    required this.favorites,
    required this.characters,
    this.campaigns = const [],
    this.adventures = const [],
    this.memories = const [],
    required this.preferences,
  });

  final int schemaVersion;
  final DateTime exportedAt;
  final String appVersion;
  final List<BackupPackPayload> importedPacks;
  final List<SpellEntry> mySpells;
  final List<ItemEntry> myItems;
  final List<String> favorites;
  final List<CharacterDocument> characters;
  final List<BackupCampaignPayload> campaigns;
  final List<AdventureDocument> adventures;
  final List<MemoryEntry> memories;
  final Map<String, String> preferences;
}

class BackupParseResult {
  const BackupParseResult.valid(this.document) : errors = const [];
  const BackupParseResult.invalid(this.errors) : document = null;

  final BackupDocument? document;
  final List<String> errors;

  bool get isValid => document != null && errors.isEmpty;
}

class BackupRestoreReport {
  const BackupRestoreReport({
    required this.charactersAdded,
    required this.charactersUpdated,
    required this.charactersSkipped,
    required this.packsImported,
    required this.customEntriesImported,
  });

  final int charactersAdded;
  final int charactersUpdated;
  final int charactersSkipped;
  final int packsImported;
  final int customEntriesImported;
}

/// Full offline backup and restore service (`RF-EXP-006`, `RF-EXP-007`).
///
/// Security invariant (`RNF-SEG-002`): intentionally has no reference to
/// `SecureKeyStore`; API keys are never exported or backed up.
class BackupService {
  BackupService(
    this._db,
    this._contentRepo,
    this._characterRepo, [
    CampaignRepository? campaignRepo,
    AdventureRepository? adventureRepo,
    MemoryRepository? memoryRepo,
  ]) : _campaignRepo = campaignRepo ?? CampaignRepository(_db),
       _adventureRepo = adventureRepo ?? AdventureRepository(_db),
       _memoryRepo = memoryRepo ?? MemoryRepository(_db);

  final AppDatabase _db;
  final ContentRepository _contentRepo;
  final CharacterRepository _characterRepo;
  final CampaignRepository _campaignRepo;
  final AdventureRepository _adventureRepo;
  final MemoryRepository _memoryRepo;

  Future<String> exportBackupJson({DateTime? now}) async {
    final timestamp = now ?? DateTime.now();
    final packs = await _contentRepo.getAllPacks();

    final importedPacksJson = <Map<String, dynamic>>[];
    for (final pack in packs) {
      if (pack.isBuiltIn || pack.isMyContent) continue;
      final row = await (_db.select(
        _db.contentPacks,
      )..where((p) => p.id.equals(pack.id))).getSingleOrNull();
      final manifest = row != null
          ? ContentPackManifest.fromJson(
              Map<String, dynamic>.from(
                jsonDecode(row.manifestJson) as Map<String, Object?>,
              ),
            )
          : ContentPackManifest(
              id: pack.id,
              name: pack.name,
              version: pack.version,
              rulesVersion: pack.rulesVersion,
              catalogId: pack.catalogId,
            );
      final spells = await _contentRepo.getPackSpells(pack.id);
      final items = await _contentRepo.getPackItems(pack.id);
      importedPacksJson.add(
        BackupPackPayload(
          manifest: manifest,
          enabled: pack.enabled,
          spells: spells,
          items: items,
        ).toJson(),
      );
    }

    final mySpells = await _contentRepo.getPackSpells(
      ContentRepository.myContentPackId,
    );
    final myItems = await _contentRepo.getPackItems(
      ContentRepository.myContentPackId,
    );
    final favorites = await _contentRepo.getFavoriteIds();
    final characters = await _characterRepo.getAllDocuments();
    final campaigns = await _campaignRepo.getAllDocuments();
    final adventures = await _adventureRepo.getAllDocuments();
    final memories = await _memoryRepo.getAllEntries();
    final campaignsPayload = <Map<String, dynamic>>[];
    for (final c in campaigns) {
      final sessions = await _campaignRepo.getSessions(c.id);
      final notes = await _campaignRepo.getNotes(c.id);
      campaignsPayload.add(
        BackupCampaignPayload(
          campaign: c,
          sessions: sessions,
          notes: notes,
        ).toJson(),
      );
    }

    final themeMode = await _db.getSetting('theme_mode');
    final unitSystem = await _db.getSetting('unit_system');
    final onboardingCompleted = await _db.getSetting('onboarding_completed');
    final preferences = <String, String>{
      'theme_mode': ?themeMode,
      'unit_system': ?unitSystem,
      'onboarding_completed': ?onboardingCompleted,
    };

    final payload = <String, dynamic>{
      'format': backupFormat,
      'schemaVersion': currentBackupSchemaVersion,
      'exportedAt': timestamp.toIso8601String(),
      'appVersion': bromAppVersion,
      'data': {
        'importedPacks': importedPacksJson,
        'myContent': {
          'spells': mySpells.map((s) => s.toJson()).toList(),
          'items': myItems.map((i) => i.toJson()).toList(),
        },
        'favorites': favorites,
        'characters': characters
            .map(
              (c) => c
                  .copyWith(schemaVersion: currentCharacterSchemaVersion)
                  .toJson(),
            )
            .toList(),
        'campaigns': campaignsPayload,
        'adventures': adventures.map((a) => a.toJson()).toList(),
        'memories': memories.map((m) => m.toJson()).toList(),
        'preferences': preferences,
      },
    };

    await _db.setSetting(lastBackupSettingKey, timestamp.toIso8601String());
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  static BackupParseResult parseBackupJson(String rawJson) {
    final Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } on FormatException catch (e) {
      return BackupParseResult.invalid(['JSON inválido: ${e.message}']);
    }
    if (decoded is! Map<String, Object?>) {
      return const BackupParseResult.invalid(['Raiz: esperado objeto JSON.']);
    }
    if (decoded['format'] != backupFormat) {
      return const BackupParseResult.invalid([
        'Formato inválido: esperado "$backupFormat".',
      ]);
    }
    final schemaVersion = decoded['schemaVersion'];
    if (schemaVersion is! int || schemaVersion < 1) {
      return const BackupParseResult.invalid([
        'schemaVersion inválido no arquivo de backup.',
      ]);
    }
    if (schemaVersion > currentBackupSchemaVersion) {
      return BackupParseResult.invalid([
        'Backup criado em uma versão mais nova do Brom (schema $schemaVersion).',
      ]);
    }

    final rawData = decoded['data'];
    if (rawData is! Map<String, Object?>) {
      return const BackupParseResult.invalid([
        'Campo "data" ausente ou inválido.',
      ]);
    }

    final exportedAt =
        DateTime.tryParse((decoded['exportedAt'] as String?) ?? '') ??
        DateTime.now();
    final appVersion = (decoded['appVersion'] as String?) ?? '0.4.0';

    final importedPacks = <BackupPackPayload>[];
    final rawPacks = rawData['importedPacks'];
    if (rawPacks is List<Object?>) {
      for (final p in rawPacks) {
        if (p is! Map<String, Object?>) continue;
        try {
          final manifest = ContentPackManifest.fromJson(
            Map<String, dynamic>.from(p),
          );
          final enabled = (p['enabled'] as bool?) ?? true;
          final entries = p['entries'];
          final spells = <SpellEntry>[];
          final items = <ItemEntry>[];
          if (entries is Map<String, Object?>) {
            if (entries['spells'] is List<Object?>) {
              for (final s in entries['spells'] as List<Object?>) {
                if (s is Map<String, Object?>) {
                  spells.add(
                    SpellEntry.fromJson(Map<String, dynamic>.from(s))
                        .copyWith(source: manifest.id),
                  );
                }
              }
            }
            if (entries['items'] is List<Object?>) {
              for (final i in entries['items'] as List<Object?>) {
                if (i is Map<String, Object?>) {
                  items.add(
                    ItemEntry.fromJson(Map<String, dynamic>.from(i))
                        .copyWith(source: manifest.id),
                  );
                }
              }
            }
          }
          importedPacks.add(
            BackupPackPayload(
              manifest: manifest,
              enabled: enabled,
              spells: spells,
              items: items,
            ),
          );
        } on Object catch (e) {
          return BackupParseResult.invalid([
            'Erro ao ler pacote no backup: $e',
          ]);
        }
      }
    }

    final mySpells = <SpellEntry>[];
    final myItems = <ItemEntry>[];
    final rawMyContent = rawData['myContent'];
    if (rawMyContent is Map<String, Object?>) {
      if (rawMyContent['spells'] is List<Object?>) {
        for (final s in rawMyContent['spells'] as List<Object?>) {
          if (s is Map<String, Object?>) {
            mySpells.add(
              SpellEntry.fromJson(Map<String, dynamic>.from(s)).copyWith(
                source: ContentRepository.myContentPackId,
                isCustom: true,
              ),
            );
          }
        }
      }
      if (rawMyContent['items'] is List<Object?>) {
        for (final i in rawMyContent['items'] as List<Object?>) {
          if (i is Map<String, Object?>) {
            myItems.add(
              ItemEntry.fromJson(Map<String, dynamic>.from(i)).copyWith(
                source: ContentRepository.myContentPackId,
                isCustom: true,
              ),
            );
          }
        }
      }
    }

    final favorites = <String>[
      if (rawData['favorites'] is List<Object?>)
        for (final f in rawData['favorites'] as List<Object?>)
          if (f is String && f.isNotEmpty) f,
    ];

    final characters = <CharacterDocument>[];
    if (rawData['characters'] is List<Object?>) {
      for (final c in rawData['characters'] as List<Object?>) {
        if (c is! Map<String, Object?>) continue;
        try {
          final charMap = Map<String, dynamic>.from(c);
          final charSchema = (charMap['schemaVersion'] as int?) ?? 1;
          final migrated = CharacterSchemaMigrator.migrate(charMap, charSchema);
          characters.add(CharacterDocument.fromJson(migrated));
        } on Object catch (e) {
          return BackupParseResult.invalid([
            'Erro ao ler personagem no backup: $e',
          ]);
        }
      }
    }

    final campaigns = <BackupCampaignPayload>[];
    if (rawData['campaigns'] is List<Object?>) {
      for (final item in rawData['campaigns'] as List<Object?>) {
        if (item is! Map<String, Object?>) continue;
        final rawCamp = item['campaign'];
        if (rawCamp is! Map<String, Object?>) continue;
        try {
          final campDoc = CampaignDocument.fromJson(
            Map<String, dynamic>.from(rawCamp),
          );
          final sessions = <SessionLogDocument>[
            if (item['sessionLogs'] is List<Object?>)
              for (final s in item['sessionLogs'] as List<Object?>)
                if (s is Map<String, Object?>)
                  SessionLogDocument.fromJson(Map<String, dynamic>.from(s)),
          ];
          final notes = <CampaignNoteDocument>[
            if (item['notes'] is List<Object?>)
              for (final n in item['notes'] as List<Object?>)
                if (n is Map<String, Object?>)
                  CampaignNoteDocument.fromJson(Map<String, dynamic>.from(n)),
          ];
          campaigns.add(
            BackupCampaignPayload(
              campaign: campDoc,
              sessions: sessions,
              notes: notes,
            ),
          );
        } on Object catch (e) {
          return BackupParseResult.invalid([
            'Erro ao ler campanha no backup: $e',
          ]);
        }
      }
    }

    final adventures = <AdventureDocument>[];
    if (rawData['adventures'] is List<Object?>) {
      for (final a in rawData['adventures'] as List<Object?>) {
        if (a is! Map<String, Object?>) continue;
        try {
          adventures.add(
            AdventureDocument.fromJson(Map<String, dynamic>.from(a)),
          );
        } on Object catch (e) {
          return BackupParseResult.invalid([
            'Erro ao ler aventura do Brom no backup: $e',
          ]);
        }
      }
    }

    final memories = <MemoryEntry>[];
    if (rawData['memories'] is List<Object?>) {
      for (final m in rawData['memories'] as List<Object?>) {
        if (m is! Map<String, Object?>) continue;
        try {
          memories.add(MemoryEntry.fromJson(Map<String, dynamic>.from(m)));
        } on Object catch (e) {
          return BackupParseResult.invalid([
            'Erro ao ler memória do Brom no backup: $e',
          ]);
        }
      }
    }

    final preferences = <String, String>{};
    if (rawData['preferences'] is Map<String, Object?>) {
      for (final entry
          in (rawData['preferences'] as Map<String, Object?>).entries) {
        if (entry.value is String) {
          preferences[entry.key] = entry.value as String;
        }
      }
    }

    return BackupParseResult.valid(
      BackupDocument(
        schemaVersion: schemaVersion,
        exportedAt: exportedAt,
        appVersion: appVersion,
        importedPacks: importedPacks,
        mySpells: mySpells,
        myItems: myItems,
        favorites: favorites,
        characters: characters,
        campaigns: campaigns,
        adventures: adventures,
        memories: memories,
        preferences: preferences,
      ),
    );
  }

  Future<BackupRestoreReport> restoreBackup(
    BackupDocument backup, {
    required BackupRestoreMode mode,
  }) async {
    await _contentRepo.ensureSeeded();

    var charsAdded = 0;
    var charsUpdated = 0;
    var charsSkipped = 0;
    var packsImported = 0;
    var customEntriesImported = 0;

    await _db.transaction(() async {
      if (mode == BackupRestoreMode.replaceAll) {
        final existingPacks = await _contentRepo.getAllPacks();
        for (final p in existingPacks) {
          if (!p.isBuiltIn && !p.isMyContent) {
            await (_db.delete(
              _db.contentEntries,
            )..where((e) => e.packId.equals(p.id))).go();
            await (_db.delete(
              _db.contentPacks,
            )..where((t) => t.id.equals(p.id))).go();
          }
        }
        await (_db.delete(
              _db.contentEntries,
            )..where((e) => e.packId.equals(ContentRepository.myContentPackId)))
            .go();
        await _db.delete(_db.favorites).go();
        await _db.delete(_db.characters).go();
        await _db.delete(_db.campaignNotes).go();
        await _db.delete(_db.sessionLogs).go();
        await _db.delete(_db.campaignCharacters).go();
        await _db.delete(_db.campaigns).go();
        await _db.delete(_db.adventures).go();
        await _db.delete(_db.memoryEntries).go();
      }

      for (final pack in backup.importedPacks) {
        final existingPack = await (_db.select(
          _db.contentPacks,
        )..where((t) => t.id.equals(pack.manifest.id))).getSingleOrNull();
        if (existingPack == null || mode == BackupRestoreMode.replaceAll) {
          final rawPackJson = jsonEncode(
            ContentPackDocument(
              manifest: pack.manifest,
              spells: pack.spells,
              items: pack.items,
            ).toJson(),
          );
          await _contentRepo.importPackJson(
            rawPackJson,
            overwriteExisting: true,
          );
          await _contentRepo.setPackEnabled(pack.manifest.id, pack.enabled);
          packsImported++;
        }
      }

      final existingMySpellIds = (await _contentRepo.getPackSpells(
        ContentRepository.myContentPackId,
      )).map((s) => s.id).toSet();
      for (final sp in backup.mySpells) {
        if (!existingMySpellIds.contains(sp.id)) {
          await _contentRepo.saveCustomSpell(sp);
          existingMySpellIds.add(sp.id);
          customEntriesImported++;
        }
      }

      final existingMyItemIds = (await _contentRepo.getPackItems(
        ContentRepository.myContentPackId,
      )).map((i) => i.id).toSet();
      for (final item in backup.myItems) {
        if (!existingMyItemIds.contains(item.id)) {
          await _contentRepo.saveCustomItem(item);
          existingMyItemIds.add(item.id);
          customEntriesImported++;
        }
      }

      final existingFavs = (await _contentRepo.getFavoriteIds()).toSet();
      for (final favId in backup.favorites) {
        if (!existingFavs.contains(favId)) {
          await _db
              .into(_db.favorites)
              .insert(
                FavoritesCompanion.insert(
                  entryId: favId,
                  createdAt: DateTime.now(),
                ),
                mode: InsertMode.insertOrIgnore,
              );
        }
      }

      // Build current content index inside transaction for character summaries.
      final activeIndex = await _buildContentIndexFromDb();

      for (final incoming in backup.characters) {
        final existing = await _characterRepo.getById(incoming.id);
        if (existing == null) {
          await _characterRepo.save(
            incoming,
            summary: buildCharacterSummary(incoming, activeIndex),
          );
          charsAdded++;
        } else if (mode == BackupRestoreMode.replaceAll ||
            incoming.updatedAt.isAfter(existing.updatedAt)) {
          await _characterRepo.save(
            incoming,
            summary: buildCharacterSummary(incoming, activeIndex),
          );
          charsUpdated++;
        } else {
          charsSkipped++;
        }
      }

      for (final payload in backup.campaigns) {
        final existing = await _campaignRepo.getById(payload.campaign.id);
        if (existing == null ||
            mode == BackupRestoreMode.replaceAll ||
            payload.campaign.updatedAt.isAfter(existing.updatedAt)) {
          await _campaignRepo.save(payload.campaign);
        }
        final existingSessions = {
          for (final s in await _campaignRepo.getSessions(payload.campaign.id))
            s.id: s,
        };
        for (final s in payload.sessions) {
          final cur = existingSessions[s.id];
          if (cur == null ||
              mode == BackupRestoreMode.replaceAll ||
              s.updatedAt.isAfter(cur.updatedAt)) {
            await _campaignRepo.saveSession(s);
          }
        }
        final existingNotes = {
          for (final n in await _campaignRepo.getNotes(payload.campaign.id))
            n.id: n,
        };
        for (final n in payload.notes) {
          final cur = existingNotes[n.id];
          if (cur == null ||
              mode == BackupRestoreMode.replaceAll ||
              n.updatedAt.isAfter(cur.updatedAt)) {
            await _campaignRepo.saveNote(n);
          }
        }
      }

      for (final adv in backup.adventures) {
        final existing = await _adventureRepo.getById(adv.id);
        if (existing == null ||
            mode == BackupRestoreMode.replaceAll ||
            adv.updatedAt.isAfter(existing.updatedAt)) {
          await _adventureRepo.save(adv);
        }
      }

      for (final mem in backup.memories) {
        if (mode == BackupRestoreMode.replaceAll) {
          await _memoryRepo.save(mem);
        } else {
          final scopeExisting = await _memoryRepo.getByScope(mem.scopeId);
          final cur = scopeExisting.where((e) => e.id == mem.id).firstOrNull;
          if (cur == null || mem.updatedAt.isAfter(cur.updatedAt)) {
            await _memoryRepo.save(mem);
          }
        }
      }

      const allowedPrefKeys = {
        'theme_mode',
        'unit_system',
        'onboarding_completed',
      };
      for (final entry in backup.preferences.entries) {
        if (allowedPrefKeys.contains(entry.key)) {
          await _db.setSetting(entry.key, entry.value);
        }
      }
    });

    await _db.setSetting(
      lastBackupSettingKey,
      DateTime.now().toIso8601String(),
    );

    return BackupRestoreReport(
      charactersAdded: charsAdded,
      charactersUpdated: charsUpdated,
      charactersSkipped: charsSkipped,
      packsImported: packsImported,
      customEntriesImported: customEntriesImported,
    );
  }

  Future<DateTime?> getLastBackupAt() async {
    final raw = await _db.getSetting(lastBackupSettingKey);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> dismissReminder({DateTime? now}) {
    final timestamp = (now ?? DateTime.now()).toIso8601String();
    return _db.setSetting(backupReminderDismissedSettingKey, timestamp);
  }

  /// Determines whether the discreet backup reminder should appear (`RF-EXP-007`).
  Future<bool> shouldShowBackupReminder({
    required bool isWeb,
    DateTime? now,
  }) async {
    final current = now ?? DateTime.now();
    final chars = await _characterRepo.getAllDocuments();
    final camps = await _campaignRepo.getAllDocuments();
    final mySpells = await _contentRepo.getPackSpells(
      ContentRepository.myContentPackId,
    );
    final myItems = await _contentRepo.getPackItems(
      ContentRepository.myContentPackId,
    );
    if (chars.isEmpty && camps.isEmpty && mySpells.isEmpty && myItems.isEmpty) {
      return false;
    }

    final dismissedRaw = await _db.getSetting(
      backupReminderDismissedSettingKey,
    );
    final dismissedAt = dismissedRaw == null
        ? null
        : DateTime.tryParse(dismissedRaw);
    if (dismissedAt != null &&
        current.difference(dismissedAt) < const Duration(days: 7)) {
      return false;
    }

    final lastBackupAt = await getLastBackupAt();
    if (lastBackupAt == null) {
      return isWeb;
    }

    if (current.difference(lastBackupAt) < const Duration(days: 7)) {
      return false;
    }

    final lastChangeRaw = await _db.getSetting(
      CharacterRepository.lastLocalChangeSettingKey,
    );
    final lastChangeAt = lastChangeRaw == null
        ? null
        : DateTime.tryParse(lastChangeRaw);
    return lastChangeAt == null || lastChangeAt.isAfter(lastBackupAt);
  }

  Future<ContentIndex> _buildContentIndexFromDb() async {
    final rows = await _db.select(_db.contentEntries).get();
    final races = <RaceEntry>[];
    final classes = <ClassEntry>[];
    final backgrounds = <BackgroundEntry>[];
    final spells = <SpellEntry>[];
    final items = <ItemEntry>[];

    for (final entry in rows) {
      final json = Map<String, dynamic>.from(
        jsonDecode(entry.dataJson) as Map<String, Object?>,
      );
      switch (entry.type) {
        case ContentRepository.raceEntryType:
          races.add(RaceEntry.fromJson(json));
        case ContentRepository.classEntryType:
          classes.add(ClassEntry.fromJson(json));
        case ContentRepository.backgroundEntryType:
          backgrounds.add(BackgroundEntry.fromJson(json));
        case ContentRepository.spellEntryType:
          spells.add(SpellEntry.fromJson(json));
        case ContentRepository.itemEntryType:
          items.add(ItemEntry.fromJson(json));
      }
    }

    return ContentIndex(
      races: races,
      classes: classes,
      backgrounds: backgrounds,
      spells: spells,
      items: items,
    );
  }
}

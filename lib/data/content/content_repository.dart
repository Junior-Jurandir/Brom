import 'dart:convert';

import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/data/db/app_database.dart';
import 'package:content_model/content_model.dart';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

/// Lightweight view of an installed content pack exposed to application/UI.
class ContentPackInfo {
  const ContentPackInfo({
    required this.id,
    required this.name,
    required this.version,
    required this.rulesVersion,
    this.catalogId,
    required this.enabled,
    required this.isBuiltIn,
    required this.isMyContent,
  });

  final String id;
  final String name;
  final String version;
  final String rulesVersion;
  final String? catalogId;
  final bool enabled;
  final bool isBuiltIn;
  final bool isMyContent;
}

class PackImportOutcome {
  const PackImportOutcome.success({
    required this.packName,
    required this.spellsCount,
    required this.itemsCount,
  }) : errors = const [],
       requiresOverwriteConfirmation = false,
       conflictingPackId = null;

  const PackImportOutcome.conflict({
    required this.conflictingPackId,
    required this.packName,
  }) : errors = const [],
       spellsCount = 0,
       itemsCount = 0,
       requiresOverwriteConfirmation = true;

  const PackImportOutcome.failure(this.errors)
    : packName = '',
      spellsCount = 0,
      itemsCount = 0,
      requiresOverwriteConfirmation = false,
      conflictingPackId = null;

  final String packName;
  final int spellsCount;
  final int itemsCount;
  final List<String> errors;
  final bool requiresOverwriteConfirmation;
  final String? conflictingPackId;

  bool get isSuccess =>
      errors.isEmpty && !requiresOverwriteConfirmation && packName.isNotEmpty;
}

/// Manages built-in SRD 5.1, imported packs, "Meu Conteúdo", and favorites.
class ContentRepository {
  ContentRepository(this._db);

  static const String srdPackId = 'srd-5.1';
  static const String myContentPackId = 'my-content';
  static const String spellEntryType = 'spell';
  static const String itemEntryType = 'item';
  static const String raceEntryType = 'race';
  static const String classEntryType = 'class';
  static const String backgroundEntryType = 'background';

  final AppDatabase _db;
  static const Uuid _uuid = Uuid();

  /// Seeds built-in SRD 5.1 assets and ensures the `my-content` pack exists.
  Future<void> ensureSeeded({AssetBundle? bundle}) async {
    final assets = bundle ?? rootBundle;
    final manifestRaw = await assets.loadString(
      'assets/content/srd-5.1/manifest.json',
    );
    final manifestJson = jsonDecode(manifestRaw) as Map<String, Object?>;
    final manifest = ContentPackManifest.fromJson(
      Map<String, dynamic>.from(manifestJson),
    );

    final existingSrd = await (_db.select(
      _db.contentPacks,
    )..where((p) => p.id.equals(srdPackId))).getSingleOrNull();

    if (existingSrd == null || existingSrd.version != manifest.version) {
      final spellsRaw = await assets.loadString(
        'assets/content/srd-5.1/spells.json',
      );
      final itemsRaw = await assets.loadString(
        'assets/content/srd-5.1/items.json',
      );
      final racesRaw = await assets.loadString(
        'assets/content/srd-5.1/races.json',
      );
      final classesRaw = await assets.loadString(
        'assets/content/srd-5.1/classes.json',
      );
      final backgroundsRaw = await assets.loadString(
        'assets/content/srd-5.1/backgrounds.json',
      );

      final spellsList = _decodeJsonList(spellsRaw, SpellEntry.fromJson);
      final itemsList = _decodeJsonList(itemsRaw, ItemEntry.fromJson);
      final racesList = _decodeJsonList(racesRaw, RaceEntry.fromJson);
      final classesList = _decodeJsonList(classesRaw, ClassEntry.fromJson);
      final backgroundsList = _decodeJsonList(
        backgroundsRaw,
        BackgroundEntry.fromJson,
      );

      await _db.transaction(() async {
        await (_db.delete(
          _db.contentEntries,
        )..where((e) => e.packId.equals(srdPackId))).go();

        await _db
            .into(_db.contentPacks)
            .insertOnConflictUpdate(
              ContentPacksCompanion.insert(
                id: srdPackId,
                name: manifest.name,
                version: manifest.version,
                rulesVersion: manifest.rulesVersion,
                catalogId: Value(manifest.catalogId),
                enabled: Value(existingSrd?.enabled ?? true),
                isBuiltIn: const Value(true),
                isMyContent: const Value(false),
                manifestJson: manifestRaw,
                importedAt: DateTime.now(),
              ),
            );

        await _db.batch((batch) {
          batch.insertAll(_db.contentEntries, [
            for (final s in spellsList) _spellToCompanion(s),
            for (final i in itemsList) _itemToCompanion(i),
            for (final r in racesList) _raceToCompanion(r),
            for (final c in classesList) _classToCompanion(c),
            for (final b in backgroundsList) _backgroundToCompanion(b),
          ], mode: InsertMode.insertOrReplace);
        });
      });
    }

    await _ensureMyContentPack();
  }

  Future<void> _ensureMyContentPack() async {
    final existingMine = await (_db.select(
      _db.contentPacks,
    )..where((p) => p.id.equals(myContentPackId))).getSingleOrNull();
    if (existingMine == null) {
      const myManifest = ContentPackManifest(
        id: myContentPackId,
        name: 'Meu Conteúdo',
        version: '1.0.0',
        rulesVersion: 'srd-5.1',
        description: 'Magias e itens personalizados criados no aplicativo.',
      );
      await _db
          .into(_db.contentPacks)
          .insert(
            ContentPacksCompanion.insert(
              id: myContentPackId,
              name: myManifest.name,
              version: myManifest.version,
              rulesVersion: myManifest.rulesVersion,
              enabled: const Value(true),
              isBuiltIn: const Value(false),
              isMyContent: const Value(true),
              manifestJson: jsonEncode(myManifest.toJson()),
              importedAt: DateTime.now(),
            ),
          );
    }
  }

  Stream<List<ContentPackInfo>> watchPacks() {
    return (_db.select(_db.contentPacks)..orderBy([
          (t) => OrderingTerm(expression: t.isBuiltIn, mode: OrderingMode.desc),
          (t) =>
              OrderingTerm(expression: t.isMyContent, mode: OrderingMode.desc),
          (t) => OrderingTerm(expression: t.name),
        ]))
        .watch()
        .map(
          (rows) => rows
              .map(
                (r) => ContentPackInfo(
                  id: r.id,
                  name: r.name,
                  version: r.version,
                  rulesVersion: r.rulesVersion,
                  catalogId: r.catalogId,
                  enabled: r.enabled,
                  isBuiltIn: r.isBuiltIn,
                  isMyContent: r.isMyContent,
                ),
              )
              .toList(),
        );
  }

  Future<List<ContentPackInfo>> getAllPacks() async {
    final rows =
        await (_db.select(_db.contentPacks)..orderBy([
              (t) => OrderingTerm(
                expression: t.isBuiltIn,
                mode: OrderingMode.desc,
              ),
              (t) => OrderingTerm(
                expression: t.isMyContent,
                mode: OrderingMode.desc,
              ),
              (t) => OrderingTerm(expression: t.name),
            ]))
            .get();
    return rows
        .map(
          (r) => ContentPackInfo(
            id: r.id,
            name: r.name,
            version: r.version,
            rulesVersion: r.rulesVersion,
            catalogId: r.catalogId,
            enabled: r.enabled,
            isBuiltIn: r.isBuiltIn,
            isMyContent: r.isMyContent,
          ),
        )
        .toList();
  }

  Future<List<SpellEntry>> getPackSpells(String packId) async {
    final rows =
        await (_db.select(_db.contentEntries)
              ..where(
                (e) => e.packId.equals(packId) & e.type.equals(spellEntryType),
              )
              ..orderBy([(t) => OrderingTerm(expression: t.namePt)]))
            .get();
    return rows
        .map(
          (r) => SpellEntry.fromJson(
            Map<String, dynamic>.from(
              jsonDecode(r.dataJson) as Map<String, Object?>,
            ),
          ),
        )
        .toList();
  }

  Future<List<ItemEntry>> getPackItems(String packId) async {
    final rows =
        await (_db.select(_db.contentEntries)
              ..where(
                (e) => e.packId.equals(packId) & e.type.equals(itemEntryType),
              )
              ..orderBy([(t) => OrderingTerm(expression: t.namePt)]))
            .get();
    return rows
        .map(
          (r) => ItemEntry.fromJson(
            Map<String, dynamic>.from(
              jsonDecode(r.dataJson) as Map<String, Object?>,
            ),
          ),
        )
        .toList();
  }

  Future<List<String>> getFavoriteIds() async {
    final rows = await _db.select(_db.favorites).get();
    return rows.map((r) => r.entryId).toList();
  }

  /// Exports all entries in `my-content` as a validated `.brompack.json` string (RF-FNT-003).
  Future<String> exportMyContentPackJson({
    required String packId,
    required String packName,
    String version = '1.0.0',
    String description = '',
  }) async {
    final spells = await getPackSpells(myContentPackId);
    final items = await getPackItems(myContentPackId);
    if (spells.isEmpty && items.isEmpty) {
      throw StateError('Não há magias nem itens personalizados para exportar.');
    }

    String rewriteId(String id) {
      if (id.startsWith('$myContentPackId:')) {
        return '$packId:${id.substring(myContentPackId.length + 1)}';
      }
      return id;
    }

    final exportedSpells = [
      for (final s in spells) s.copyWith(id: rewriteId(s.id), source: packId),
    ];
    final exportedItems = [
      for (final i in items) i.copyWith(id: rewriteId(i.id), source: packId),
    ];

    final doc = ContentPackDocument(
      manifest: ContentPackManifest(
        id: packId,
        name: packName.trim(),
        version: version.trim().isEmpty ? '1.0.0' : version.trim(),
        rulesVersion: ContentPackValidator.supportedRulesVersion,
        description: description.trim(),
      ),
      spells: exportedSpells,
      items: exportedItems,
    );

    final encoded = const JsonEncoder.withIndent('  ').convert(doc.toJson());
    final validation = ContentPackValidator.validateRawJson(encoded);
    if (!validation.isValid) {
      throw ArgumentError(validation.errors.join(' | '));
    }
    return encoded;
  }

  Future<void> setPackEnabled(
    String packId,
    bool enabled, {
    bool markUpdated = true,
  }) async {
    await (_db.update(_db.contentPacks)..where((p) => p.id.equals(packId)))
        .write(ContentPacksCompanion(enabled: Value(enabled)));
    if (markUpdated) {
      await _markPackUpdated(packId);
    }
  }

  Future<PackImportOutcome> importPackJson(
    String rawJson, {
    bool overwriteExisting = false,
  }) async {
    final validation = ContentPackValidator.validateRawJson(rawJson);
    if (!validation.isValid) {
      return PackImportOutcome.failure(validation.errors);
    }
    final doc = validation.document!;
    final manifest = doc.manifest;

    final existing = await (_db.select(
      _db.contentPacks,
    )..where((p) => p.id.equals(manifest.id))).getSingleOrNull();

    if (existing != null && !overwriteExisting) {
      return PackImportOutcome.conflict(
        conflictingPackId: manifest.id,
        packName: manifest.name,
      );
    }

    await _db.transaction(() async {
      await (_db.delete(
        _db.contentEntries,
      )..where((e) => e.packId.equals(manifest.id))).go();

      await _db
          .into(_db.contentPacks)
          .insertOnConflictUpdate(
            ContentPacksCompanion.insert(
              id: manifest.id,
              name: manifest.name,
              version: manifest.version,
              rulesVersion: manifest.rulesVersion,
              catalogId: Value(manifest.catalogId),
              enabled: Value(existing?.enabled ?? true),
              isBuiltIn: const Value(false),
              isMyContent: const Value(false),
              manifestJson: jsonEncode(manifest.toJson()),
              importedAt: DateTime.now(),
            ),
          );

      await _db.batch((batch) {
        batch.insertAll(_db.contentEntries, [
          for (final s in doc.spells) _spellToCompanion(s),
          for (final i in doc.items) _itemToCompanion(i),
        ], mode: InsertMode.insertOrReplace);
      });
    });

    await _db.clearTombstone('user_content_packs', manifest.id);
    await _markPackUpdated(manifest.id);
    await _markLocalChange();

    return PackImportOutcome.success(
      packName: manifest.name,
      spellsCount: doc.spells.length,
      itemsCount: doc.items.length,
    );
  }

  Future<void> deleteImportedPack(
    String packId, {
    bool recordTombstone = true,
  }) async {
    if (packId == srdPackId || packId == myContentPackId) {
      throw ArgumentError('Cannot delete built-in or My Content pack.');
    }
    await _db.transaction(() async {
      await (_db.delete(
        _db.contentEntries,
      )..where((e) => e.packId.equals(packId))).go();
      await (_db.delete(
        _db.contentPacks,
      )..where((p) => p.id.equals(packId))).go();
    });
    if (recordTombstone) {
      await _db.recordTombstone('user_content_packs', packId);
      await _markLocalChange();
    }
  }

  Future<ContentPackDocument?> getPackDocument(String packId) async {
    final pack = await (_db.select(
      _db.contentPacks,
    )..where((p) => p.id.equals(packId))).getSingleOrNull();
    if (pack == null) return null;
    final manifest = ContentPackManifest.fromJson(
      Map<String, dynamic>.from(
        jsonDecode(pack.manifestJson) as Map<String, Object?>,
      ),
    );
    final spells = await getPackSpells(packId);
    final items = await getPackItems(packId);
    return ContentPackDocument(
      manifest: manifest,
      spells: spells,
      items: items,
    );
  }

  Future<String?> exportPackDocumentJson(String packId) async {
    final doc = await getPackDocument(packId);
    return doc == null ? null : jsonEncode(doc.toJson());
  }

  Future<void> replaceMyContentFromSync({
    required ContentPackDocument doc,
    required bool enabled,
    required DateTime updatedAt,
  }) async {
    await _ensureMyContentPack();
    await _db.transaction(() async {
      await (_db.delete(
        _db.contentEntries,
      )..where((e) => e.packId.equals(myContentPackId))).go();
      await (_db.update(_db.contentPacks)
            ..where((p) => p.id.equals(myContentPackId)))
          .write(ContentPacksCompanion(enabled: Value(enabled)));
      await _db.batch((batch) {
        batch.insertAll(_db.contentEntries, [
          for (final s in doc.spells)
            _spellToCompanion(
              s.copyWith(source: myContentPackId, isCustom: true),
            ),
          for (final i in doc.items)
            _itemToCompanion(
              i.copyWith(source: myContentPackId, isCustom: true),
            ),
        ], mode: InsertMode.insertOrReplace);
      });
    });
    await _db.clearTombstone('user_content_packs', myContentPackId);
    await setPackUpdatedAt(myContentPackId, updatedAt);
  }

  Future<DateTime?> getPackUpdatedAt(String packId) async {
    final raw = await _db.getSetting(_packUpdatedSettingKey(packId));
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> setPackUpdatedAt(String packId, DateTime updatedAt) {
    return _db.setSetting(
      _packUpdatedSettingKey(packId),
      updatedAt.toUtc().toIso8601String(),
    );
  }

  Future<DateTime> ensurePackUpdatedAt(String packId) async {
    final existing = await getPackUpdatedAt(packId);
    if (existing != null) return existing;
    final pack = await (_db.select(
      _db.contentPacks,
    )..where((p) => p.id.equals(packId))).getSingleOrNull();
    final fallback = (pack?.importedAt ?? DateTime.now()).toUtc();
    await setPackUpdatedAt(packId, fallback);
    return fallback;
  }

  Stream<ContentIndex> watchActiveContentIndex() {
    final query =
        _db.select(_db.contentEntries).join([
            innerJoin(
              _db.contentPacks,
              _db.contentPacks.id.equalsExp(_db.contentEntries.packId),
            ),
          ])
          ..where(_db.contentPacks.enabled.equals(true))
          ..orderBy([
            OrderingTerm(expression: _db.contentEntries.namePt),
            OrderingTerm(expression: _db.contentEntries.nameEn),
          ]);

    return query.watch().map((rows) {
      final races = <RaceEntry>[];
      final classes = <ClassEntry>[];
      final backgrounds = <BackgroundEntry>[];
      final spells = <SpellEntry>[];
      final items = <ItemEntry>[];

      for (final row in rows) {
        final entry = row.readTable(_db.contentEntries);
        final json = Map<String, dynamic>.from(
          jsonDecode(entry.dataJson) as Map<String, Object?>,
        );
        switch (entry.type) {
          case raceEntryType:
            races.add(RaceEntry.fromJson(json));
          case classEntryType:
            classes.add(ClassEntry.fromJson(json));
          case backgroundEntryType:
            backgrounds.add(BackgroundEntry.fromJson(json));
          case spellEntryType:
            spells.add(SpellEntry.fromJson(json));
          case itemEntryType:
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
    });
  }

  Stream<List<SpellEntry>> watchActiveSpells() {
    final query =
        _db.select(_db.contentEntries).join([
            innerJoin(
              _db.contentPacks,
              _db.contentPacks.id.equalsExp(_db.contentEntries.packId),
            ),
          ])
          ..where(
            _db.contentPacks.enabled.equals(true) &
                _db.contentEntries.type.equals(spellEntryType),
          )
          ..orderBy([
            OrderingTerm(expression: _db.contentEntries.namePt),
            OrderingTerm(expression: _db.contentEntries.nameEn),
          ]);

    return query.watch().map((rows) {
      return rows.map((row) {
        final entry = row.readTable(_db.contentEntries);
        final json = jsonDecode(entry.dataJson) as Map<String, Object?>;
        return SpellEntry.fromJson(Map<String, dynamic>.from(json));
      }).toList();
    });
  }

  Stream<List<ItemEntry>> watchActiveItems() {
    final query =
        _db.select(_db.contentEntries).join([
            innerJoin(
              _db.contentPacks,
              _db.contentPacks.id.equalsExp(_db.contentEntries.packId),
            ),
          ])
          ..where(
            _db.contentPacks.enabled.equals(true) &
                _db.contentEntries.type.equals(itemEntryType),
          )
          ..orderBy([
            OrderingTerm(expression: _db.contentEntries.namePt),
            OrderingTerm(expression: _db.contentEntries.nameEn),
          ]);

    return query.watch().map((rows) {
      return rows.map((row) {
        final entry = row.readTable(_db.contentEntries);
        final json = jsonDecode(entry.dataJson) as Map<String, Object?>;
        return ItemEntry.fromJson(Map<String, dynamic>.from(json));
      }).toList();
    });
  }

  Future<SpellEntry?> getSpellById(String id) async {
    final row =
        await (_db.select(_db.contentEntries)
              ..where((e) => e.id.equals(id) & e.type.equals(spellEntryType)))
            .getSingleOrNull();
    if (row == null) return null;
    final json = jsonDecode(row.dataJson) as Map<String, Object?>;
    return SpellEntry.fromJson(Map<String, dynamic>.from(json));
  }

  Future<ItemEntry?> getItemById(String id) async {
    final row =
        await (_db.select(_db.contentEntries)
              ..where((e) => e.id.equals(id) & e.type.equals(itemEntryType)))
            .getSingleOrNull();
    if (row == null) return null;
    final json = jsonDecode(row.dataJson) as Map<String, Object?>;
    return ItemEntry.fromJson(Map<String, dynamic>.from(json));
  }

  Future<SpellEntry> saveCustomSpell(SpellEntry spell) async {
    final id = spell.id.isEmpty
        ? '$myContentPackId:spell:${_uuid.v4()}'
        : spell.id;
    final tags = {
      ...spell.tags.where((t) => t != 'SRD'),
      'Personalizada',
    }.toList();
    final saved = spell.copyWith(
      id: id,
      source: myContentPackId,
      isCustom: true,
      tags: tags,
    );
    await _db
        .into(_db.contentEntries)
        .insertOnConflictUpdate(_spellToCompanion(saved));
    await _markPackUpdated(myContentPackId);
    await _markLocalChange();
    return saved;
  }

  Future<SpellEntry> duplicateSpellAsCustom(SpellEntry sourceSpell) async {
    final baseName = sourceSpell.name.resolve().text;
    return saveCustomSpell(
      sourceSpell.copyWith(
        id: '',
        source: myContentPackId,
        isCustom: true,
        name: LocalizedText({
          'pt-BR': '$baseName (Personalizada)',
          if (sourceSpell.name.en != null)
            'en': '${sourceSpell.name.en} (Custom)',
        }),
      ),
    );
  }

  Future<void> deleteCustomSpell(String id) async {
    await (_db.delete(
      _db.contentEntries,
    )..where((e) => e.id.equals(id) & e.packId.equals(myContentPackId))).go();
    await _markPackUpdated(myContentPackId);
    await _markLocalChange();
  }

  Future<ItemEntry> saveCustomItem(ItemEntry item) async {
    final id = item.id.isEmpty
        ? '$myContentPackId:item:${_uuid.v4()}'
        : item.id;
    final tags = {
      ...item.tags.where((t) => t != 'SRD'),
      'Personalizado',
    }.toList();
    final saved = item.copyWith(
      id: id,
      source: myContentPackId,
      isCustom: true,
      tags: tags,
    );
    await _db
        .into(_db.contentEntries)
        .insertOnConflictUpdate(_itemToCompanion(saved));
    await _markPackUpdated(myContentPackId);
    await _markLocalChange();
    return saved;
  }

  Future<ItemEntry> duplicateItemAsCustom(ItemEntry sourceItem) async {
    final baseName = sourceItem.name.resolve().text;
    return saveCustomItem(
      sourceItem.copyWith(
        id: '',
        source: myContentPackId,
        isCustom: true,
        name: LocalizedText({
          'pt-BR': '$baseName (Personalizado)',
          if (sourceItem.name.en != null)
            'en': '${sourceItem.name.en} (Custom)',
        }),
      ),
    );
  }

  Future<void> deleteCustomItem(String id) async {
    await (_db.delete(
      _db.contentEntries,
    )..where((e) => e.id.equals(id) & e.packId.equals(myContentPackId))).go();
    await _markPackUpdated(myContentPackId);
    await _markLocalChange();
  }

  Stream<Set<String>> watchFavoriteIds() {
    return _db
        .select(_db.favorites)
        .watch()
        .map((rows) => rows.map((r) => r.entryId).toSet());
  }

  Future<bool> toggleFavorite(String entryId) async {
    final existing = await (_db.select(
      _db.favorites,
    )..where((f) => f.entryId.equals(entryId))).getSingleOrNull();
    if (existing != null) {
      await (_db.delete(
        _db.favorites,
      )..where((f) => f.entryId.equals(entryId))).go();
      await _db.recordTombstone('user_favorites', entryId);
      await _markLocalChange();
      return false;
    }
    await _db
        .into(_db.favorites)
        .insert(
          FavoritesCompanion.insert(
            entryId: entryId,
            createdAt: DateTime.now(),
          ),
        );
    await _db.clearTombstone('user_favorites', entryId);
    await _markLocalChange();
    return true;
  }

  Future<List<Favorite>> getFavoritesWithTimestamps() {
    return _db.select(_db.favorites).get();
  }

  Future<void> upsertFavoriteForSync(String entryId, DateTime createdAt) async {
    await _db
        .into(_db.favorites)
        .insert(
          FavoritesCompanion.insert(entryId: entryId, createdAt: createdAt),
          mode: InsertMode.insertOrIgnore,
        );
    await _db.clearTombstone('user_favorites', entryId);
  }

  Future<void> deleteFavoriteForSync(String entryId) async {
    await (_db.delete(
      _db.favorites,
    )..where((f) => f.entryId.equals(entryId))).go();
  }

  static String _packUpdatedSettingKey(String packId) =>
      'content_pack_updated_at:$packId';

  Future<void> _markPackUpdated(String packId) {
    return setPackUpdatedAt(packId, DateTime.now().toUtc());
  }

  Future<void> _markLocalChange() {
    return _db.setSetting(
      CharacterRepository.lastLocalChangeSettingKey,
      DateTime.now().toIso8601String(),
    );
  }

  ContentEntriesCompanion _spellToCompanion(SpellEntry s) => _buildCompanion(
    id: s.id,
    source: s.source,
    type: spellEntryType,
    name: s.name,
    json: s.toJson(),
  );

  ContentEntriesCompanion _itemToCompanion(ItemEntry i) => _buildCompanion(
    id: i.id,
    source: i.source,
    type: itemEntryType,
    name: i.name,
    json: i.toJson(),
  );

  ContentEntriesCompanion _raceToCompanion(RaceEntry r) => _buildCompanion(
    id: r.id,
    source: r.source,
    type: raceEntryType,
    name: r.name,
    json: r.toJson(),
  );

  ContentEntriesCompanion _classToCompanion(ClassEntry c) => _buildCompanion(
    id: c.id,
    source: c.source,
    type: classEntryType,
    name: c.name,
    json: c.toJson(),
  );

  ContentEntriesCompanion _backgroundToCompanion(BackgroundEntry b) =>
      _buildCompanion(
        id: b.id,
        source: b.source,
        type: backgroundEntryType,
        name: b.name,
        json: b.toJson(),
      );

  ContentEntriesCompanion _buildCompanion({
    required String id,
    required String source,
    required String type,
    required LocalizedText name,
    required Map<String, dynamic> json,
  }) {
    final namePt = name.ptBr ?? name.resolve().text;
    final nameEn = name.en ?? namePt;
    return ContentEntriesCompanion.insert(
      id: id,
      packId: source,
      type: type,
      nameEn: nameEn,
      namePt: namePt,
      searchText: normalizeForSearch('$namePt $nameEn'),
      dataJson: jsonEncode(json),
    );
  }

  static List<T> _decodeJsonList<T>(
    String rawJson,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    return (jsonDecode(rawJson) as List<Object?>)
        .cast<Map<String, Object?>>()
        .map((m) => fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }
}

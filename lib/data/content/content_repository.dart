import 'dart:convert';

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

      final spellsList = (jsonDecode(spellsRaw) as List<Object?>)
          .cast<Map<String, Object?>>()
          .map((m) => SpellEntry.fromJson(Map<String, dynamic>.from(m)))
          .toList();
      final itemsList = (jsonDecode(itemsRaw) as List<Object?>)
          .cast<Map<String, Object?>>()
          .map((m) => ItemEntry.fromJson(Map<String, dynamic>.from(m)))
          .toList();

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
          ], mode: InsertMode.insertOrReplace);
        });
      });
    }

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

  Future<void> setPackEnabled(String packId, bool enabled) async {
    await (_db.update(_db.contentPacks)..where((p) => p.id.equals(packId)))
        .write(ContentPacksCompanion(enabled: Value(enabled)));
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

    return PackImportOutcome.success(
      packName: manifest.name,
      spellsCount: doc.spells.length,
      itemsCount: doc.items.length,
    );
  }

  Future<void> deleteImportedPack(String packId) async {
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
    return true;
  }

  ContentEntriesCompanion _spellToCompanion(SpellEntry s) {
    final namePt = s.name.ptBr ?? s.name.resolve().text;
    final nameEn = s.name.en ?? namePt;
    return ContentEntriesCompanion.insert(
      id: s.id,
      packId: s.source,
      type: spellEntryType,
      nameEn: nameEn,
      namePt: namePt,
      searchText: normalizeForSearch('$namePt $nameEn'),
      dataJson: jsonEncode(s.toJson()),
    );
  }

  ContentEntriesCompanion _itemToCompanion(ItemEntry i) {
    final namePt = i.name.ptBr ?? i.name.resolve().text;
    final nameEn = i.name.en ?? namePt;
    return ContentEntriesCompanion.insert(
      id: i.id,
      packId: i.source,
      type: itemEntryType,
      nameEn: nameEn,
      namePt: namePt,
      searchText: normalizeForSearch('$namePt $nameEn'),
      dataJson: jsonEncode(i.toJson()),
    );
  }
}

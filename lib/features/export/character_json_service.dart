import 'dart:convert';

import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/data/content/content_repository.dart';
import 'package:content_model/content_model.dart';
import 'package:uuid/uuid.dart';

const String characterExportFormat = 'brom.character';
const int currentCharacterSchemaVersion = 1;
const String bromAppVersion = '0.5.0';

/// Reference to a pack declared in `requiredPacks` of an exported character.
class RequiredPackRef {
  const RequiredPackRef({
    required this.id,
    required this.name,
    required this.version,
  });

  final String id;
  final String name;
  final String version;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'version': version};

  factory RequiredPackRef.fromJson(Map<String, dynamic> json) {
    return RequiredPackRef(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? (json['id'] as String?) ?? '',
      version: (json['version'] as String?) ?? '1.0.0',
    );
  }
}

/// Sequential schema migrator for `.bromchar.json` documents (`RNF-DAT-004`).
class CharacterSchemaMigrator {
  const CharacterSchemaMigrator._();

  static Map<String, dynamic> migrate(
    Map<String, dynamic> rawCharacter,
    int fromVersion,
  ) {
    if (fromVersion < 1) {
      throw FormatException('schemaVersion inválido: $fromVersion.');
    }
    if (fromVersion > currentCharacterSchemaVersion) {
      throw UnsupportedError(
        'Arquivo criado em versão mais nova do Brom (schema $fromVersion).',
      );
    }

    var current = Map<String, dynamic>.from(rawCharacter);
    // Future migrations go here sequentially: if (fromVersion < 2) { ... }
    current['schemaVersion'] = currentCharacterSchemaVersion;
    return current;
  }
}

/// Preview result produced before writing an imported character into the database.
class CharacterImportPreview {
  const CharacterImportPreview.valid({
    required this.document,
    required this.embeddedSpells,
    required this.embeddedItems,
    required this.missingPacks,
    required this.hasIdConflict,
  }) : errors = const [];

  const CharacterImportPreview.invalid(this.errors)
    : document = null,
      embeddedSpells = const [],
      embeddedItems = const [],
      missingPacks = const [],
      hasIdConflict = false;

  final CharacterDocument? document;
  final List<SpellEntry> embeddedSpells;
  final List<ItemEntry> embeddedItems;
  final List<RequiredPackRef> missingPacks;
  final bool hasIdConflict;
  final List<String> errors;

  bool get isValid => document != null && errors.isEmpty;
}

/// Exports [doc] to a self-contained, versioned `.bromchar.json` string (`RF-EXP-001`).
String exportCharacterJson(
  CharacterDocument doc, {
  required List<ContentPackInfo> installedPacks,
  required List<SpellEntry> myCustomSpells,
  required List<ItemEntry> myCustomItems,
  DateTime? exportedAt,
}) {
  final referencedPackIds = _collectReferencedPackIds(doc);
  final packsById = {for (final p in installedPacks) p.id: p};

  final requiredPacks = <Map<String, dynamic>>[
    for (final packId in referencedPackIds)
      if (packId != ContentRepository.myContentPackId)
        RequiredPackRef(
          id: packId,
          name: packsById[packId]?.name ?? packId,
          version: packsById[packId]?.version ?? '1.0.0',
        ).toJson(),
  ];

  final referencedSpellIds = doc.spells.map((s) => s.spellRef).toSet();
  final referencedItemIds = doc.inventory.map((i) => i.itemRef).toSet();
  final customSpellsById = {for (final s in myCustomSpells) s.id: s};
  final customItemsById = {for (final i in myCustomItems) i.id: i};

  final embeddedCustomContent = <Map<String, dynamic>>[
    for (final id in referencedSpellIds)
      if (customSpellsById.containsKey(id))
        {'type': 'spell', 'data': customSpellsById[id]!.toJson()},
    for (final id in referencedItemIds)
      if (customItemsById.containsKey(id))
        {'type': 'item', 'data': customItemsById[id]!.toJson()},
  ];

  final envelope = <String, dynamic>{
    'format': characterExportFormat,
    'schemaVersion': currentCharacterSchemaVersion,
    'exportedAt': (exportedAt ?? DateTime.now()).toIso8601String(),
    'appVersion': bromAppVersion,
    'requiredPacks': requiredPacks,
    'embeddedCustomContent': embeddedCustomContent,
    'character': doc
        .copyWith(schemaVersion: currentCharacterSchemaVersion)
        .toJson(),
  };

  return const JsonEncoder.withIndent('  ').convert(envelope);
}

/// Parses and validates an imported `.bromchar.json` payload (`RF-EXP-002`).
CharacterImportPreview parseCharacterImportJson(
  String rawJson, {
  required Set<String> installedPackIds,
  required Set<String> existingCharacterIds,
}) {
  final Object? decoded;
  try {
    decoded = jsonDecode(rawJson);
  } on FormatException catch (e) {
    return CharacterImportPreview.invalid(['JSON inválido: ${e.message}']);
  }

  if (decoded is! Map<String, Object?>) {
    return const CharacterImportPreview.invalid([
      'Raiz: esperado objeto JSON.',
    ]);
  }

  if (decoded['format'] != characterExportFormat) {
    return const CharacterImportPreview.invalid([
      'Formato inválido: esperado "$characterExportFormat".',
    ]);
  }

  final schemaVersion = decoded['schemaVersion'];
  if (schemaVersion is! int || schemaVersion < 1) {
    return const CharacterImportPreview.invalid([
      'schemaVersion inválido no arquivo de personagem.',
    ]);
  }
  if (schemaVersion > currentCharacterSchemaVersion) {
    return CharacterImportPreview.invalid([
      'Arquivo criado em uma versão mais nova do Brom (schema $schemaVersion).',
    ]);
  }

  final rawChar = decoded['character'];
  if (rawChar is! Map<String, Object?>) {
    return const CharacterImportPreview.invalid([
      'Campo "character" ausente ou inválido.',
    ]);
  }

  final CharacterDocument doc;
  try {
    final migrated = CharacterSchemaMigrator.migrate(
      Map<String, dynamic>.from(rawChar),
      schemaVersion,
    );
    doc = CharacterDocument.fromJson(migrated);
  } on Object catch (e) {
    return CharacterImportPreview.invalid([
      'Erro ao ler os dados do personagem: $e',
    ]);
  }

  final embeddedSpells = <SpellEntry>[];
  final embeddedItems = <ItemEntry>[];
  final rawEmbedded = decoded['embeddedCustomContent'];
  if (rawEmbedded is List<Object?>) {
    for (final entry in rawEmbedded) {
      if (entry is! Map<String, Object?>) continue;
      final type = entry['type'];
      final data = entry['data'];
      if (data is! Map<String, Object?>) continue;
      try {
        if (type == ContentRepository.spellEntryType) {
          embeddedSpells.add(
            SpellEntry.fromJson(Map<String, dynamic>.from(data)).copyWith(
              source: ContentRepository.myContentPackId,
              isCustom: true,
            ),
          );
        } else if (type == ContentRepository.itemEntryType) {
          embeddedItems.add(
            ItemEntry.fromJson(Map<String, dynamic>.from(data)).copyWith(
              source: ContentRepository.myContentPackId,
              isCustom: true,
            ),
          );
        }
      } on Object {
        // Ignore malformed optional custom item so the character can still load.
      }
    }
  }

  final missingById = <String, RequiredPackRef>{};
  final rawPacks = decoded['requiredPacks'];
  if (rawPacks is List<Object?>) {
    for (final p in rawPacks) {
      if (p is! Map<String, Object?>) continue;
      final packRef = RequiredPackRef.fromJson(Map<String, dynamic>.from(p));
      if (packRef.id.isNotEmpty &&
          packRef.id != ContentRepository.myContentPackId &&
          !installedPackIds.contains(packRef.id)) {
        missingById[packRef.id] = packRef;
      }
    }
  }

  for (final refPackId in _collectReferencedPackIds(doc)) {
    if (refPackId != ContentRepository.myContentPackId &&
        !installedPackIds.contains(refPackId) &&
        !missingById.containsKey(refPackId)) {
      missingById[refPackId] = RequiredPackRef(
        id: refPackId,
        name: refPackId,
        version: '1.0.0',
      );
    }
  }

  return CharacterImportPreview.valid(
    document: doc,
    embeddedSpells: embeddedSpells,
    embeddedItems: embeddedItems,
    missingPacks: missingById.values.toList(),
    hasIdConflict: existingCharacterIds.contains(doc.id),
  );
}

/// Persists a validated [preview], restoring embedded custom content and saving the character.
Future<CharacterDocument> applyCharacterImport(
  CharacterImportPreview preview, {
  required CharacterRepository characterRepo,
  required ContentRepository contentRepo,
  required ContentIndex currentContent,
  required bool replaceExistingIfConflict,
}) async {
  final sourceDoc = preview.document;
  if (sourceDoc == null) {
    throw ArgumentError('Preview inválido para importação.');
  }

  final existingMySpells = await contentRepo.getPackSpells(
    ContentRepository.myContentPackId,
  );
  final existingSpellIds = existingMySpells.map((s) => s.id).toSet();
  final addedSpells = <SpellEntry>[];
  for (final sp in preview.embeddedSpells) {
    if (!existingSpellIds.contains(sp.id)) {
      addedSpells.add(await contentRepo.saveCustomSpell(sp));
      existingSpellIds.add(sp.id);
    }
  }

  final existingMyItems = await contentRepo.getPackItems(
    ContentRepository.myContentPackId,
  );
  final existingItemIds = existingMyItems.map((i) => i.id).toSet();
  final addedItems = <ItemEntry>[];
  for (final item in preview.embeddedItems) {
    if (!existingItemIds.contains(item.id)) {
      addedItems.add(await contentRepo.saveCustomItem(item));
      existingItemIds.add(item.id);
    }
  }

  final mergedContent = ContentIndex(
    races: currentContent.races.values,
    classes: currentContent.classes.values,
    backgrounds: currentContent.backgrounds.values,
    spells: [...currentContent.spells.values, ...addedSpells],
    items: [...currentContent.items.values, ...addedItems],
  );

  final now = DateTime.now();
  final CharacterDocument docToSave;
  if (preview.hasIdConflict && !replaceExistingIfConflict) {
    docToSave = sourceDoc.copyWith(
      id: const Uuid().v4(),
      name: '${sourceDoc.name} (Importado)',
      createdAt: now,
      updatedAt: now,
    );
  } else {
    docToSave = sourceDoc;
  }

  await characterRepo.save(
    docToSave,
    summary: buildCharacterSummary(docToSave, mergedContent),
  );
  return docToSave;
}

Set<String> _collectReferencedPackIds(CharacterDocument doc) {
  final packIds = <String>{};

  void addRef(String? ref) {
    if (ref == null || ref.isEmpty) return;
    final idx = ref.indexOf(':');
    if (idx > 0) {
      packIds.add(ref.substring(0, idx));
    }
  }

  addRef(doc.raceRef);
  addRef(doc.subraceRef);
  addRef(doc.backgroundRef);
  for (final level in doc.levels) {
    addRef(level.classRef);
  }
  for (final subRef in doc.subclasses.values) {
    addRef(subRef);
  }
  for (final sp in doc.spells) {
    addRef(sp.spellRef);
  }
  for (final item in doc.inventory) {
    addRef(item.itemRef);
  }
  return packIds;
}

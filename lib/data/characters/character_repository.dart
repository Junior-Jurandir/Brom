import 'dart:convert';

import 'package:brom/data/db/app_database.dart';
import 'package:content_model/content_model.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

/// Lightweight character listing projection stored alongside full JSON.
class CharacterSummary {
  const CharacterSummary({
    required this.id,
    required this.name,
    required this.summary,
    required this.totalLevel,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String summary;
  final int totalLevel;
  final DateTime updatedAt;
}

/// Builds a compact Portuguese subtitle such as `"Elfo (Alto Elfo) · Mago 1"`.
String buildCharacterSummary(CharacterDocument doc, ContentIndex content) {
  final race = content.raceById(doc.raceRef);
  final subrace = doc.subraceRef != null
      ? content.subraceById(doc.subraceRef)
      : null;

  final racePart = race != null
      ? (subrace != null
            ? '${race.name.resolve().text} (${subrace.name.resolve().text})'
            : race.name.resolve().text)
      : 'Raça indefinida';

  final levelsByClass = <String, int>{};
  for (final l in doc.levels) {
    levelsByClass[l.classRef] = (levelsByClass[l.classRef] ?? 0) + 1;
  }
  final classParts = levelsByClass.entries
      .map((e) {
        final cls = content.classById(e.key);
        final label = cls?.name.resolve().text ?? e.key.split(':').last;
        return '$label ${e.value}';
      })
      .join(' / ');

  if (classParts.isEmpty) return racePart;
  return '$racePart · $classParts';
}

/// Local SQLite CRUD repository for saved [CharacterDocument] records.
class CharacterRepository {
  CharacterRepository(this._db);

  static const String lastLocalChangeSettingKey = 'last_local_change_at';

  final AppDatabase _db;
  static const Uuid _uuid = Uuid();

  /// Watches all characters ordered by most recently updated first.
  Stream<List<CharacterSummary>> watchAll() {
    final query = _db.select(_db.characters)
      ..orderBy([
        (t) => OrderingTerm(expression: t.updatedAt, mode: OrderingMode.desc),
        (t) => OrderingTerm(expression: t.name),
      ]);
    return query.watch().map(
      (rows) => rows
          .map(
            (r) => CharacterSummary(
              id: r.id,
              name: r.name,
              summary: r.summary,
              totalLevel: r.totalLevel,
              updatedAt: r.updatedAt,
            ),
          )
          .toList(),
    );
  }

  /// Watches a single [CharacterDocument] by [id].
  Stream<CharacterDocument?> watchById(String id) {
    final query = _db.select(_db.characters)..where((t) => t.id.equals(id));
    return query.watchSingleOrNull().map(_decodeRow);
  }

  /// Fetches a single [CharacterDocument] by [id], or returns `null`.
  Future<CharacterDocument?> getById(String id) async {
    final row = await (_db.select(
      _db.characters,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return _decodeRow(row);
  }

  /// Fetches all saved [CharacterDocument] records ordered by most recently updated first.
  Future<List<CharacterDocument>> getAllDocuments() async {
    final rows =
        await (_db.select(_db.characters)..orderBy([
              (t) => OrderingTerm(
                expression: t.updatedAt,
                mode: OrderingMode.desc,
              ),
              (t) => OrderingTerm(expression: t.name),
            ]))
            .get();
    return rows.map(_decodeRow).whereType<CharacterDocument>().toList();
  }

  /// Returns precomputed summary labels keyed by character id.
  Future<Map<String, String>> getAllSummariesById() async {
    final rows = await _db.select(_db.characters).get();
    return {for (final r in rows) r.id: r.summary};
  }

  /// Inserts or updates [doc] with its precomputed listing [summary].
  Future<void> save(CharacterDocument doc, {required String summary}) async {
    final totalLevel = doc.levels.isEmpty ? 1 : doc.levels.length;
    await _db
        .into(_db.characters)
        .insertOnConflictUpdate(
          CharactersCompanion.insert(
            id: doc.id,
            name: doc.name,
            summary: summary,
            totalLevel: totalLevel,
            documentJson: jsonEncode(doc.toJson()),
            schemaVersion: Value(doc.schemaVersion),
            updatedAt: doc.updatedAt,
          ),
        );
    await _db.clearTombstone('characters', doc.id);
    await _markLocalChange();
  }

  /// Creates an independent copy of character [id] with a new UUID.
  Future<CharacterDocument?> duplicate(
    String id, {
    String Function(String originalName)? nameBuilder,
  }) async {
    final row = await (_db.select(
      _db.characters,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    final original = _decodeRow(row);
    if (original == null) return null;

    final now = DateTime.now();
    final copyName =
        nameBuilder?.call(original.name) ?? '${original.name} (Cópia)';
    final copy = original.copyWith(
      id: _uuid.v4(),
      name: copyName,
      createdAt: now,
      updatedAt: now,
    );
    await save(copy, summary: row?.summary ?? '');
    return copy;
  }

  /// Deletes character [id].
  Future<void> delete(String id, {bool recordTombstone = true}) async {
    await (_db.delete(_db.characters)..where((t) => t.id.equals(id))).go();
    if (recordTombstone) {
      await _db.recordTombstone('characters', id);
    }
    await _markLocalChange();
  }

  Future<void> _markLocalChange() {
    return _db.setSetting(
      lastLocalChangeSettingKey,
      DateTime.now().toIso8601String(),
    );
  }

  CharacterDocument? _decodeRow(Character? row) {
    if (row == null) return null;
    final decoded = jsonDecode(row.documentJson) as Map<String, Object?>;
    return CharacterDocument.fromJson(Map<String, dynamic>.from(decoded));
  }
}

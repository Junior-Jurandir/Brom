import 'dart:convert';

import 'package:brom/data/db/app_database.dart';
import 'package:brom_ai/brom_ai.dart';
import 'package:content_model/content_model.dart';
import 'package:drift/drift.dart';

/// Local SQLite CRUD repository for Brom long-term campaign memories (`RF-BRM-021`, `RF-BRM-022`).
class MemoryRepository {
  MemoryRepository(this._db);

  final AppDatabase _db;

  Stream<List<MemoryEntry>> watchByScope(String scopeId) {
    final query = _db.select(_db.memoryEntries)
      ..where((t) => t.scopeId.equals(scopeId))
      ..orderBy([
        (t) =>
            OrderingTerm(expression: t.sessionIndex, mode: OrderingMode.desc),
        (t) => OrderingTerm(expression: t.updatedAt, mode: OrderingMode.desc),
      ]);
    return query.watch().map((rows) => rows.map(_fromRow).toList());
  }

  Future<List<MemoryEntry>> getByScope(String scopeId) async {
    final rows =
        await (_db.select(_db.memoryEntries)
              ..where((t) => t.scopeId.equals(scopeId))
              ..orderBy([
                (t) => OrderingTerm(
                  expression: t.sessionIndex,
                  mode: OrderingMode.desc,
                ),
                (t) => OrderingTerm(
                  expression: t.updatedAt,
                  mode: OrderingMode.desc,
                ),
              ]))
            .get();
    return rows.map(_fromRow).toList();
  }

  Future<List<MemoryEntry>> getAllEntries() async {
    final rows = await _db.select(_db.memoryEntries).get();
    return rows.map(_fromRow).toList();
  }

  Future<void> save(MemoryEntry entry) async {
    await _db
        .into(_db.memoryEntries)
        .insertOnConflictUpdate(
          MemoryEntriesCompanion.insert(
            id: entry.id,
            scopeId: entry.scopeId,
            kind: entry.kind.name,
            title: entry.title,
            body: entry.body,
            keywordsJson: jsonEncode(entry.keywords),
            sessionIndex: Value(entry.sessionIndex),
            editedByUser: Value(entry.editedByUser),
            updatedAt: entry.updatedAt,
          ),
        );
    await _db.clearTombstone('memory_entries', entry.id);
  }

  /// Inserts or updates [incoming] entries without overwriting user-edited facts (`RF-BRM-022`).
  Future<void> upsertPreservingUserEdits(List<MemoryEntry> incoming) async {
    if (incoming.isEmpty) return;
    final scopeId = incoming.first.scopeId;
    final existing = await getByScope(scopeId);

    for (final entry in incoming) {
      final normTitle = normalizeForSearch(entry.title);
      final match = existing
          .where(
            (e) =>
                e.kind == entry.kind &&
                normalizeForSearch(e.title) == normTitle,
          )
          .firstOrNull;
      if (match != null && match.editedByUser) {
        continue;
      }
      if (match != null) {
        await save(
          match.copyWith(
            body: entry.body,
            keywords: entry.keywords,
            sessionIndex: entry.sessionIndex,
            updatedAt: entry.updatedAt,
          ),
        );
      } else {
        await save(entry);
      }
    }
  }

  Future<void> delete(String id, {bool recordTombstone = true}) async {
    await (_db.delete(_db.memoryEntries)..where((t) => t.id.equals(id))).go();
    if (recordTombstone) {
      await _db.recordTombstone('memory_entries', id);
    }
  }

  Future<void> deleteByScope(
    String scopeId, {
    bool recordTombstone = true,
  }) async {
    if (recordTombstone) {
      final rows = await getByScope(scopeId);
      for (final row in rows) {
        await _db.recordTombstone('memory_entries', row.id);
      }
    }
    await (_db.delete(
      _db.memoryEntries,
    )..where((t) => t.scopeId.equals(scopeId))).go();
  }

  MemoryEntry _fromRow(MemoryEntryRow row) {
    final kwList = <String>[];
    try {
      final decoded = jsonDecode(row.keywordsJson);
      if (decoded is List<Object?>) {
        for (final k in decoded) {
          if (k is String && k.trim().isNotEmpty) kwList.add(k.trim());
        }
      }
    } on Object {
      // Ignore malformed keyword lists gracefully.
    }
    return MemoryEntry(
      id: row.id,
      scopeId: row.scopeId,
      kind: MemoryEntryKind.parse(row.kind),
      title: row.title,
      body: row.body,
      keywords: kwList,
      sessionIndex: row.sessionIndex,
      editedByUser: row.editedByUser,
      updatedAt: row.updatedAt,
    );
  }
}

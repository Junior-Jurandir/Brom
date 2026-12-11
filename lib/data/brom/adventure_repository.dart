import 'dart:convert';

import 'package:brom/data/db/app_database.dart';
import 'package:brom_ai/brom_ai.dart';
import 'package:drift/drift.dart';

/// Lightweight summary row for listing saved Brom adventures.
class AdventureSummary {
  const AdventureSummary({
    required this.id,
    required this.title,
    required this.mode,
    required this.characterId,
    this.campaignId,
    this.sessionNumber = 1,
    required this.status,
    required this.turnCount,
    required this.totalTokens,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String mode;
  final String characterId;
  final String? campaignId;
  final int sessionNumber;
  final AdventureStatus status;
  final int turnCount;
  final int totalTokens;
  final DateTime updatedAt;
}

/// Local SQLite persistence for Brom adventures (`RF-BRM-010`, `RF-BRM-020`).
class AdventureRepository {
  AdventureRepository(this._db);

  final AppDatabase _db;

  Stream<List<AdventureSummary>> watchAll() {
    final query = _db.select(_db.adventures)
      ..orderBy([
        (t) => OrderingTerm(expression: t.updatedAt, mode: OrderingMode.desc),
      ]);
    return query.watch().map((rows) {
      return rows.map((r) {
        final doc = _decode(r.documentJson);
        return AdventureSummary(
          id: r.id,
          title: r.title,
          mode: r.mode,
          characterId: r.characterId,
          campaignId: r.campaignId,
          sessionNumber: doc?.sessionNumber ?? 1,
          status: r.status == AdventureStatus.completed.name
              ? AdventureStatus.completed
              : AdventureStatus.active,
          turnCount: doc?.turns.length ?? 0,
          totalTokens: doc?.totalTokens ?? 0,
          updatedAt: r.updatedAt,
        );
      }).toList();
    });
  }

  Stream<AdventureDocument?> watchById(String id) {
    final query = _db.select(_db.adventures)..where((t) => t.id.equals(id));
    return query.watchSingleOrNull().map((r) {
      if (r == null) return null;
      return _decode(r.documentJson);
    });
  }

  Stream<AdventureDocument?> watchByCampaignId(String campaignId) {
    final query = _db.select(_db.adventures)
      ..where((t) => t.campaignId.equals(campaignId))
      ..orderBy([
        (t) => OrderingTerm(expression: t.updatedAt, mode: OrderingMode.desc),
      ])
      ..limit(1);
    return query.watchSingleOrNull().map((r) {
      if (r == null) return null;
      return _decode(r.documentJson);
    });
  }

  Future<AdventureDocument?> getByCampaignId(String campaignId) async {
    final row =
        await (_db.select(_db.adventures)
              ..where((t) => t.campaignId.equals(campaignId))
              ..orderBy([
                (t) => OrderingTerm(
                  expression: t.updatedAt,
                  mode: OrderingMode.desc,
                ),
              ])
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return null;
    return _decode(row.documentJson);
  }

  Future<AdventureDocument?> getById(String id) async {
    final row = await (_db.select(
      _db.adventures,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    return _decode(row.documentJson);
  }

  Future<List<AdventureDocument>> getAllDocuments() async {
    final rows = await _db.select(_db.adventures).get();
    return [for (final r in rows) ?_decode(r.documentJson)];
  }

  Future<void> save(AdventureDocument doc) async {
    await _db
        .into(_db.adventures)
        .insertOnConflictUpdate(
          AdventuresCompanion.insert(
            id: doc.id,
            mode: Value(doc.mode),
            title: doc.title,
            characterId: doc.characterId,
            campaignId: Value(doc.campaignId),
            status: doc.status.name,
            documentJson: jsonEncode(doc.toJson()),
            updatedAt: doc.updatedAt,
          ),
        );
    await _db.clearTombstone('adventures', doc.id);
  }

  Future<void> delete(String id, {bool recordTombstone = true}) async {
    await (_db.delete(_db.adventures)..where((t) => t.id.equals(id))).go();
    if (recordTombstone) {
      await _db.recordTombstone('adventures', id);
    }
  }

  AdventureDocument? _decode(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, Object?>) {
        return AdventureDocument.fromJson(Map<String, dynamic>.from(decoded));
      }
    } on Object {
      return null;
    }
    return null;
  }
}

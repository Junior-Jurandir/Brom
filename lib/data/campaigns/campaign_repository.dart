import 'dart:convert';

import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/data/db/app_database.dart';
import 'package:content_model/content_model.dart';
import 'package:dnd_rules/dnd_rules.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

/// Lightweight campaign summary projected for list and dashboard views.
class CampaignSummary {
  const CampaignSummary({
    required this.id,
    required this.name,
    required this.gmName,
    required this.gmIsBrom,
    required this.status,
    required this.characterCount,
    required this.referenceCount,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String gmName;
  final bool gmIsBrom;
  final CampaignStatus status;
  final int characterCount;
  final int referenceCount;
  final DateTime updatedAt;
}

/// Local SQLite CRUD repository for campaigns, session logs, and notes (`RF-CAM-001`..`005`).
class CampaignRepository {
  CampaignRepository(this._db);

  final AppDatabase _db;
  static const Uuid _uuid = Uuid();

  Stream<List<CampaignSummary>> watchAll() {
    final query = _db.select(_db.campaigns)
      ..orderBy([
        (t) => OrderingTerm(expression: t.updatedAt, mode: OrderingMode.desc),
        (t) => OrderingTerm(expression: t.name),
      ]);
    return query.watch().map(
      (rows) => rows.map(_decodeRow).whereType<CampaignDocument>().map((doc) {
        return CampaignSummary(
          id: doc.id,
          name: doc.name,
          gmName: doc.gmName,
          gmIsBrom: doc.gmIsBrom,
          status: doc.status,
          characterCount: doc.characterIds.length,
          referenceCount: doc.referenceCharacters.length,
          updatedAt: doc.updatedAt,
        );
      }).toList(),
    );
  }

  Future<List<CampaignDocument>> getAllDocuments() async {
    final rows =
        await (_db.select(_db.campaigns)..orderBy([
              (t) => OrderingTerm(
                expression: t.updatedAt,
                mode: OrderingMode.desc,
              ),
              (t) => OrderingTerm(expression: t.name),
            ]))
            .get();
    return rows.map(_decodeRow).whereType<CampaignDocument>().toList();
  }

  Stream<CampaignDocument?> watchById(String id) {
    final query = _db.select(_db.campaigns)..where((t) => t.id.equals(id));
    return query.watchSingleOrNull().map(_decodeRow);
  }

  Future<CampaignDocument?> getById(String id) async {
    final row = await (_db.select(
      _db.campaigns,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return _decodeRow(row);
  }

  Future<void> save(CampaignDocument doc) async {
    await _db.transaction(() async {
      await _db
          .into(_db.campaigns)
          .insertOnConflictUpdate(
            CampaignsCompanion.insert(
              id: doc.id,
              name: doc.name,
              status: doc.status.name,
              documentJson: jsonEncode(doc.toJson()),
              updatedAt: doc.updatedAt,
            ),
          );
      await (_db.delete(
        _db.campaignCharacters,
      )..where((t) => t.campaignId.equals(doc.id))).go();
      for (final charId in doc.characterIds.toSet()) {
        await _db
            .into(_db.campaignCharacters)
            .insert(
              CampaignCharactersCompanion.insert(
                campaignId: doc.id,
                characterId: charId,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
      await _db.clearTombstone('campaigns', doc.id);
    });
    await _markLocalChange();
  }

  Future<void> delete(String id, {bool recordTombstone = true}) async {
    await _db.transaction(() async {
      await (_db.delete(
        _db.campaignNotes,
      )..where((t) => t.campaignId.equals(id))).go();
      await (_db.delete(
        _db.sessionLogs,
      )..where((t) => t.campaignId.equals(id))).go();
      await (_db.delete(
        _db.campaignCharacters,
      )..where((t) => t.campaignId.equals(id))).go();
      await (_db.delete(_db.campaigns)..where((t) => t.id.equals(id))).go();
    });
    if (recordTombstone) {
      await _db.recordTombstone('campaigns', id);
    }
    await _markLocalChange();
  }

  Future<void> linkCharacter(String campaignId, String characterId) async {
    final doc = await getById(campaignId);
    if (doc == null || doc.characterIds.contains(characterId)) return;
    await save(
      doc.copyWith(
        characterIds: [...doc.characterIds, characterId],
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> unlinkCharacter(String campaignId, String characterId) async {
    final doc = await getById(campaignId);
    if (doc == null) return;
    await save(
      doc.copyWith(
        characterIds: doc.characterIds
            .where((id) => id != characterId)
            .toList(),
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> addReferenceCharacter(
    String campaignId,
    CharacterDocument snapshot,
  ) async {
    final doc = await getById(campaignId);
    if (doc == null) return;
    final filtered = doc.referenceCharacters
        .where((c) => c.id != snapshot.id)
        .toList();
    await save(
      doc.copyWith(
        referenceCharacters: [...filtered, snapshot],
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> removeReferenceCharacter(
    String campaignId,
    String snapshotId,
  ) async {
    final doc = await getById(campaignId);
    if (doc == null) return;
    await save(
      doc.copyWith(
        referenceCharacters: doc.referenceCharacters
            .where((c) => c.id != snapshotId)
            .toList(),
        updatedAt: DateTime.now(),
      ),
    );
  }

  Stream<List<CampaignSummary>> watchCampaignsForCharacter(String characterId) {
    final query = _db.select(_db.campaigns).join([
      innerJoin(
        _db.campaignCharacters,
        _db.campaignCharacters.campaignId.equalsExp(_db.campaigns.id),
      ),
    ])..where(_db.campaignCharacters.characterId.equals(characterId));
    return query.watch().map((rows) {
      return rows
          .map((r) => _decodeRow(r.readTable(_db.campaigns)))
          .whereType<CampaignDocument>()
          .map(
            (doc) => CampaignSummary(
              id: doc.id,
              name: doc.name,
              gmName: doc.gmName,
              gmIsBrom: doc.gmIsBrom,
              status: doc.status,
              characterCount: doc.characterIds.length,
              referenceCount: doc.referenceCharacters.length,
              updatedAt: doc.updatedAt,
            ),
          )
          .toList();
    });
  }

  Stream<List<SessionLogDocument>> watchSessions(String campaignId) {
    final query = _db.select(_db.sessionLogs)
      ..where((t) => t.campaignId.equals(campaignId))
      ..orderBy([
        (t) =>
            OrderingTerm(expression: t.sessionNumber, mode: OrderingMode.desc),
        (t) => OrderingTerm(expression: t.sessionDate, mode: OrderingMode.desc),
      ]);
    return query.watch().map(
      (rows) =>
          rows.map(_decodeSessionRow).whereType<SessionLogDocument>().toList(),
    );
  }

  Future<List<SessionLogDocument>> getAllSessions() async {
    final rows = await _db.select(_db.sessionLogs).get();
    return rows.map(_decodeSessionRow).whereType<SessionLogDocument>().toList();
  }

  Future<List<SessionLogDocument>> getSessions(String campaignId) async {
    final rows =
        await (_db.select(_db.sessionLogs)
              ..where((t) => t.campaignId.equals(campaignId))
              ..orderBy([
                (t) => OrderingTerm(
                  expression: t.sessionNumber,
                  mode: OrderingMode.asc,
                ),
              ]))
            .get();
    return rows.map(_decodeSessionRow).whereType<SessionLogDocument>().toList();
  }

  Future<int> nextSessionNumber(String campaignId) async {
    final sessions = await getSessions(campaignId);
    if (sessions.isEmpty) return 1;
    final maxNum = sessions.fold<int>(
      0,
      (prev, s) => s.number > prev ? s.number : prev,
    );
    return maxNum + 1;
  }

  Future<void> saveSession(SessionLogDocument log) async {
    await _db
        .into(_db.sessionLogs)
        .insertOnConflictUpdate(
          SessionLogsCompanion.insert(
            id: log.id,
            campaignId: log.campaignId,
            sessionNumber: log.number,
            sessionDate: log.date,
            title: log.title,
            documentJson: jsonEncode(log.toJson()),
            updatedAt: log.updatedAt,
          ),
        );
    await _db.clearTombstone('session_logs', log.id);
    await _markLocalChange();
  }

  Future<void> deleteSession(String id, {bool recordTombstone = true}) async {
    await (_db.delete(_db.sessionLogs)..where((t) => t.id.equals(id))).go();
    if (recordTombstone) {
      await _db.recordTombstone('session_logs', id);
    }
    await _markLocalChange();
  }

  /// Applies [session]'s XP, coins, and linked compendium loot to [targetCharacterIds] (`RF-CAM-004`).
  Future<int> applySessionRewardsToCharacters({
    required SessionLogDocument session,
    required List<String> targetCharacterIds,
    required CharacterRepository characterRepo,
    required ContentIndex content,
    bool splitCurrencyEvenly = true,
    DateTime? now,
  }) async {
    if (targetCharacterIds.isEmpty) return 0;
    final timestamp = now ?? DateTime.now();
    final targetDocs = <CharacterDocument>[];
    for (final charId in targetCharacterIds) {
      final doc = await characterRepo.getById(charId);
      if (doc != null) targetDocs.add(doc);
    }
    if (targetDocs.isEmpty) return 0;

    final count = targetDocs.length;
    final award = session.currencyAwarded;
    final xpDelta = session.xpAwarded ?? 0;

    for (var i = 0; i < count; i++) {
      var updated = targetDocs[i];
      if (xpDelta > 0) {
        updated = updated.copyWith(
          xp: updated.xp + xpDelta,
          updatedAt: timestamp,
        );
      }

      int share(int total) {
        if (total <= 0) return 0;
        if (!splitCurrencyEvenly || count == 1) return total;
        return (total ~/ count) + (i == 0 ? total % count : 0);
      }

      final addCp = share(award.cp);
      final addSp = share(award.sp);
      final addEp = share(award.ep);
      final addGp = share(award.gp);
      final addPp = share(award.pp);
      if (addCp > 0 || addSp > 0 || addEp > 0 || addGp > 0 || addPp > 0) {
        updated = updated.copyWith(
          currency: updated.currency.copyWith(
            cp: updated.currency.cp + addCp,
            sp: updated.currency.sp + addSp,
            ep: updated.currency.ep + addEp,
            gp: updated.currency.gp + addGp,
            pp: updated.currency.pp + addPp,
          ),
          updatedAt: timestamp,
        );
      }

      for (final loot in session.loot) {
        if (loot.itemRef != null && loot.itemRef!.isNotEmpty) {
          updated = addItemToInventory(
            updated,
            loot.itemRef!,
            entryId: _uuid.v4(),
            qty: loot.qty,
            notes: 'Sessão #${session.number}: ${session.title}',
            now: timestamp,
          );
        }
      }

      await characterRepo.save(
        updated,
        summary: buildCharacterSummary(updated, content),
      );
    }

    await saveSession(
      session.copyWith(rewardsApplied: true, updatedAt: timestamp),
    );
    return count;
  }

  Stream<List<CampaignNoteDocument>> watchNotes(String campaignId) {
    final query = _db.select(_db.campaignNotes)
      ..where((t) => t.campaignId.equals(campaignId))
      ..orderBy([
        (t) => OrderingTerm(expression: t.updatedAt, mode: OrderingMode.desc),
        (t) => OrderingTerm(expression: t.title),
      ]);
    return query.watch().map(
      (rows) =>
          rows.map(_decodeNoteRow).whereType<CampaignNoteDocument>().toList(),
    );
  }

  Future<List<CampaignNoteDocument>> getAllNotes() async {
    final rows = await _db.select(_db.campaignNotes).get();
    return rows.map(_decodeNoteRow).whereType<CampaignNoteDocument>().toList();
  }

  Future<List<CampaignNoteDocument>> getNotes(String campaignId) async {
    final rows =
        await (_db.select(_db.campaignNotes)
              ..where((t) => t.campaignId.equals(campaignId))
              ..orderBy([(t) => OrderingTerm(expression: t.title)]))
            .get();
    return rows.map(_decodeNoteRow).whereType<CampaignNoteDocument>().toList();
  }

  Future<void> saveNote(CampaignNoteDocument note) async {
    await _db
        .into(_db.campaignNotes)
        .insertOnConflictUpdate(
          CampaignNotesCompanion.insert(
            id: note.id,
            campaignId: note.campaignId,
            kind: note.kind.name,
            title: note.title,
            documentJson: jsonEncode(note.toJson()),
            updatedAt: note.updatedAt,
          ),
        );
    await _db.clearTombstone('campaign_notes', note.id);
    await _markLocalChange();
  }

  Future<void> deleteNote(String id, {bool recordTombstone = true}) async {
    await (_db.delete(_db.campaignNotes)..where((t) => t.id.equals(id))).go();
    if (recordTombstone) {
      await _db.recordTombstone('campaign_notes', id);
    }
    await _markLocalChange();
  }

  Future<void> _markLocalChange() {
    return _db.setSetting(
      CharacterRepository.lastLocalChangeSettingKey,
      DateTime.now().toIso8601String(),
    );
  }

  CampaignDocument? _decodeRow(Campaign? row) {
    if (row == null) return null;
    final decoded = jsonDecode(row.documentJson) as Map<String, Object?>;
    return CampaignDocument.fromJson(Map<String, dynamic>.from(decoded));
  }

  SessionLogDocument? _decodeSessionRow(SessionLog? row) {
    if (row == null) return null;
    final decoded = jsonDecode(row.documentJson) as Map<String, Object?>;
    return SessionLogDocument.fromJson(Map<String, dynamic>.from(decoded));
  }

  CampaignNoteDocument? _decodeNoteRow(CampaignNote? row) {
    if (row == null) return null;
    final decoded = jsonDecode(row.documentJson) as Map<String, Object?>;
    return CampaignNoteDocument.fromJson(Map<String, dynamic>.from(decoded));
  }
}

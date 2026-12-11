import 'dart:convert';

import 'package:brom/data/db/app_database.dart';
import 'package:drift/drift.dart';

/// Single persisted turn inside a Brom Conselheiro consultation (`RF-BRM-018`).
class AdvisorTurnRecord {
  const AdvisorTurnRecord({
    required this.isUser,
    required this.content,
    this.toolsUsed = const [],
    this.suggestions = const [],
    required this.createdAt,
  });

  final bool isUser;
  final String content;
  final List<String> toolsUsed;
  final List<String> suggestions;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'isUser': isUser,
    'content': content,
    'toolsUsed': toolsUsed,
    'suggestions': suggestions,
    'createdAt': createdAt.toIso8601String(),
  };

  factory AdvisorTurnRecord.fromJson(Map<String, dynamic> json) {
    return AdvisorTurnRecord(
      isUser: (json['isUser'] as bool?) ?? false,
      content: (json['content'] as String?) ?? '',
      toolsUsed: [
        if (json['toolsUsed'] is List<Object?>)
          for (final t in json['toolsUsed']! as List<Object?>)
            if (t is String) t,
      ],
      suggestions: [
        if (json['suggestions'] is List<Object?>)
          for (final s in json['suggestions']! as List<Object?>)
            if (s is String) s,
      ],
      createdAt:
          DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}

class AdvisorThreadSummary {
  const AdvisorThreadSummary({
    required this.id,
    required this.title,
    this.characterId,
    this.campaignId,
    required this.messageCount,
    required this.totalTokens,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String? characterId;
  final String? campaignId;
  final int messageCount;
  final int totalTokens;
  final DateTime updatedAt;
}

class AdvisorThreadDocument {
  const AdvisorThreadDocument({
    required this.id,
    required this.title,
    this.characterId,
    this.campaignId,
    required this.messages,
    this.totalInputTokens = 0,
    this.totalOutputTokens = 0,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String? characterId;
  final String? campaignId;
  final List<AdvisorTurnRecord> messages;
  final int totalInputTokens;
  final int totalOutputTokens;
  final DateTime updatedAt;

  int get totalTokens => totalInputTokens + totalOutputTokens;

  AdvisorThreadDocument copyWith({
    String? title,
    String? characterId,
    bool clearCharacterId = false,
    String? campaignId,
    bool clearCampaignId = false,
    List<AdvisorTurnRecord>? messages,
    int? totalInputTokens,
    int? totalOutputTokens,
    DateTime? updatedAt,
  }) {
    return AdvisorThreadDocument(
      id: id,
      title: title ?? this.title,
      characterId: clearCharacterId ? null : (characterId ?? this.characterId),
      campaignId: clearCampaignId ? null : (campaignId ?? this.campaignId),
      messages: messages ?? this.messages,
      totalInputTokens: totalInputTokens ?? this.totalInputTokens,
      totalOutputTokens: totalOutputTokens ?? this.totalOutputTokens,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Local SQLite persistence for Brom Conselheiro consultations (`RF-BRM-018`).
class AdvisorRepository {
  AdvisorRepository(this._db);

  final AppDatabase _db;

  Stream<List<AdvisorThreadSummary>> watchAll() {
    final query = _db.select(_db.advisorThreads)
      ..orderBy([
        (t) => OrderingTerm(expression: t.updatedAt, mode: OrderingMode.desc),
      ]);
    return query.watch().map((rows) {
      return rows.map((r) {
        final decoded = _decodeMessages(r.messagesJson);
        return AdvisorThreadSummary(
          id: r.id,
          title: r.title,
          characterId: r.characterId,
          campaignId: r.campaignId,
          messageCount: decoded.length,
          totalTokens: r.totalInputTokens + r.totalOutputTokens,
          updatedAt: r.updatedAt,
        );
      }).toList();
    });
  }

  Stream<AdvisorThreadDocument?> watchById(String id) {
    final query = _db.select(_db.advisorThreads)..where((t) => t.id.equals(id));
    return query.watchSingleOrNull().map(_decodeRow);
  }

  Future<AdvisorThreadDocument?> getById(String id) async {
    final row = await (_db.select(
      _db.advisorThreads,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return _decodeRow(row);
  }

  Future<List<AdvisorThreadDocument>> getAllThreads() async {
    final rows = await _db.select(_db.advisorThreads).get();
    return rows.map(_decodeRow).whereType<AdvisorThreadDocument>().toList();
  }

  Future<void> save(AdvisorThreadDocument doc) async {
    await _db
        .into(_db.advisorThreads)
        .insertOnConflictUpdate(
          AdvisorThreadsCompanion.insert(
            id: doc.id,
            title: doc.title,
            characterId: Value(doc.characterId),
            campaignId: Value(doc.campaignId),
            messagesJson: jsonEncode(
              doc.messages.map((m) => m.toJson()).toList(),
            ),
            totalInputTokens: Value(doc.totalInputTokens),
            totalOutputTokens: Value(doc.totalOutputTokens),
            updatedAt: doc.updatedAt,
          ),
        );
    await _db.clearTombstone('advisor_threads', doc.id);
  }

  Future<void> delete(String id, {bool recordTombstone = true}) async {
    await (_db.delete(_db.advisorThreads)..where((t) => t.id.equals(id))).go();
    if (recordTombstone) {
      await _db.recordTombstone('advisor_threads', id);
    }
  }

  AdvisorThreadDocument? _decodeRow(AdvisorThread? row) {
    if (row == null) return null;
    return AdvisorThreadDocument(
      id: row.id,
      title: row.title,
      characterId: row.characterId,
      campaignId: row.campaignId,
      messages: _decodeMessages(row.messagesJson),
      totalInputTokens: row.totalInputTokens,
      totalOutputTokens: row.totalOutputTokens,
      updatedAt: row.updatedAt,
    );
  }

  List<AdvisorTurnRecord> _decodeMessages(String raw) {
    try {
      final list = jsonDecode(raw) as List<Object?>;
      return list
          .whereType<Map<String, Object?>>()
          .map((m) => AdvisorTurnRecord.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    } on Object {
      return const [];
    }
  }
}

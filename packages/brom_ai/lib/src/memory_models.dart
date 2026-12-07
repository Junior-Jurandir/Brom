import 'package:content_model/content_model.dart';

/// Category of persisted campaign memory entry (`docs/tecnico/02-modelo-de-dados.md` §6).
enum MemoryEntryKind {
  chronicle('Crônica'),
  npc('PNJ'),
  location('Local'),
  faction('Facção'),
  quest('Missão'),
  fact('Fato');

  const MemoryEntryKind(this.ptBr);

  final String ptBr;

  static MemoryEntryKind parse(String? raw) {
    final norm = normalizeForSearch(raw ?? '');
    return switch (norm) {
      'chronicle' || 'cronica' => MemoryEntryKind.chronicle,
      'npc' || 'pnj' => MemoryEntryKind.npc,
      'location' || 'local' => MemoryEntryKind.location,
      'faction' || 'faccao' => MemoryEntryKind.faction,
      'quest' || 'missao' => MemoryEntryKind.quest,
      _ => MemoryEntryKind.fact,
    };
  }
}

/// Long-term memory record stored for Brom campaigns (`RF-BRM-021`, `RF-BRM-022`).
class MemoryEntry {
  const MemoryEntry({
    required this.id,
    required this.scopeId,
    required this.kind,
    required this.title,
    required this.body,
    this.keywords = const [],
    this.sessionIndex = 1,
    this.editedByUser = false,
    required this.updatedAt,
  });

  final String id;
  final String scopeId;
  final MemoryEntryKind kind;
  final String title;
  final String body;
  final List<String> keywords;
  final int sessionIndex;
  final bool editedByUser;
  final DateTime updatedAt;

  MemoryEntry copyWith({
    MemoryEntryKind? kind,
    String? title,
    String? body,
    List<String>? keywords,
    int? sessionIndex,
    bool? editedByUser,
    DateTime? updatedAt,
  }) {
    return MemoryEntry(
      id: id,
      scopeId: scopeId,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      body: body ?? this.body,
      keywords: keywords ?? this.keywords,
      sessionIndex: sessionIndex ?? this.sessionIndex,
      editedByUser: editedByUser ?? this.editedByUser,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'scopeId': scopeId,
    'kind': kind.name,
    'title': title,
    'body': body,
    'keywords': keywords,
    'sessionIndex': sessionIndex,
    'editedByUser': editedByUser,
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory MemoryEntry.fromJson(Map<String, dynamic> json) {
    final kwRaw = json['keywords'];
    return MemoryEntry(
      id: (json['id'] as String?) ?? 'mem_1',
      scopeId: (json['scopeId'] as String?) ?? '',
      kind: MemoryEntryKind.parse(json['kind'] as String?),
      title: (json['title'] as String?) ?? '',
      body: (json['body'] as String?) ?? '',
      keywords: [
        if (kwRaw is List<Object?>)
          for (final item in kwRaw)
            if (item is String && item.trim().isNotEmpty) item.trim(),
      ],
      sessionIndex: (json['sessionIndex'] as num?)?.toInt() ?? 1,
      editedByUser: (json['editedByUser'] as bool?) ?? false,
      updatedAt:
          DateTime.tryParse((json['updatedAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}

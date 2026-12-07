import 'package:content_model/src/character_document.dart';
import 'package:content_model/src/currency.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'campaign_models.freezed.dart';
part 'campaign_models.g.dart';

@JsonEnum()
enum CampaignStatus {
  active('Ativa'),
  paused('Pausada'),
  completed('Concluída');

  const CampaignStatus(this.ptBr);

  final String ptBr;
}

@JsonEnum()
enum CampaignNoteKind {
  npc('PNJ'),
  location('Local'),
  quest('Missão'),
  faction('Facção'),
  note('Nota');

  const CampaignNoteKind(this.ptBr);

  final String ptBr;
}

@JsonEnum()
enum QuestStatus {
  open('Aberta'),
  completed('Concluída'),
  failed('Fracassada');

  const QuestStatus(this.ptBr);

  final String ptBr;
}

@freezed
abstract class SessionLootEntry with _$SessionLootEntry {
  const factory SessionLootEntry({
    String? itemRef,
    required String label,
    @Default(1) int qty,
  }) = _SessionLootEntry;

  factory SessionLootEntry.fromJson(Map<String, dynamic> json) =>
      _$SessionLootEntryFromJson(json);
}

/// Persisted campaign header, active packs, linked local heroes, and read-only reference sheets (`RF-CAM-001`..`003`).
@freezed
abstract class CampaignDocument with _$CampaignDocument {
  const factory CampaignDocument({
    required String id,
    @Default(1) int schemaVersion,
    required String name,
    @Default('') String synopsis,
    @Default('') String gmName,
    @Default(false) bool gmIsBrom,
    @Default(<String>['srd-5.1']) List<String> sources,
    @Default(CampaignStatus.active) CampaignStatus status,
    String? coverImageBase64,
    @Default(<String>[]) List<String> characterIds,
    @Default(<CharacterDocument>[]) List<CharacterDocument> referenceCharacters,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _CampaignDocument;

  factory CampaignDocument.fromJson(Map<String, dynamic> json) =>
      _$CampaignDocumentFromJson(json);
}

/// Session diary entry with XP, coins, and loot (`RF-CAM-004`).
@freezed
abstract class SessionLogDocument with _$SessionLogDocument {
  const factory SessionLogDocument({
    required String id,
    required String campaignId,
    required int number,
    required DateTime date,
    required String title,
    @Default('') String summary,
    int? xpAwarded,
    @Default(Currency()) Currency currencyAwarded,
    @Default(<SessionLootEntry>[]) List<SessionLootEntry> loot,
    @Default(false) bool rewardsApplied,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _SessionLogDocument;

  factory SessionLogDocument.fromJson(Map<String, dynamic> json) =>
      _$SessionLogDocumentFromJson(json);
}

/// Structured campaign record for NPCs, locations, quests, factions, and free notes (`RF-CAM-005`).
@freezed
abstract class CampaignNoteDocument with _$CampaignNoteDocument {
  const factory CampaignNoteDocument({
    required String id,
    required String campaignId,
    required CampaignNoteKind kind,
    required String title,
    @Default('') String body,
    QuestStatus? questStatus,
    @Default(<String>[]) List<String> tags,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _CampaignNoteDocument;

  factory CampaignNoteDocument.fromJson(Map<String, dynamic> json) =>
      _$CampaignNoteDocumentFromJson(json);
}

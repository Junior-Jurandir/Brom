// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'campaign_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SessionLootEntry _$SessionLootEntryFromJson(Map<String, dynamic> json) =>
    _SessionLootEntry(
      itemRef: json['itemRef'] as String?,
      label: json['label'] as String,
      qty: (json['qty'] as num?)?.toInt() ?? 1,
    );

Map<String, dynamic> _$SessionLootEntryToJson(_SessionLootEntry instance) =>
    <String, dynamic>{
      'itemRef': instance.itemRef,
      'label': instance.label,
      'qty': instance.qty,
    };

_CampaignDocument _$CampaignDocumentFromJson(
  Map<String, dynamic> json,
) => _CampaignDocument(
  id: json['id'] as String,
  schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 1,
  name: json['name'] as String,
  synopsis: json['synopsis'] as String? ?? '',
  gmName: json['gmName'] as String? ?? '',
  gmIsBrom: json['gmIsBrom'] as bool? ?? false,
  sources:
      (json['sources'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>['srd-5.1'],
  status:
      $enumDecodeNullable(_$CampaignStatusEnumMap, json['status']) ??
      CampaignStatus.active,
  coverImageBase64: json['coverImageBase64'] as String?,
  characterIds:
      (json['characterIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  referenceCharacters:
      (json['referenceCharacters'] as List<dynamic>?)
          ?.map((e) => CharacterDocument.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <CharacterDocument>[],
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$CampaignDocumentToJson(_CampaignDocument instance) =>
    <String, dynamic>{
      'id': instance.id,
      'schemaVersion': instance.schemaVersion,
      'name': instance.name,
      'synopsis': instance.synopsis,
      'gmName': instance.gmName,
      'gmIsBrom': instance.gmIsBrom,
      'sources': instance.sources,
      'status': _$CampaignStatusEnumMap[instance.status]!,
      'coverImageBase64': instance.coverImageBase64,
      'characterIds': instance.characterIds,
      'referenceCharacters': instance.referenceCharacters,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$CampaignStatusEnumMap = {
  CampaignStatus.active: 'active',
  CampaignStatus.paused: 'paused',
  CampaignStatus.completed: 'completed',
};

_SessionLogDocument _$SessionLogDocumentFromJson(Map<String, dynamic> json) =>
    _SessionLogDocument(
      id: json['id'] as String,
      campaignId: json['campaignId'] as String,
      number: (json['number'] as num).toInt(),
      date: DateTime.parse(json['date'] as String),
      title: json['title'] as String,
      summary: json['summary'] as String? ?? '',
      xpAwarded: (json['xpAwarded'] as num?)?.toInt(),
      currencyAwarded: json['currencyAwarded'] == null
          ? const Currency()
          : Currency.fromJson(json['currencyAwarded'] as Map<String, dynamic>),
      loot:
          (json['loot'] as List<dynamic>?)
              ?.map((e) => SessionLootEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <SessionLootEntry>[],
      rewardsApplied: json['rewardsApplied'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$SessionLogDocumentToJson(_SessionLogDocument instance) =>
    <String, dynamic>{
      'id': instance.id,
      'campaignId': instance.campaignId,
      'number': instance.number,
      'date': instance.date.toIso8601String(),
      'title': instance.title,
      'summary': instance.summary,
      'xpAwarded': instance.xpAwarded,
      'currencyAwarded': instance.currencyAwarded,
      'loot': instance.loot,
      'rewardsApplied': instance.rewardsApplied,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

_CampaignNoteDocument _$CampaignNoteDocumentFromJson(
  Map<String, dynamic> json,
) => _CampaignNoteDocument(
  id: json['id'] as String,
  campaignId: json['campaignId'] as String,
  kind: $enumDecode(_$CampaignNoteKindEnumMap, json['kind']),
  title: json['title'] as String,
  body: json['body'] as String? ?? '',
  questStatus: $enumDecodeNullable(_$QuestStatusEnumMap, json['questStatus']),
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$CampaignNoteDocumentToJson(
  _CampaignNoteDocument instance,
) => <String, dynamic>{
  'id': instance.id,
  'campaignId': instance.campaignId,
  'kind': _$CampaignNoteKindEnumMap[instance.kind]!,
  'title': instance.title,
  'body': instance.body,
  'questStatus': _$QuestStatusEnumMap[instance.questStatus],
  'tags': instance.tags,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};

const _$CampaignNoteKindEnumMap = {
  CampaignNoteKind.npc: 'npc',
  CampaignNoteKind.location: 'location',
  CampaignNoteKind.quest: 'quest',
  CampaignNoteKind.faction: 'faction',
  CampaignNoteKind.note: 'note',
};

const _$QuestStatusEnumMap = {
  QuestStatus.open: 'open',
  QuestStatus.completed: 'completed',
  QuestStatus.failed: 'failed',
};

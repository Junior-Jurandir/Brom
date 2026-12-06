// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'spell_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CastingTime _$CastingTimeFromJson(Map<String, dynamic> json) => _CastingTime(
  amount: (json['amount'] as num?)?.toInt() ?? 1,
  unit: $enumDecode(_$CastingTimeUnitEnumMap, json['unit']),
  reactionTrigger: json['reactionTrigger'] as String?,
);

Map<String, dynamic> _$CastingTimeToJson(_CastingTime instance) =>
    <String, dynamic>{
      'amount': instance.amount,
      'unit': _$CastingTimeUnitEnumMap[instance.unit]!,
      'reactionTrigger': instance.reactionTrigger,
    };

const _$CastingTimeUnitEnumMap = {
  CastingTimeUnit.action: 'action',
  CastingTimeUnit.bonusAction: 'bonusAction',
  CastingTimeUnit.reaction: 'reaction',
  CastingTimeUnit.minute: 'minute',
  CastingTimeUnit.hour: 'hour',
  CastingTimeUnit.special: 'special',
};

_SpellRange _$SpellRangeFromJson(Map<String, dynamic> json) => _SpellRange(
  type: $enumDecode(_$SpellRangeTypeEnumMap, json['type']),
  distanceFt: (json['distanceFt'] as num?)?.toInt(),
  raw: json['raw'] as String?,
);

Map<String, dynamic> _$SpellRangeToJson(_SpellRange instance) =>
    <String, dynamic>{
      'type': _$SpellRangeTypeEnumMap[instance.type]!,
      'distanceFt': instance.distanceFt,
      'raw': instance.raw,
    };

const _$SpellRangeTypeEnumMap = {
  SpellRangeType.self: 'self',
  SpellRangeType.touch: 'touch',
  SpellRangeType.ranged: 'ranged',
  SpellRangeType.sight: 'sight',
  SpellRangeType.unlimited: 'unlimited',
  SpellRangeType.special: 'special',
};

_SpellComponents _$SpellComponentsFromJson(Map<String, dynamic> json) =>
    _SpellComponents(
      v: json['v'] as bool? ?? false,
      s: json['s'] as bool? ?? false,
      m: json['m'] as bool? ?? false,
      material: json['material'] as String?,
    );

Map<String, dynamic> _$SpellComponentsToJson(_SpellComponents instance) =>
    <String, dynamic>{
      'v': instance.v,
      's': instance.s,
      'm': instance.m,
      'material': instance.material,
    };

_SpellDuration _$SpellDurationFromJson(Map<String, dynamic> json) =>
    _SpellDuration(
      type: $enumDecode(_$SpellDurationTypeEnumMap, json['type']),
      amount: (json['amount'] as num?)?.toInt(),
      unit: $enumDecodeNullable(_$DurationUnitEnumMap, json['unit']),
      concentration: json['concentration'] as bool? ?? false,
      raw: json['raw'] as String?,
    );

Map<String, dynamic> _$SpellDurationToJson(_SpellDuration instance) =>
    <String, dynamic>{
      'type': _$SpellDurationTypeEnumMap[instance.type]!,
      'amount': instance.amount,
      'unit': _$DurationUnitEnumMap[instance.unit],
      'concentration': instance.concentration,
      'raw': instance.raw,
    };

const _$SpellDurationTypeEnumMap = {
  SpellDurationType.instant: 'instant',
  SpellDurationType.timed: 'timed',
  SpellDurationType.untilDispelled: 'untilDispelled',
  SpellDurationType.special: 'special',
};

const _$DurationUnitEnumMap = {
  DurationUnit.round: 'round',
  DurationUnit.minute: 'minute',
  DurationUnit.hour: 'hour',
  DurationUnit.day: 'day',
};

_SpellEntry _$SpellEntryFromJson(Map<String, dynamic> json) => _SpellEntry(
  id: json['id'] as String,
  source: json['source'] as String,
  isCustom: json['isCustom'] as bool? ?? false,
  name: LocalizedText.fromJson(json['name'] as Map<String, dynamic>),
  level: (json['level'] as num).toInt(),
  school: $enumDecode(_$SpellSchoolEnumMap, json['school']),
  castingTime: CastingTime.fromJson(
    json['castingTime'] as Map<String, dynamic>,
  ),
  range: SpellRange.fromJson(json['range'] as Map<String, dynamic>),
  components: SpellComponents.fromJson(
    json['components'] as Map<String, dynamic>,
  ),
  duration: SpellDuration.fromJson(json['duration'] as Map<String, dynamic>),
  ritual: json['ritual'] as bool? ?? false,
  classes:
      (json['classes'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  description: LocalizedText.fromJson(
    json['description'] as Map<String, dynamic>,
  ),
  higherLevels: json['higherLevels'] == null
      ? null
      : LocalizedText.fromJson(json['higherLevels'] as Map<String, dynamic>),
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
);

Map<String, dynamic> _$SpellEntryToJson(_SpellEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'source': instance.source,
      'isCustom': instance.isCustom,
      'name': instance.name,
      'level': instance.level,
      'school': _$SpellSchoolEnumMap[instance.school]!,
      'castingTime': instance.castingTime,
      'range': instance.range,
      'components': instance.components,
      'duration': instance.duration,
      'ritual': instance.ritual,
      'classes': instance.classes,
      'description': instance.description,
      'higherLevels': instance.higherLevels,
      'tags': instance.tags,
    };

const _$SpellSchoolEnumMap = {
  SpellSchool.abjuration: 'abjuration',
  SpellSchool.conjuration: 'conjuration',
  SpellSchool.divination: 'divination',
  SpellSchool.enchantment: 'enchantment',
  SpellSchool.evocation: 'evocation',
  SpellSchool.illusion: 'illusion',
  SpellSchool.necromancy: 'necromancy',
  SpellSchool.transmutation: 'transmutation',
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feature_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FeatureEffect _$FeatureEffectFromJson(Map<String, dynamic> json) =>
    _FeatureEffect(
      kind: $enumDecode(_$FeatureEffectKindEnumMap, json['kind']),
      formula: json['formula'] as String?,
      when: json['when'] as String?,
      allowShield: json['allowShield'] as bool? ?? true,
      intValue: (json['intValue'] as num?)?.toInt(),
      target: json['target'] as String?,
      note: json['note'] as String?,
    );

Map<String, dynamic> _$FeatureEffectToJson(_FeatureEffect instance) =>
    <String, dynamic>{
      'kind': _$FeatureEffectKindEnumMap[instance.kind]!,
      'formula': instance.formula,
      'when': instance.when,
      'allowShield': instance.allowShield,
      'intValue': instance.intValue,
      'target': instance.target,
      'note': instance.note,
    };

const _$FeatureEffectKindEnumMap = {
  FeatureEffectKind.acFormula: 'acFormula',
  FeatureEffectKind.acBonus: 'acBonus',
  FeatureEffectKind.speedBonus: 'speedBonus',
  FeatureEffectKind.hpPerLevel: 'hpPerLevel',
  FeatureEffectKind.sense: 'sense',
  FeatureEffectKind.resistance: 'resistance',
  FeatureEffectKind.savingThrowBonus: 'savingThrowBonus',
  FeatureEffectKind.attackBonus: 'attackBonus',
  FeatureEffectKind.damageBonus: 'damageBonus',
  FeatureEffectKind.proficiency: 'proficiency',
  FeatureEffectKind.expertise: 'expertise',
  FeatureEffectKind.halfProficiency: 'halfProficiency',
  FeatureEffectKind.abilityMaxBonus: 'abilityMaxBonus',
  FeatureEffectKind.heavyArmorSpeedIgnore: 'heavyArmorSpeedIgnore',
};

_FeatureEntry _$FeatureEntryFromJson(Map<String, dynamic> json) =>
    _FeatureEntry(
      id: json['id'] as String,
      source: json['source'] as String,
      name: LocalizedText.fromJson(json['name'] as Map<String, dynamic>),
      description: LocalizedText.fromJson(
        json['description'] as Map<String, dynamic>,
      ),
      level: (json['level'] as num?)?.toInt(),
      effects:
          (json['effects'] as List<dynamic>?)
              ?.map((e) => FeatureEffect.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <FeatureEffect>[],
    );

Map<String, dynamic> _$FeatureEntryToJson(_FeatureEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'source': instance.source,
      'name': instance.name,
      'description': instance.description,
      'level': instance.level,
      'effects': instance.effects,
    };

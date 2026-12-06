// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'background_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BackgroundEntry _$BackgroundEntryFromJson(Map<String, dynamic> json) =>
    _BackgroundEntry(
      id: json['id'] as String,
      source: json['source'] as String,
      isCustom: json['isCustom'] as bool? ?? false,
      name: LocalizedText.fromJson(json['name'] as Map<String, dynamic>),
      description: LocalizedText.fromJson(
        json['description'] as Map<String, dynamic>,
      ),
      skillProficiencies:
          (json['skillProficiencies'] as List<dynamic>?)
              ?.map((e) => $enumDecode(_$SkillEnumMap, e))
              .toList() ??
          const <Skill>[],
      toolProficiencies:
          (json['toolProficiencies'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      languageChoices: (json['languageChoices'] as num?)?.toInt() ?? 0,
      startingEquipment:
          (json['startingEquipment'] as List<dynamic>?)
              ?.map((e) => EquipmentGrant.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <EquipmentGrant>[],
      startingGoldGp: (json['startingGoldGp'] as num?)?.toInt() ?? 0,
      featureName: LocalizedText.fromJson(
        json['featureName'] as Map<String, dynamic>,
      ),
      featureDescription: LocalizedText.fromJson(
        json['featureDescription'] as Map<String, dynamic>,
      ),
      personalityTraits:
          (json['personalityTraits'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      ideals:
          (json['ideals'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      bonds:
          (json['bonds'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const <String>[],
      flaws:
          (json['flaws'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const <String>[],
    );

Map<String, dynamic> _$BackgroundEntryToJson(_BackgroundEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'source': instance.source,
      'isCustom': instance.isCustom,
      'name': instance.name,
      'description': instance.description,
      'skillProficiencies': instance.skillProficiencies
          .map((e) => _$SkillEnumMap[e]!)
          .toList(),
      'toolProficiencies': instance.toolProficiencies,
      'languageChoices': instance.languageChoices,
      'startingEquipment': instance.startingEquipment,
      'startingGoldGp': instance.startingGoldGp,
      'featureName': instance.featureName,
      'featureDescription': instance.featureDescription,
      'personalityTraits': instance.personalityTraits,
      'ideals': instance.ideals,
      'bonds': instance.bonds,
      'flaws': instance.flaws,
    };

const _$SkillEnumMap = {
  Skill.acrobatics: 'acrobatics',
  Skill.animalHandling: 'animalHandling',
  Skill.arcana: 'arcana',
  Skill.athletics: 'athletics',
  Skill.deception: 'deception',
  Skill.history: 'history',
  Skill.insight: 'insight',
  Skill.intimidation: 'intimidation',
  Skill.investigation: 'investigation',
  Skill.medicine: 'medicine',
  Skill.nature: 'nature',
  Skill.perception: 'perception',
  Skill.performance: 'performance',
  Skill.persuasion: 'persuasion',
  Skill.religion: 'religion',
  Skill.sleightOfHand: 'sleightOfHand',
  Skill.stealth: 'stealth',
  Skill.survival: 'survival',
};

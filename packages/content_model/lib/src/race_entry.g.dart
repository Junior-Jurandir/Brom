// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'race_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SubraceEntry _$SubraceEntryFromJson(Map<String, dynamic> json) =>
    _SubraceEntry(
      id: json['id'] as String,
      raceId: json['raceId'] as String,
      source: json['source'] as String,
      name: LocalizedText.fromJson(json['name'] as Map<String, dynamic>),
      description: LocalizedText.fromJson(
        json['description'] as Map<String, dynamic>,
      ),
      abilityBonuses:
          (json['abilityBonuses'] as Map<String, dynamic>?)?.map(
            (k, e) =>
                MapEntry($enumDecode(_$AbilityEnumMap, k), (e as num).toInt()),
          ) ??
          const <Ability, int>{},
      proficiencies:
          (json['proficiencies'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      languages:
          (json['languages'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      languageChoices: (json['languageChoices'] as num?)?.toInt() ?? 0,
      cantripChoices: (json['cantripChoices'] as num?)?.toInt() ?? 0,
      cantripClassRef: json['cantripClassRef'] as String?,
      traits:
          (json['traits'] as List<dynamic>?)
              ?.map((e) => FeatureEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <FeatureEntry>[],
    );

Map<String, dynamic> _$SubraceEntryToJson(_SubraceEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'raceId': instance.raceId,
      'source': instance.source,
      'name': instance.name,
      'description': instance.description,
      'abilityBonuses': instance.abilityBonuses.map(
        (k, e) => MapEntry(_$AbilityEnumMap[k]!, e),
      ),
      'proficiencies': instance.proficiencies,
      'languages': instance.languages,
      'languageChoices': instance.languageChoices,
      'cantripChoices': instance.cantripChoices,
      'cantripClassRef': instance.cantripClassRef,
      'traits': instance.traits,
    };

const _$AbilityEnumMap = {
  Ability.str: 'str',
  Ability.dex: 'dex',
  Ability.con: 'con',
  Ability.intel: 'int',
  Ability.wis: 'wis',
  Ability.cha: 'cha',
};

_RaceEntry _$RaceEntryFromJson(Map<String, dynamic> json) => _RaceEntry(
  id: json['id'] as String,
  source: json['source'] as String,
  isCustom: json['isCustom'] as bool? ?? false,
  name: LocalizedText.fromJson(json['name'] as Map<String, dynamic>),
  description: LocalizedText.fromJson(
    json['description'] as Map<String, dynamic>,
  ),
  size: $enumDecode(_$CreatureSizeEnumMap, json['size']),
  speedFt: (json['speedFt'] as num).toInt(),
  darkvisionFt: (json['darkvisionFt'] as num?)?.toInt(),
  abilityBonuses:
      (json['abilityBonuses'] as Map<String, dynamic>?)?.map(
        (k, e) =>
            MapEntry($enumDecode(_$AbilityEnumMap, k), (e as num).toInt()),
      ) ??
      const <Ability, int>{},
  abilityBonusChoices: (json['abilityBonusChoices'] as num?)?.toInt() ?? 0,
  abilityBonusExcluded:
      (json['abilityBonusExcluded'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$AbilityEnumMap, e))
          .toList() ??
      const <Ability>[],
  languages:
      (json['languages'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  languageChoices: (json['languageChoices'] as num?)?.toInt() ?? 0,
  skillChoicesCount: (json['skillChoicesCount'] as num?)?.toInt() ?? 0,
  skillChoicesFrom:
      (json['skillChoicesFrom'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$SkillEnumMap, e))
          .toList() ??
      const <Skill>[],
  proficiencies:
      (json['proficiencies'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  traits:
      (json['traits'] as List<dynamic>?)
          ?.map((e) => FeatureEntry.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <FeatureEntry>[],
  subraces:
      (json['subraces'] as List<dynamic>?)
          ?.map((e) => SubraceEntry.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <SubraceEntry>[],
);

Map<String, dynamic> _$RaceEntryToJson(_RaceEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'source': instance.source,
      'isCustom': instance.isCustom,
      'name': instance.name,
      'description': instance.description,
      'size': _$CreatureSizeEnumMap[instance.size]!,
      'speedFt': instance.speedFt,
      'darkvisionFt': instance.darkvisionFt,
      'abilityBonuses': instance.abilityBonuses.map(
        (k, e) => MapEntry(_$AbilityEnumMap[k]!, e),
      ),
      'abilityBonusChoices': instance.abilityBonusChoices,
      'abilityBonusExcluded': instance.abilityBonusExcluded
          .map((e) => _$AbilityEnumMap[e]!)
          .toList(),
      'languages': instance.languages,
      'languageChoices': instance.languageChoices,
      'skillChoicesCount': instance.skillChoicesCount,
      'skillChoicesFrom': instance.skillChoicesFrom
          .map((e) => _$SkillEnumMap[e]!)
          .toList(),
      'proficiencies': instance.proficiencies,
      'traits': instance.traits,
      'subraces': instance.subraces,
    };

const _$CreatureSizeEnumMap = {
  CreatureSize.tiny: 'tiny',
  CreatureSize.small: 'small',
  CreatureSize.medium: 'medium',
  CreatureSize.large: 'large',
  CreatureSize.huge: 'huge',
  CreatureSize.gargantuan: 'gargantuan',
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

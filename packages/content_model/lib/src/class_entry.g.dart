// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'class_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClassSpellcasting _$ClassSpellcastingFromJson(Map<String, dynamic> json) =>
    _ClassSpellcasting(
      ability: $enumDecode(_$AbilityEnumMap, json['ability']),
      progression: $enumDecode(
        _$SpellcastingProgressionEnumMap,
        json['progression'],
      ),
      preparation: $enumDecode(
        _$SpellPreparationModeEnumMap,
        json['preparation'],
      ),
      cantripsKnown:
          (json['cantripsKnown'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const <int>[],
      spellsKnown:
          (json['spellsKnown'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const <int>[],
      pactSlots:
          (json['pactSlots'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const <int>[],
      pactSlotLevel:
          (json['pactSlotLevel'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const <int>[],
      spellListClassId: json['spellListClassId'] as String,
    );

Map<String, dynamic> _$ClassSpellcastingToJson(_ClassSpellcasting instance) =>
    <String, dynamic>{
      'ability': _$AbilityEnumMap[instance.ability]!,
      'progression': _$SpellcastingProgressionEnumMap[instance.progression]!,
      'preparation': _$SpellPreparationModeEnumMap[instance.preparation]!,
      'cantripsKnown': instance.cantripsKnown,
      'spellsKnown': instance.spellsKnown,
      'pactSlots': instance.pactSlots,
      'pactSlotLevel': instance.pactSlotLevel,
      'spellListClassId': instance.spellListClassId,
    };

const _$AbilityEnumMap = {
  Ability.str: 'str',
  Ability.dex: 'dex',
  Ability.con: 'con',
  Ability.intel: 'int',
  Ability.wis: 'wis',
  Ability.cha: 'cha',
};

const _$SpellcastingProgressionEnumMap = {
  SpellcastingProgression.none: 'none',
  SpellcastingProgression.full: 'full',
  SpellcastingProgression.half: 'half',
  SpellcastingProgression.third: 'third',
  SpellcastingProgression.pact: 'pact',
};

const _$SpellPreparationModeEnumMap = {
  SpellPreparationMode.none: 'none',
  SpellPreparationMode.known: 'known',
  SpellPreparationMode.prepared: 'prepared',
  SpellPreparationMode.spellbook: 'spellbook',
};

_MulticlassRequirements _$MulticlassRequirementsFromJson(
  Map<String, dynamic> json,
) => _MulticlassRequirements(
  anyOf:
      (json['anyOf'] as List<dynamic>?)
          ?.map(
            (e) => (e as Map<String, dynamic>).map(
              (k, e) => MapEntry(
                $enumDecode(_$AbilityEnumMap, k),
                (e as num).toInt(),
              ),
            ),
          )
          .toList() ??
      const <Map<Ability, int>>[],
  proficienciesGained:
      (json['proficienciesGained'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  skillChoicesGained: (json['skillChoicesGained'] as num?)?.toInt() ?? 0,
  skillChoicesFrom:
      (json['skillChoicesFrom'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$SkillEnumMap, e))
          .toList() ??
      const <Skill>[],
);

Map<String, dynamic> _$MulticlassRequirementsToJson(
  _MulticlassRequirements instance,
) => <String, dynamic>{
  'anyOf': instance.anyOf
      .map((e) => e.map((k, e) => MapEntry(_$AbilityEnumMap[k]!, e)))
      .toList(),
  'proficienciesGained': instance.proficienciesGained,
  'skillChoicesGained': instance.skillChoicesGained,
  'skillChoicesFrom': instance.skillChoicesFrom
      .map((e) => _$SkillEnumMap[e]!)
      .toList(),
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

_EquipmentGrant _$EquipmentGrantFromJson(Map<String, dynamic> json) =>
    _EquipmentGrant(
      itemRef: json['itemRef'] as String,
      qty: (json['qty'] as num?)?.toInt() ?? 1,
    );

Map<String, dynamic> _$EquipmentGrantToJson(_EquipmentGrant instance) =>
    <String, dynamic>{'itemRef': instance.itemRef, 'qty': instance.qty};

_EquipmentChoiceOption _$EquipmentChoiceOptionFromJson(
  Map<String, dynamic> json,
) => _EquipmentChoiceOption(
  labelPtBr: json['labelPtBr'] as String,
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => EquipmentGrant.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <EquipmentGrant>[],
);

Map<String, dynamic> _$EquipmentChoiceOptionToJson(
  _EquipmentChoiceOption instance,
) => <String, dynamic>{
  'labelPtBr': instance.labelPtBr,
  'items': instance.items,
};

_EquipmentChoiceGroup _$EquipmentChoiceGroupFromJson(
  Map<String, dynamic> json,
) => _EquipmentChoiceGroup(
  key: json['key'] as String,
  promptPtBr: json['promptPtBr'] as String,
  options:
      (json['options'] as List<dynamic>?)
          ?.map(
            (e) => EquipmentChoiceOption.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <EquipmentChoiceOption>[],
);

Map<String, dynamic> _$EquipmentChoiceGroupToJson(
  _EquipmentChoiceGroup instance,
) => <String, dynamic>{
  'key': instance.key,
  'promptPtBr': instance.promptPtBr,
  'options': instance.options,
};

_SubclassEntry _$SubclassEntryFromJson(Map<String, dynamic> json) =>
    _SubclassEntry(
      id: json['id'] as String,
      classId: json['classId'] as String,
      source: json['source'] as String,
      name: LocalizedText.fromJson(json['name'] as Map<String, dynamic>),
      description: LocalizedText.fromJson(
        json['description'] as Map<String, dynamic>,
      ),
      featuresByLevel:
          (json['featuresByLevel'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(
              int.parse(k),
              (e as List<dynamic>)
                  .map((e) => FeatureEntry.fromJson(e as Map<String, dynamic>))
                  .toList(),
            ),
          ) ??
          const <int, List<FeatureEntry>>{},
      bonusProficiencies:
          (json['bonusProficiencies'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      alwaysPreparedSpellsByLevel:
          (json['alwaysPreparedSpellsByLevel'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(
              int.parse(k),
              (e as List<dynamic>).map((e) => e as String).toList(),
            ),
          ) ??
          const <int, List<String>>{},
    );

Map<String, dynamic> _$SubclassEntryToJson(_SubclassEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'classId': instance.classId,
      'source': instance.source,
      'name': instance.name,
      'description': instance.description,
      'featuresByLevel': instance.featuresByLevel.map(
        (k, e) => MapEntry(k.toString(), e),
      ),
      'bonusProficiencies': instance.bonusProficiencies,
      'alwaysPreparedSpellsByLevel': instance.alwaysPreparedSpellsByLevel.map(
        (k, e) => MapEntry(k.toString(), e),
      ),
    };

_ClassEntry _$ClassEntryFromJson(Map<String, dynamic> json) => _ClassEntry(
  id: json['id'] as String,
  source: json['source'] as String,
  isCustom: json['isCustom'] as bool? ?? false,
  name: LocalizedText.fromJson(json['name'] as Map<String, dynamic>),
  description: LocalizedText.fromJson(
    json['description'] as Map<String, dynamic>,
  ),
  hitDie: (json['hitDie'] as num).toInt(),
  primaryAbilities:
      (json['primaryAbilities'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$AbilityEnumMap, e))
          .toList() ??
      const <Ability>[],
  savingThrows:
      (json['savingThrows'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$AbilityEnumMap, e))
          .toList() ??
      const <Ability>[],
  armorProficiencies:
      (json['armorProficiencies'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  weaponProficiencies:
      (json['weaponProficiencies'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  toolProficiencies:
      (json['toolProficiencies'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  toolChoicesCount: (json['toolChoicesCount'] as num?)?.toInt() ?? 0,
  toolChoicesNote: json['toolChoicesNote'] as String?,
  skillChoicesCount: (json['skillChoicesCount'] as num?)?.toInt() ?? 0,
  skillChoicesFrom:
      (json['skillChoicesFrom'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$SkillEnumMap, e))
          .toList() ??
      const <Skill>[],
  subclassLevel: (json['subclassLevel'] as num?)?.toInt() ?? 3,
  startingGoldDice: json['startingGoldDice'] as String? ?? '4d4x10',
  startingGoldAverageGp:
      (json['startingGoldAverageGp'] as num?)?.toInt() ?? 100,
  startingEquipmentFixed:
      (json['startingEquipmentFixed'] as List<dynamic>?)
          ?.map((e) => EquipmentGrant.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <EquipmentGrant>[],
  startingEquipmentChoices:
      (json['startingEquipmentChoices'] as List<dynamic>?)
          ?.map((e) => EquipmentChoiceGroup.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <EquipmentChoiceGroup>[],
  multiclass: MulticlassRequirements.fromJson(
    json['multiclass'] as Map<String, dynamic>,
  ),
  spellcasting: json['spellcasting'] == null
      ? null
      : ClassSpellcasting.fromJson(
          json['spellcasting'] as Map<String, dynamic>,
        ),
  asiLevels:
      (json['asiLevels'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      const <int>[4, 8, 12, 16, 19],
  featuresByLevel:
      (json['featuresByLevel'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(
          int.parse(k),
          (e as List<dynamic>)
              .map((e) => FeatureEntry.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      ) ??
      const <int, List<FeatureEntry>>{},
  subclasses:
      (json['subclasses'] as List<dynamic>?)
          ?.map((e) => SubclassEntry.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <SubclassEntry>[],
);

Map<String, dynamic> _$ClassEntryToJson(_ClassEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'source': instance.source,
      'isCustom': instance.isCustom,
      'name': instance.name,
      'description': instance.description,
      'hitDie': instance.hitDie,
      'primaryAbilities': instance.primaryAbilities
          .map((e) => _$AbilityEnumMap[e]!)
          .toList(),
      'savingThrows': instance.savingThrows
          .map((e) => _$AbilityEnumMap[e]!)
          .toList(),
      'armorProficiencies': instance.armorProficiencies,
      'weaponProficiencies': instance.weaponProficiencies,
      'toolProficiencies': instance.toolProficiencies,
      'toolChoicesCount': instance.toolChoicesCount,
      'toolChoicesNote': instance.toolChoicesNote,
      'skillChoicesCount': instance.skillChoicesCount,
      'skillChoicesFrom': instance.skillChoicesFrom
          .map((e) => _$SkillEnumMap[e]!)
          .toList(),
      'subclassLevel': instance.subclassLevel,
      'startingGoldDice': instance.startingGoldDice,
      'startingGoldAverageGp': instance.startingGoldAverageGp,
      'startingEquipmentFixed': instance.startingEquipmentFixed,
      'startingEquipmentChoices': instance.startingEquipmentChoices,
      'multiclass': instance.multiclass,
      'spellcasting': instance.spellcasting,
      'asiLevels': instance.asiLevels,
      'featuresByLevel': instance.featuresByLevel.map(
        (k, e) => MapEntry(k.toString(), e),
      ),
      'subclasses': instance.subclasses,
    };

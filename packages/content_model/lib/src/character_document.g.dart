// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'character_document.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClassLevelEntry _$ClassLevelEntryFromJson(Map<String, dynamic> json) =>
    _ClassLevelEntry(
      classRef: json['classRef'] as String,
      hpMethod:
          $enumDecodeNullable(_$HpRollMethodEnumMap, json['hpMethod']) ??
          HpRollMethod.average,
      rolledHp: (json['rolledHp'] as num?)?.toInt(),
    );

Map<String, dynamic> _$ClassLevelEntryToJson(_ClassLevelEntry instance) =>
    <String, dynamic>{
      'classRef': instance.classRef,
      'hpMethod': _$HpRollMethodEnumMap[instance.hpMethod]!,
      'rolledHp': instance.rolledHp,
    };

const _$HpRollMethodEnumMap = {
  HpRollMethod.max: 'max',
  HpRollMethod.average: 'average',
  HpRollMethod.roll: 'roll',
};

_CharacterChoice _$CharacterChoiceFromJson(Map<String, dynamic> json) =>
    _CharacterChoice(
      origin: json['origin'] as String,
      key: json['key'] as String,
      values:
          (json['values'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );

Map<String, dynamic> _$CharacterChoiceToJson(_CharacterChoice instance) =>
    <String, dynamic>{
      'origin': instance.origin,
      'key': instance.key,
      'values': instance.values,
    };

_CharacterSpellEntry _$CharacterSpellEntryFromJson(Map<String, dynamic> json) =>
    _CharacterSpellEntry(
      spellRef: json['spellRef'] as String,
      classRef: json['classRef'] as String,
      prepared: json['prepared'] as bool? ?? false,
      alwaysPrepared: json['alwaysPrepared'] as bool? ?? false,
      inSpellbook: json['inSpellbook'] as bool? ?? false,
    );

Map<String, dynamic> _$CharacterSpellEntryToJson(
  _CharacterSpellEntry instance,
) => <String, dynamic>{
  'spellRef': instance.spellRef,
  'classRef': instance.classRef,
  'prepared': instance.prepared,
  'alwaysPrepared': instance.alwaysPrepared,
  'inSpellbook': instance.inSpellbook,
};

_InventoryItemEntry _$InventoryItemEntryFromJson(Map<String, dynamic> json) =>
    _InventoryItemEntry(
      id: json['id'] as String,
      itemRef: json['itemRef'] as String,
      qty: (json['qty'] as num?)?.toInt() ?? 1,
      equipped: json['equipped'] as bool? ?? false,
      attuned: json['attuned'] as bool? ?? false,
      notes: json['notes'] as String? ?? '',
    );

Map<String, dynamic> _$InventoryItemEntryToJson(_InventoryItemEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'itemRef': instance.itemRef,
      'qty': instance.qty,
      'equipped': instance.equipped,
      'attuned': instance.attuned,
      'notes': instance.notes,
    };

_CharacterState _$CharacterStateFromJson(Map<String, dynamic> json) =>
    _CharacterState(
      hpCurrent: (json['hpCurrent'] as num).toInt(),
      hpTemp: (json['hpTemp'] as num?)?.toInt() ?? 0,
      hitDiceSpent:
          (json['hitDiceSpent'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toInt()),
          ) ??
          const <String, int>{},
      slotsSpent:
          (json['slotsSpent'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(int.parse(k), (e as num).toInt()),
          ) ??
          const <int, int>{},
      pactSlotsSpent: (json['pactSlotsSpent'] as num?)?.toInt() ?? 0,
      resourcesSpent:
          (json['resourcesSpent'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toInt()),
          ) ??
          const <String, int>{},
      deathSaveSuccesses: (json['deathSaveSuccesses'] as num?)?.toInt() ?? 0,
      deathSaveFailures: (json['deathSaveFailures'] as num?)?.toInt() ?? 0,
      conditions:
          (json['conditions'] as List<dynamic>?)
              ?.map((e) => $enumDecode(_$ConditionEnumMap, e))
              .toList() ??
          const <Condition>[],
      exhaustion: (json['exhaustion'] as num?)?.toInt() ?? 0,
      inspiration: json['inspiration'] as bool? ?? false,
    );

Map<String, dynamic> _$CharacterStateToJson(
  _CharacterState instance,
) => <String, dynamic>{
  'hpCurrent': instance.hpCurrent,
  'hpTemp': instance.hpTemp,
  'hitDiceSpent': instance.hitDiceSpent,
  'slotsSpent': instance.slotsSpent.map((k, e) => MapEntry(k.toString(), e)),
  'pactSlotsSpent': instance.pactSlotsSpent,
  'resourcesSpent': instance.resourcesSpent,
  'deathSaveSuccesses': instance.deathSaveSuccesses,
  'deathSaveFailures': instance.deathSaveFailures,
  'conditions': instance.conditions.map((e) => _$ConditionEnumMap[e]!).toList(),
  'exhaustion': instance.exhaustion,
  'inspiration': instance.inspiration,
};

const _$ConditionEnumMap = {
  Condition.blinded: 'blinded',
  Condition.charmed: 'charmed',
  Condition.deafened: 'deafened',
  Condition.exhaustion: 'exhaustion',
  Condition.frightened: 'frightened',
  Condition.grappled: 'grappled',
  Condition.incapacitated: 'incapacitated',
  Condition.invisible: 'invisible',
  Condition.paralyzed: 'paralyzed',
  Condition.petrified: 'petrified',
  Condition.poisoned: 'poisoned',
  Condition.prone: 'prone',
  Condition.restrained: 'restrained',
  Condition.stunned: 'stunned',
  Condition.unconscious: 'unconscious',
};

_CharacterDetails _$CharacterDetailsFromJson(Map<String, dynamic> json) =>
    _CharacterDetails(
      alignment: $enumDecodeNullable(_$AlignmentEnumMap, json['alignment']),
      age: json['age'] as String? ?? '',
      height: json['height'] as String? ?? '',
      weight: json['weight'] as String? ?? '',
      eyes: json['eyes'] as String? ?? '',
      skin: json['skin'] as String? ?? '',
      hair: json['hair'] as String? ?? '',
      personalityTraits: json['personalityTraits'] as String? ?? '',
      ideals: json['ideals'] as String? ?? '',
      bonds: json['bonds'] as String? ?? '',
      flaws: json['flaws'] as String? ?? '',
      backstory: json['backstory'] as String? ?? '',
      portraitBase64: json['portraitBase64'] as String?,
    );

Map<String, dynamic> _$CharacterDetailsToJson(_CharacterDetails instance) =>
    <String, dynamic>{
      'alignment': _$AlignmentEnumMap[instance.alignment],
      'age': instance.age,
      'height': instance.height,
      'weight': instance.weight,
      'eyes': instance.eyes,
      'skin': instance.skin,
      'hair': instance.hair,
      'personalityTraits': instance.personalityTraits,
      'ideals': instance.ideals,
      'bonds': instance.bonds,
      'flaws': instance.flaws,
      'backstory': instance.backstory,
      'portraitBase64': instance.portraitBase64,
    };

const _$AlignmentEnumMap = {
  Alignment.lawfulGood: 'lawfulGood',
  Alignment.neutralGood: 'neutralGood',
  Alignment.chaoticGood: 'chaoticGood',
  Alignment.lawfulNeutral: 'lawfulNeutral',
  Alignment.trueNeutral: 'trueNeutral',
  Alignment.chaoticNeutral: 'chaoticNeutral',
  Alignment.lawfulEvil: 'lawfulEvil',
  Alignment.neutralEvil: 'neutralEvil',
  Alignment.chaoticEvil: 'chaoticEvil',
};

_CharacterDocument _$CharacterDocumentFromJson(
  Map<String, dynamic> json,
) => _CharacterDocument(
  id: json['id'] as String,
  schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 1,
  name: json['name'] as String,
  rules: json['rules'] as String? ?? 'srd-5.1',
  freeMode: json['freeMode'] as bool? ?? false,
  raceRef: json['raceRef'] as String,
  subraceRef: json['subraceRef'] as String?,
  backgroundRef: json['backgroundRef'] as String?,
  abilityMethod:
      $enumDecodeNullable(
        _$AbilityGenerationMethodEnumMap,
        json['abilityMethod'],
      ) ??
      AbilityGenerationMethod.standardArray,
  baseAbilities: (json['baseAbilities'] as Map<String, dynamic>).map(
    (k, e) => MapEntry($enumDecode(_$AbilityEnumMap, k), (e as num).toInt()),
  ),
  levels:
      (json['levels'] as List<dynamic>?)
          ?.map((e) => ClassLevelEntry.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ClassLevelEntry>[],
  subclasses:
      (json['subclasses'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      const <String, String>{},
  choices:
      (json['choices'] as List<dynamic>?)
          ?.map((e) => CharacterChoice.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <CharacterChoice>[],
  spells:
      (json['spells'] as List<dynamic>?)
          ?.map((e) => CharacterSpellEntry.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <CharacterSpellEntry>[],
  inventory:
      (json['inventory'] as List<dynamic>?)
          ?.map((e) => InventoryItemEntry.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <InventoryItemEntry>[],
  currency: json['currency'] == null
      ? const Currency()
      : Currency.fromJson(json['currency'] as Map<String, dynamic>),
  state: CharacterState.fromJson(json['state'] as Map<String, dynamic>),
  progressionMode:
      $enumDecodeNullable(_$ProgressionModeEnumMap, json['progressionMode']) ??
      ProgressionMode.xp,
  xp: (json['xp'] as num?)?.toInt() ?? 0,
  details: json['details'] == null
      ? const CharacterDetails()
      : CharacterDetails.fromJson(json['details'] as Map<String, dynamic>),
  notes: json['notes'] as String? ?? '',
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$CharacterDocumentToJson(
  _CharacterDocument instance,
) => <String, dynamic>{
  'id': instance.id,
  'schemaVersion': instance.schemaVersion,
  'name': instance.name,
  'rules': instance.rules,
  'freeMode': instance.freeMode,
  'raceRef': instance.raceRef,
  'subraceRef': instance.subraceRef,
  'backgroundRef': instance.backgroundRef,
  'abilityMethod': _$AbilityGenerationMethodEnumMap[instance.abilityMethod]!,
  'baseAbilities': instance.baseAbilities.map(
    (k, e) => MapEntry(_$AbilityEnumMap[k]!, e),
  ),
  'levels': instance.levels,
  'subclasses': instance.subclasses,
  'choices': instance.choices,
  'spells': instance.spells,
  'inventory': instance.inventory,
  'currency': instance.currency,
  'state': instance.state,
  'progressionMode': _$ProgressionModeEnumMap[instance.progressionMode]!,
  'xp': instance.xp,
  'details': instance.details,
  'notes': instance.notes,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};

const _$AbilityGenerationMethodEnumMap = {
  AbilityGenerationMethod.pointBuy: 'pointBuy',
  AbilityGenerationMethod.standardArray: 'standardArray',
  AbilityGenerationMethod.rolled: 'rolled',
  AbilityGenerationMethod.manual: 'manual',
};

const _$AbilityEnumMap = {
  Ability.str: 'str',
  Ability.dex: 'dex',
  Ability.con: 'con',
  Ability.intel: 'int',
  Ability.wis: 'wis',
  Ability.cha: 'cha',
};

const _$ProgressionModeEnumMap = {
  ProgressionMode.xp: 'xp',
  ProgressionMode.milestone: 'milestone',
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WeaponData _$WeaponDataFromJson(Map<String, dynamic> json) => _WeaponData(
  category: $enumDecode(_$WeaponCategoryEnumMap, json['category']),
  kind: $enumDecode(_$WeaponKindEnumMap, json['kind']),
  damageDice: json['damageDice'] as String,
  damageType: $enumDecode(_$DamageTypeEnumMap, json['damageType']),
  versatileDice: json['versatileDice'] as String?,
  properties:
      (json['properties'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  normalRangeFt: (json['normalRangeFt'] as num?)?.toInt(),
  longRangeFt: (json['longRangeFt'] as num?)?.toInt(),
);

Map<String, dynamic> _$WeaponDataToJson(_WeaponData instance) =>
    <String, dynamic>{
      'category': _$WeaponCategoryEnumMap[instance.category]!,
      'kind': _$WeaponKindEnumMap[instance.kind]!,
      'damageDice': instance.damageDice,
      'damageType': _$DamageTypeEnumMap[instance.damageType]!,
      'versatileDice': instance.versatileDice,
      'properties': instance.properties,
      'normalRangeFt': instance.normalRangeFt,
      'longRangeFt': instance.longRangeFt,
    };

const _$WeaponCategoryEnumMap = {
  WeaponCategory.simple: 'simple',
  WeaponCategory.martial: 'martial',
};

const _$WeaponKindEnumMap = {
  WeaponKind.melee: 'melee',
  WeaponKind.ranged: 'ranged',
};

const _$DamageTypeEnumMap = {
  DamageType.acid: 'acid',
  DamageType.bludgeoning: 'bludgeoning',
  DamageType.cold: 'cold',
  DamageType.fire: 'fire',
  DamageType.force: 'force',
  DamageType.lightning: 'lightning',
  DamageType.necrotic: 'necrotic',
  DamageType.piercing: 'piercing',
  DamageType.poison: 'poison',
  DamageType.psychic: 'psychic',
  DamageType.radiant: 'radiant',
  DamageType.slashing: 'slashing',
  DamageType.thunder: 'thunder',
};

_ArmorData _$ArmorDataFromJson(Map<String, dynamic> json) => _ArmorData(
  armorType: $enumDecode(_$ArmorTypeEnumMap, json['armorType']),
  baseAc: (json['baseAc'] as num).toInt(),
  dexCap: (json['dexCap'] as num?)?.toInt(),
  strengthReq: (json['strengthReq'] as num?)?.toInt(),
  stealthDisadvantage: json['stealthDisadvantage'] as bool? ?? false,
);

Map<String, dynamic> _$ArmorDataToJson(_ArmorData instance) =>
    <String, dynamic>{
      'armorType': _$ArmorTypeEnumMap[instance.armorType]!,
      'baseAc': instance.baseAc,
      'dexCap': instance.dexCap,
      'strengthReq': instance.strengthReq,
      'stealthDisadvantage': instance.stealthDisadvantage,
    };

const _$ArmorTypeEnumMap = {
  ArmorType.light: 'light',
  ArmorType.medium: 'medium',
  ArmorType.heavy: 'heavy',
  ArmorType.shield: 'shield',
};

_MagicBonus _$MagicBonusFromJson(Map<String, dynamic> json) => _MagicBonus(
  attack: (json['attack'] as num?)?.toInt(),
  damage: (json['damage'] as num?)?.toInt(),
  ac: (json['ac'] as num?)?.toInt(),
  saves: (json['saves'] as num?)?.toInt(),
);

Map<String, dynamic> _$MagicBonusToJson(_MagicBonus instance) =>
    <String, dynamic>{
      'attack': instance.attack,
      'damage': instance.damage,
      'ac': instance.ac,
      'saves': instance.saves,
    };

_ItemEntry _$ItemEntryFromJson(Map<String, dynamic> json) => _ItemEntry(
  id: json['id'] as String,
  source: json['source'] as String,
  isCustom: json['isCustom'] as bool? ?? false,
  name: LocalizedText.fromJson(json['name'] as Map<String, dynamic>),
  category: $enumDecode(_$ItemCategoryEnumMap, json['category']),
  costCp: (json['costCp'] as num?)?.toInt(),
  weightLb: (json['weightLb'] as num?)?.toDouble(),
  rarity: $enumDecodeNullable(_$ItemRarityEnumMap, json['rarity']),
  requiresAttunement: json['requiresAttunement'] as bool? ?? false,
  attunementRequirement: json['attunementRequirement'] as String?,
  weapon: json['weapon'] == null
      ? null
      : WeaponData.fromJson(json['weapon'] as Map<String, dynamic>),
  armor: json['armor'] == null
      ? null
      : ArmorData.fromJson(json['armor'] as Map<String, dynamic>),
  magicBonus: json['magicBonus'] == null
      ? null
      : MagicBonus.fromJson(json['magicBonus'] as Map<String, dynamic>),
  packContents:
      (json['packContents'] as List<dynamic>?)
          ?.map((e) => EquipmentGrant.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <EquipmentGrant>[],
  description: LocalizedText.fromJson(
    json['description'] as Map<String, dynamic>,
  ),
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
);

Map<String, dynamic> _$ItemEntryToJson(_ItemEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'source': instance.source,
      'isCustom': instance.isCustom,
      'name': instance.name,
      'category': _$ItemCategoryEnumMap[instance.category]!,
      'costCp': instance.costCp,
      'weightLb': instance.weightLb,
      'rarity': _$ItemRarityEnumMap[instance.rarity],
      'requiresAttunement': instance.requiresAttunement,
      'attunementRequirement': instance.attunementRequirement,
      'weapon': instance.weapon,
      'armor': instance.armor,
      'magicBonus': instance.magicBonus,
      'packContents': instance.packContents,
      'description': instance.description,
      'tags': instance.tags,
    };

const _$ItemCategoryEnumMap = {
  ItemCategory.weapon: 'weapon',
  ItemCategory.armor: 'armor',
  ItemCategory.shield: 'shield',
  ItemCategory.gear: 'gear',
  ItemCategory.tool: 'tool',
  ItemCategory.mount: 'mount',
  ItemCategory.vehicle: 'vehicle',
  ItemCategory.tradeGood: 'tradeGood',
  ItemCategory.ammunition: 'ammunition',
  ItemCategory.focus: 'focus',
  ItemCategory.pack: 'pack',
  ItemCategory.wondrous: 'wondrous',
  ItemCategory.potion: 'potion',
  ItemCategory.ring: 'ring',
  ItemCategory.rod: 'rod',
  ItemCategory.scroll: 'scroll',
  ItemCategory.staff: 'staff',
  ItemCategory.wand: 'wand',
};

const _$ItemRarityEnumMap = {
  ItemRarity.common: 'common',
  ItemRarity.uncommon: 'uncommon',
  ItemRarity.rare: 'rare',
  ItemRarity.veryRare: 'veryRare',
  ItemRarity.legendary: 'legendary',
  ItemRarity.artifact: 'artifact',
  ItemRarity.varies: 'varies',
};

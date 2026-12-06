import 'package:content_model/src/class_entry.dart';
import 'package:content_model/src/enums.dart';
import 'package:content_model/src/localized_text.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'item_entry.freezed.dart';
part 'item_entry.g.dart';

@JsonEnum()
enum ItemCategory {
  weapon('Arma'),
  armor('Armadura'),
  shield('Escudo'),
  gear('Equipamento de Aventura'),
  tool('Ferramenta'),
  mount('Montaria'),
  vehicle('Veículo'),
  tradeGood('Bem Comercial'),
  ammunition('Munição'),
  focus('Foco de Conjuração'),
  pack('Kit de Equipamento'),
  wondrous('Item Maravilhoso'),
  potion('Poção'),
  ring('Anel'),
  rod('Cetro'),
  scroll('Pergaminho'),
  staff('Cajado'),
  wand('Varinha');

  const ItemCategory(this.ptBr);

  final String ptBr;
}

@JsonEnum()
enum ItemRarity {
  common('Comum'),
  uncommon('Incomum'),
  rare('Raro'),
  veryRare('Muito Raro'),
  legendary('Lendário'),
  artifact('Artefato'),
  varies('Varia');

  const ItemRarity(this.ptBr);

  final String ptBr;
}

@JsonEnum()
enum WeaponCategory {
  simple('Simples'),
  martial('Marcial');

  const WeaponCategory(this.ptBr);

  final String ptBr;
}

@JsonEnum()
enum WeaponKind {
  melee('Corpo a corpo'),
  ranged('À distância');

  const WeaponKind(this.ptBr);

  final String ptBr;
}

@JsonEnum()
enum ArmorType {
  light('Leve'),
  medium('Média'),
  heavy('Pesada'),
  shield('Escudo');

  const ArmorType(this.ptBr);

  final String ptBr;
}

@freezed
abstract class WeaponData with _$WeaponData {
  const factory WeaponData({
    required WeaponCategory category,
    required WeaponKind kind,
    required String damageDice,
    required DamageType damageType,
    String? versatileDice,
    @Default(<String>[]) List<String> properties,
    int? normalRangeFt,
    int? longRangeFt,
  }) = _WeaponData;

  factory WeaponData.fromJson(Map<String, dynamic> json) =>
      _$WeaponDataFromJson(json);
}

@freezed
abstract class ArmorData with _$ArmorData {
  const factory ArmorData({
    required ArmorType armorType,
    required int baseAc,
    int? dexCap,
    int? strengthReq,
    @Default(false) bool stealthDisadvantage,
  }) = _ArmorData;

  factory ArmorData.fromJson(Map<String, dynamic> json) =>
      _$ArmorDataFromJson(json);
}

@freezed
abstract class MagicBonus with _$MagicBonus {
  const factory MagicBonus({int? attack, int? damage, int? ac, int? saves}) =
      _MagicBonus;

  factory MagicBonus.fromJson(Map<String, dynamic> json) =>
      _$MagicBonusFromJson(json);
}

/// D&D 5e SRD 5.1 (or custom/pack) item or magic item definition.
@freezed
abstract class ItemEntry with _$ItemEntry {
  const factory ItemEntry({
    required String id,
    required String source,
    @Default(false) bool isCustom,
    required LocalizedText name,
    required ItemCategory category,
    int? costCp,
    double? weightLb,
    ItemRarity? rarity,
    @Default(false) bool requiresAttunement,
    String? attunementRequirement,
    WeaponData? weapon,
    ArmorData? armor,
    MagicBonus? magicBonus,
    @Default(<EquipmentGrant>[]) List<EquipmentGrant> packContents,
    required LocalizedText description,
    @Default(<String>[]) List<String> tags,
  }) = _ItemEntry;

  factory ItemEntry.fromJson(Map<String, dynamic> json) =>
      _$ItemEntryFromJson(json);
}

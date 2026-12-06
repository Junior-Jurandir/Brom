import 'package:content_model/src/enums.dart';
import 'package:content_model/src/feature_entry.dart';
import 'package:content_model/src/localized_text.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'class_entry.freezed.dart';
part 'class_entry.g.dart';

@JsonEnum()
enum SpellcastingProgression { none, full, half, third, pact }

@JsonEnum()
enum SpellPreparationMode { none, known, prepared, spellbook }

@freezed
abstract class ClassSpellcasting with _$ClassSpellcasting {
  const factory ClassSpellcasting({
    required Ability ability,
    required SpellcastingProgression progression,
    required SpellPreparationMode preparation,
    @Default(<int>[]) List<int> cantripsKnown,
    @Default(<int>[]) List<int> spellsKnown,
    @Default(<int>[]) List<int> pactSlots,
    @Default(<int>[]) List<int> pactSlotLevel,
    required String spellListClassId,
  }) = _ClassSpellcasting;

  factory ClassSpellcasting.fromJson(Map<String, dynamic> json) =>
      _$ClassSpellcastingFromJson(json);
}

@freezed
abstract class MulticlassRequirements with _$MulticlassRequirements {
  const factory MulticlassRequirements({
    @Default(<Map<Ability, int>>[]) List<Map<Ability, int>> anyOf,
    @Default(<String>[]) List<String> proficienciesGained,
    @Default(0) int skillChoicesGained,
    @Default(<Skill>[]) List<Skill> skillChoicesFrom,
  }) = _MulticlassRequirements;

  factory MulticlassRequirements.fromJson(Map<String, dynamic> json) =>
      _$MulticlassRequirementsFromJson(json);
}

@freezed
abstract class EquipmentGrant with _$EquipmentGrant {
  const factory EquipmentGrant({required String itemRef, @Default(1) int qty}) =
      _EquipmentGrant;

  factory EquipmentGrant.fromJson(Map<String, dynamic> json) =>
      _$EquipmentGrantFromJson(json);
}

@freezed
abstract class EquipmentChoiceOption with _$EquipmentChoiceOption {
  const factory EquipmentChoiceOption({
    required String labelPtBr,
    @Default(<EquipmentGrant>[]) List<EquipmentGrant> items,
  }) = _EquipmentChoiceOption;

  factory EquipmentChoiceOption.fromJson(Map<String, dynamic> json) =>
      _$EquipmentChoiceOptionFromJson(json);
}

@freezed
abstract class EquipmentChoiceGroup with _$EquipmentChoiceGroup {
  const factory EquipmentChoiceGroup({
    required String key,
    required String promptPtBr,
    @Default(<EquipmentChoiceOption>[]) List<EquipmentChoiceOption> options,
  }) = _EquipmentChoiceGroup;

  factory EquipmentChoiceGroup.fromJson(Map<String, dynamic> json) =>
      _$EquipmentChoiceGroupFromJson(json);
}

@freezed
abstract class SubclassEntry with _$SubclassEntry {
  const factory SubclassEntry({
    required String id,
    required String classId,
    required String source,
    required LocalizedText name,
    required LocalizedText description,
    @Default(<int, List<FeatureEntry>>{})
    Map<int, List<FeatureEntry>> featuresByLevel,
    @Default(<String>[]) List<String> bonusProficiencies,
    @Default(<int, List<String>>{})
    Map<int, List<String>> alwaysPreparedSpellsByLevel,
  }) = _SubclassEntry;

  factory SubclassEntry.fromJson(Map<String, dynamic> json) =>
      _$SubclassEntryFromJson(json);
}

@freezed
abstract class ClassEntry with _$ClassEntry {
  const factory ClassEntry({
    required String id,
    required String source,
    @Default(false) bool isCustom,
    required LocalizedText name,
    required LocalizedText description,
    required int hitDie,
    @Default(<Ability>[]) List<Ability> primaryAbilities,
    @Default(<Ability>[]) List<Ability> savingThrows,
    @Default(<String>[]) List<String> armorProficiencies,
    @Default(<String>[]) List<String> weaponProficiencies,
    @Default(<String>[]) List<String> toolProficiencies,
    @Default(0) int toolChoicesCount,
    String? toolChoicesNote,
    @Default(0) int skillChoicesCount,
    @Default(<Skill>[]) List<Skill> skillChoicesFrom,
    @Default(3) int subclassLevel,
    @Default('4d4x10') String startingGoldDice,
    @Default(100) int startingGoldAverageGp,
    @Default(<EquipmentGrant>[]) List<EquipmentGrant> startingEquipmentFixed,
    @Default(<EquipmentChoiceGroup>[])
    List<EquipmentChoiceGroup> startingEquipmentChoices,
    required MulticlassRequirements multiclass,
    ClassSpellcasting? spellcasting,
    @Default(<int>[4, 8, 12, 16, 19]) List<int> asiLevels,
    @Default(<int, List<FeatureEntry>>{})
    Map<int, List<FeatureEntry>> featuresByLevel,
    @Default(<SubclassEntry>[]) List<SubclassEntry> subclasses,
  }) = _ClassEntry;

  factory ClassEntry.fromJson(Map<String, dynamic> json) =>
      _$ClassEntryFromJson(json);
}

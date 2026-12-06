import 'package:content_model/src/currency.dart';
import 'package:content_model/src/enums.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'character_document.freezed.dart';
part 'character_document.g.dart';

@JsonEnum()
enum AbilityGenerationMethod { pointBuy, standardArray, rolled, manual }

@JsonEnum()
enum HpRollMethod { max, average, roll }

@JsonEnum()
enum ProgressionMode { xp, milestone }

@freezed
abstract class ClassLevelEntry with _$ClassLevelEntry {
  const factory ClassLevelEntry({
    required String classRef,
    @Default(HpRollMethod.average) HpRollMethod hpMethod,
    int? rolledHp,
  }) = _ClassLevelEntry;

  factory ClassLevelEntry.fromJson(Map<String, dynamic> json) =>
      _$ClassLevelEntryFromJson(json);
}

@freezed
abstract class CharacterChoice with _$CharacterChoice {
  const factory CharacterChoice({
    required String origin,
    required String key,
    @Default(<String>[]) List<String> values,
  }) = _CharacterChoice;

  factory CharacterChoice.fromJson(Map<String, dynamic> json) =>
      _$CharacterChoiceFromJson(json);
}

@freezed
abstract class CharacterSpellEntry with _$CharacterSpellEntry {
  const factory CharacterSpellEntry({
    required String spellRef,
    required String classRef,
    @Default(false) bool prepared,
    @Default(false) bool alwaysPrepared,
    @Default(false) bool inSpellbook,
  }) = _CharacterSpellEntry;

  factory CharacterSpellEntry.fromJson(Map<String, dynamic> json) =>
      _$CharacterSpellEntryFromJson(json);
}

@freezed
abstract class InventoryItemEntry with _$InventoryItemEntry {
  const factory InventoryItemEntry({
    required String id,
    required String itemRef,
    @Default(1) int qty,
    @Default(false) bool equipped,
    @Default(false) bool attuned,
    @Default('') String notes,
  }) = _InventoryItemEntry;

  factory InventoryItemEntry.fromJson(Map<String, dynamic> json) =>
      _$InventoryItemEntryFromJson(json);
}

@freezed
abstract class CharacterState with _$CharacterState {
  const factory CharacterState({
    required int hpCurrent,
    @Default(0) int hpTemp,
    @Default(<String, int>{}) Map<String, int> hitDiceSpent,
    @Default(<int, int>{}) Map<int, int> slotsSpent,
    @Default(0) int pactSlotsSpent,
    @Default(<String, int>{}) Map<String, int> resourcesSpent,
    @Default(0) int deathSaveSuccesses,
    @Default(0) int deathSaveFailures,
    @Default(<Condition>[]) List<Condition> conditions,
    @Default(0) int exhaustion,
    @Default(false) bool inspiration,
  }) = _CharacterState;

  factory CharacterState.fromJson(Map<String, dynamic> json) =>
      _$CharacterStateFromJson(json);
}

@freezed
abstract class CharacterDetails with _$CharacterDetails {
  const factory CharacterDetails({
    Alignment? alignment,
    @Default('') String age,
    @Default('') String height,
    @Default('') String weight,
    @Default('') String eyes,
    @Default('') String skin,
    @Default('') String hair,
    @Default('') String personalityTraits,
    @Default('') String ideals,
    @Default('') String bonds,
    @Default('') String flaws,
    @Default('') String backstory,
    String? portraitBase64,
  }) = _CharacterDetails;

  factory CharacterDetails.fromJson(Map<String, dynamic> json) =>
      _$CharacterDetailsFromJson(json);
}

/// Complete persisted and exportable character choices + mutable play state.
/// Derived values (AC, modifiers, spell slots, etc.) are never persisted here.
@freezed
abstract class CharacterDocument with _$CharacterDocument {
  const factory CharacterDocument({
    required String id,
    @Default(1) int schemaVersion,
    required String name,
    @Default('srd-5.1') String rules,
    @Default(false) bool freeMode,
    required String raceRef,
    String? subraceRef,
    String? backgroundRef,
    @Default(AbilityGenerationMethod.standardArray)
    AbilityGenerationMethod abilityMethod,
    required Map<Ability, int> baseAbilities,
    @Default(<ClassLevelEntry>[]) List<ClassLevelEntry> levels,
    @Default(<String, String>{}) Map<String, String> subclasses,
    @Default(<CharacterChoice>[]) List<CharacterChoice> choices,
    @Default(<CharacterSpellEntry>[]) List<CharacterSpellEntry> spells,
    @Default(<InventoryItemEntry>[]) List<InventoryItemEntry> inventory,
    @Default(Currency()) Currency currency,
    required CharacterState state,
    @Default(ProgressionMode.xp) ProgressionMode progressionMode,
    @Default(0) int xp,
    @Default(CharacterDetails()) CharacterDetails details,
    @Default('') String notes,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _CharacterDocument;

  factory CharacterDocument.fromJson(Map<String, dynamic> json) =>
      _$CharacterDocumentFromJson(json);
}

import 'package:content_model/src/enums.dart';
import 'package:content_model/src/feature_entry.dart';
import 'package:content_model/src/localized_text.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'race_entry.freezed.dart';
part 'race_entry.g.dart';

@freezed
abstract class SubraceEntry with _$SubraceEntry {
  const factory SubraceEntry({
    required String id,
    required String raceId,
    required String source,
    required LocalizedText name,
    required LocalizedText description,
    @Default(<Ability, int>{}) Map<Ability, int> abilityBonuses,
    @Default(<String>[]) List<String> proficiencies,
    @Default(<String>[]) List<String> languages,
    @Default(0) int languageChoices,
    @Default(0) int cantripChoices,
    String? cantripClassRef,
    @Default(<FeatureEntry>[]) List<FeatureEntry> traits,
  }) = _SubraceEntry;

  factory SubraceEntry.fromJson(Map<String, dynamic> json) =>
      _$SubraceEntryFromJson(json);
}

@freezed
abstract class RaceEntry with _$RaceEntry {
  const factory RaceEntry({
    required String id,
    required String source,
    @Default(false) bool isCustom,
    required LocalizedText name,
    required LocalizedText description,
    required CreatureSize size,
    required int speedFt,
    int? darkvisionFt,
    @Default(<Ability, int>{}) Map<Ability, int> abilityBonuses,
    @Default(0) int abilityBonusChoices,
    @Default(<Ability>[]) List<Ability> abilityBonusExcluded,
    @Default(<String>[]) List<String> languages,
    @Default(0) int languageChoices,
    @Default(0) int skillChoicesCount,
    @Default(<Skill>[]) List<Skill> skillChoicesFrom,
    @Default(<String>[]) List<String> proficiencies,
    @Default(<FeatureEntry>[]) List<FeatureEntry> traits,
    @Default(<SubraceEntry>[]) List<SubraceEntry> subraces,
  }) = _RaceEntry;

  factory RaceEntry.fromJson(Map<String, dynamic> json) =>
      _$RaceEntryFromJson(json);
}

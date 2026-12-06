import 'package:content_model/src/class_entry.dart';
import 'package:content_model/src/enums.dart';
import 'package:content_model/src/localized_text.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'background_entry.freezed.dart';
part 'background_entry.g.dart';

@freezed
abstract class BackgroundEntry with _$BackgroundEntry {
  const factory BackgroundEntry({
    required String id,
    required String source,
    @Default(false) bool isCustom,
    required LocalizedText name,
    required LocalizedText description,
    @Default(<Skill>[]) List<Skill> skillProficiencies,
    @Default(<String>[]) List<String> toolProficiencies,
    @Default(0) int languageChoices,
    @Default(<EquipmentGrant>[]) List<EquipmentGrant> startingEquipment,
    @Default(0) int startingGoldGp,
    required LocalizedText featureName,
    required LocalizedText featureDescription,
    @Default(<String>[]) List<String> personalityTraits,
    @Default(<String>[]) List<String> ideals,
    @Default(<String>[]) List<String> bonds,
    @Default(<String>[]) List<String> flaws,
  }) = _BackgroundEntry;

  factory BackgroundEntry.fromJson(Map<String, dynamic> json) =>
      _$BackgroundEntryFromJson(json);
}

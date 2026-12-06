import 'package:content_model/src/localized_text.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'feature_entry.freezed.dart';
part 'feature_entry.g.dart';

@JsonEnum()
enum FeatureEffectKind {
  acFormula,
  acBonus,
  speedBonus,
  hpPerLevel,
  sense,
  resistance,
  savingThrowBonus,
  attackBonus,
  damageBonus,
  proficiency,
  expertise,
  halfProficiency,
  abilityMaxBonus,
  heavyArmorSpeedIgnore,
}

/// Declarative mechanical effect attached to a race trait or class feature.
@freezed
abstract class FeatureEffect with _$FeatureEffect {
  const factory FeatureEffect({
    required FeatureEffectKind kind,
    String? formula,
    String? when,
    @Default(true) bool allowShield,
    int? intValue,
    String? target,
    String? note,
  }) = _FeatureEffect;

  factory FeatureEffect.fromJson(Map<String, dynamic> json) =>
      _$FeatureEffectFromJson(json);
}

/// Racial trait, class feature, or subclass feature.
@freezed
abstract class FeatureEntry with _$FeatureEntry {
  const factory FeatureEntry({
    required String id,
    required String source,
    required LocalizedText name,
    required LocalizedText description,
    int? level,
    @Default(<FeatureEffect>[]) List<FeatureEffect> effects,
  }) = _FeatureEntry;

  factory FeatureEntry.fromJson(Map<String, dynamic> json) =>
      _$FeatureEntryFromJson(json);
}

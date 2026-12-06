import 'package:content_model/src/enums.dart';
import 'package:content_model/src/localized_text.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'spell_entry.freezed.dart';
part 'spell_entry.g.dart';

@JsonEnum()
enum CastingTimeUnit {
  action('ação', 'action'),
  bonusAction('ação bônus', 'bonus action'),
  reaction('reação', 'reaction'),
  minute('minuto', 'minute'),
  hour('hora', 'hour'),
  special('especial', 'special');

  const CastingTimeUnit(this.ptBr, this.en);

  final String ptBr;
  final String en;
}

@freezed
abstract class CastingTime with _$CastingTime {
  const factory CastingTime({
    @Default(1) int amount,
    required CastingTimeUnit unit,
    String? reactionTrigger,
  }) = _CastingTime;

  const CastingTime._();

  factory CastingTime.fromJson(Map<String, dynamic> json) =>
      _$CastingTimeFromJson(json);

  String formatPtBr() {
    final unitLabel = switch (unit) {
      CastingTimeUnit.minute => amount == 1 ? 'minuto' : 'minutos',
      CastingTimeUnit.hour => amount == 1 ? 'hora' : 'horas',
      _ => unit.ptBr,
    };
    if (unit == CastingTimeUnit.special) return 'Especial';
    return '$amount $unitLabel';
  }
}

@JsonEnum()
enum SpellRangeType {
  self('Pessoal', 'Self'),
  touch('Toque', 'Touch'),
  ranged('Distância', 'Ranged'),
  sight('Visão', 'Sight'),
  unlimited('Ilimitado', 'Unlimited'),
  special('Especial', 'Special');

  const SpellRangeType(this.ptBr, this.en);

  final String ptBr;
  final String en;
}

@freezed
abstract class SpellRange with _$SpellRange {
  const factory SpellRange({
    required SpellRangeType type,
    int? distanceFt,
    String? raw,
  }) = _SpellRange;

  factory SpellRange.fromJson(Map<String, dynamic> json) =>
      _$SpellRangeFromJson(json);
}

@freezed
abstract class SpellComponents with _$SpellComponents {
  const factory SpellComponents({
    @Default(false) bool v,
    @Default(false) bool s,
    @Default(false) bool m,
    String? material,
  }) = _SpellComponents;

  const SpellComponents._();

  factory SpellComponents.fromJson(Map<String, dynamic> json) =>
      _$SpellComponentsFromJson(json);

  String formatShort() {
    final parts = <String>[if (v) 'V', if (s) 'S', if (m) 'M'];
    return parts.join(', ');
  }
}

@JsonEnum()
enum SpellDurationType {
  instant('Instantânea', 'Instantaneous'),
  timed('Temporária', 'Timed'),
  untilDispelled('Até ser dissipada', 'Until dispelled'),
  special('Especial', 'Special');

  const SpellDurationType(this.ptBr, this.en);

  final String ptBr;
  final String en;
}

@JsonEnum()
enum DurationUnit {
  round('rodada', 'rodadas'),
  minute('minuto', 'minutos'),
  hour('hora', 'horas'),
  day('dia', 'dias');

  const DurationUnit(this.singularPtBr, this.pluralPtBr);

  final String singularPtBr;
  final String pluralPtBr;
}

@freezed
abstract class SpellDuration with _$SpellDuration {
  const factory SpellDuration({
    required SpellDurationType type,
    int? amount,
    DurationUnit? unit,
    @Default(false) bool concentration,
    String? raw,
  }) = _SpellDuration;

  const SpellDuration._();

  factory SpellDuration.fromJson(Map<String, dynamic> json) =>
      _$SpellDurationFromJson(json);

  String formatPtBr() {
    final prefix = concentration ? 'Concentração, até ' : '';
    if (type == SpellDurationType.timed && amount != null && unit != null) {
      final unitLabel = amount == 1 ? unit!.singularPtBr : unit!.pluralPtBr;
      return '$prefix$amount $unitLabel';
    }
    if (concentration && raw != null && raw!.isNotEmpty) {
      return raw!;
    }
    return type.ptBr;
  }
}

/// D&D 5e SRD 5.1 (or custom/pack) spell definition.
@freezed
abstract class SpellEntry with _$SpellEntry {
  const factory SpellEntry({
    required String id,
    required String source,
    @Default(false) bool isCustom,
    required LocalizedText name,
    required int level,
    required SpellSchool school,
    required CastingTime castingTime,
    required SpellRange range,
    required SpellComponents components,
    required SpellDuration duration,
    @Default(false) bool ritual,
    @Default(<String>[]) List<String> classes,
    required LocalizedText description,
    LocalizedText? higherLevels,
    @Default(<String>[]) List<String> tags,
  }) = _SpellEntry;

  factory SpellEntry.fromJson(Map<String, dynamic> json) =>
      _$SpellEntryFromJson(json);
}

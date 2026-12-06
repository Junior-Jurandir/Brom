import 'package:freezed_annotation/freezed_annotation.dart';

part 'currency.freezed.dart';
part 'currency.g.dart';

/// Coin pouch using canonical D&D 5e denominations (SRD 5.1, Equipment).
@freezed
abstract class Currency with _$Currency {
  const factory Currency({
    @Default(0) int cp,
    @Default(0) int sp,
    @Default(0) int ep,
    @Default(0) int gp,
    @Default(0) int pp,
  }) = _Currency;

  const Currency._();

  factory Currency.fromJson(Map<String, dynamic> json) =>
      _$CurrencyFromJson(json);

  /// Total value converted to copper pieces (PC).
  int get totalCp => cp + (sp * 10) + (ep * 50) + (gp * 100) + (pp * 1000);

  /// Total coin count (50 coins = 1 lb in SRD 5.1).
  int get totalCoins => cp + sp + ep + gp + pp;

  /// Canonical coin weight in pounds.
  double get weightLb => totalCoins / 50.0;
}

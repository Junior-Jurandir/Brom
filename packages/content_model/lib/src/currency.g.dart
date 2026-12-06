// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'currency.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Currency _$CurrencyFromJson(Map<String, dynamic> json) => _Currency(
  cp: (json['cp'] as num?)?.toInt() ?? 0,
  sp: (json['sp'] as num?)?.toInt() ?? 0,
  ep: (json['ep'] as num?)?.toInt() ?? 0,
  gp: (json['gp'] as num?)?.toInt() ?? 0,
  pp: (json['pp'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$CurrencyToJson(_Currency instance) => <String, dynamic>{
  'cp': instance.cp,
  'sp': instance.sp,
  'ep': instance.ep,
  'gp': instance.gp,
  'pp': instance.pp,
};

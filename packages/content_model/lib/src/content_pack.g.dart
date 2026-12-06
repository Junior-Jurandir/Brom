// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_pack.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PackDependency _$PackDependencyFromJson(Map<String, dynamic> json) =>
    _PackDependency(
      packId: json['packId'] as String,
      minVersion: json['minVersion'] as String?,
    );

Map<String, dynamic> _$PackDependencyToJson(_PackDependency instance) =>
    <String, dynamic>{
      'packId': instance.packId,
      'minVersion': instance.minVersion,
    };

_ContentPackManifest _$ContentPackManifestFromJson(
  Map<String, dynamic> json,
) => _ContentPackManifest(
  format: json['format'] as String? ?? 'brom.content_pack',
  schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 1,
  id: json['id'] as String,
  name: json['name'] as String,
  version: json['version'] as String,
  rulesVersion: json['rulesVersion'] as String? ?? 'srd-5.1',
  catalogId: json['catalogId'] as String?,
  authors:
      (json['authors'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  license: json['license'] as String? ?? '',
  description: json['description'] as String? ?? '',
  languages:
      (json['languages'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>['pt-BR'],
  dependencies:
      (json['dependencies'] as List<dynamic>?)
          ?.map((e) => PackDependency.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <PackDependency>[],
);

Map<String, dynamic> _$ContentPackManifestToJson(
  _ContentPackManifest instance,
) => <String, dynamic>{
  'format': instance.format,
  'schemaVersion': instance.schemaVersion,
  'id': instance.id,
  'name': instance.name,
  'version': instance.version,
  'rulesVersion': instance.rulesVersion,
  'catalogId': instance.catalogId,
  'authors': instance.authors,
  'license': instance.license,
  'description': instance.description,
  'languages': instance.languages,
  'dependencies': instance.dependencies,
};

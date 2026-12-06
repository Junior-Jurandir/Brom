import 'dart:convert';

import 'package:content_model/src/item_entry.dart';
import 'package:content_model/src/spell_entry.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'content_pack.freezed.dart';
part 'content_pack.g.dart';

@freezed
abstract class PackDependency with _$PackDependency {
  const factory PackDependency({required String packId, String? minVersion}) =
      _PackDependency;

  factory PackDependency.fromJson(Map<String, dynamic> json) =>
      _$PackDependencyFromJson(json);
}

@freezed
abstract class ContentPackManifest with _$ContentPackManifest {
  const factory ContentPackManifest({
    @Default('brom.content_pack') String format,
    @Default(1) int schemaVersion,
    required String id,
    required String name,
    required String version,
    @Default('srd-5.1') String rulesVersion,
    String? catalogId,
    @Default(<String>[]) List<String> authors,
    @Default('') String license,
    @Default('') String description,
    @Default(<String>['pt-BR']) List<String> languages,
    @Default(<PackDependency>[]) List<PackDependency> dependencies,
  }) = _ContentPackManifest;

  factory ContentPackManifest.fromJson(Map<String, dynamic> json) =>
      _$ContentPackManifestFromJson(json);
}

/// Complete `.brompack.json` document containing manifest and entries.
@immutable
class ContentPackDocument {
  const ContentPackDocument({
    required this.manifest,
    required this.spells,
    required this.items,
  });

  final ContentPackManifest manifest;
  final List<SpellEntry> spells;
  final List<ItemEntry> items;

  Map<String, dynamic> toJson() => {
    ...manifest.toJson(),
    'entries': {
      'spells': spells.map((s) => s.toJson()).toList(),
      'items': items.map((i) => i.toJson()).toList(),
    },
  };
}

@immutable
class PackValidationResult {
  const PackValidationResult.valid(this.document) : errors = const [];
  const PackValidationResult.invalid(this.errors) : document = null;

  final ContentPackDocument? document;
  final List<String> errors;

  bool get isValid => document != null && errors.isEmpty;
}

/// Validates `.brompack.json` files before persistence (RF-FON-004, RNF-SEG-006).
class ContentPackValidator {
  const ContentPackValidator._();

  static const int defaultMaxBytes = 10 * 1024 * 1024;
  static const String expectedFormat = 'brom.content_pack';
  static const int supportedSchemaVersion = 1;
  static const String supportedRulesVersion = 'srd-5.1';
  static const Set<String> reservedIds = {'srd-5.1', 'my-content'};

  static final RegExp _kebabIdPattern = RegExp(
    r'^[a-z0-9]+(?:[.-][a-z0-9]+)*$',
  );

  static PackValidationResult validateRawJson(
    String rawJson, {
    int maxBytes = defaultMaxBytes,
    bool allowReservedIds = false,
  }) {
    final errors = <String>[];
    final byteLength = utf8.encode(rawJson).length;
    if (byteLength > maxBytes) {
      return PackValidationResult.invalid([
        'Arquivo excede o limite de ${(maxBytes / (1024 * 1024)).round()} MB.',
      ]);
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } on FormatException catch (e) {
      return PackValidationResult.invalid(['JSON inválido: ${e.message}']);
    }

    if (decoded is! Map<String, Object?>) {
      return const PackValidationResult.invalid([
        'Raiz: esperado objeto JSON.',
      ]);
    }

    final format = decoded['format'];
    if (format != expectedFormat) {
      errors.add('format: esperado "$expectedFormat".');
    }

    final schemaVersion = decoded['schemaVersion'];
    if (schemaVersion is! int || schemaVersion != supportedSchemaVersion) {
      errors.add(
        'schemaVersion: esperado $supportedSchemaVersion (recebido $schemaVersion).',
      );
    }

    final rulesVersion = decoded['rulesVersion'];
    if (rulesVersion != supportedRulesVersion) {
      errors.add(
        'rulesVersion: esperado "$supportedRulesVersion" (recebido "$rulesVersion").',
      );
    }

    final id = decoded['id'];
    if (id is! String || id.isEmpty || !_kebabIdPattern.hasMatch(id)) {
      errors.add(
        'id: use apenas letras minúsculas, números e hífens (kebab-case).',
      );
    } else if (!allowReservedIds && reservedIds.contains(id)) {
      errors.add('id: "$id" é reservado pelo sistema.');
    }

    final name = decoded['name'];
    if (name is! String || name.trim().isEmpty) {
      errors.add('name: nome do pacote é obrigatório.');
    }

    final version = decoded['version'];
    if (version is! String || version.trim().isEmpty) {
      errors.add('version: versão do pacote é obrigatória.');
    }

    final entriesRaw = decoded['entries'];
    if (entriesRaw is! Map<String, Object?>) {
      errors.add('entries: esperado objeto com listas de conteúdo.');
    }

    if (errors.isNotEmpty) {
      return PackValidationResult.invalid(errors);
    }

    final ContentPackManifest manifest;
    try {
      manifest = ContentPackManifest.fromJson(
        Map<String, dynamic>.from(decoded),
      );
    } on Object catch (e) {
      return PackValidationResult.invalid(['manifest: $e']);
    }

    final entriesMap = entriesRaw as Map<String, Object?>;
    final spells = <SpellEntry>[];
    final items = <ItemEntry>[];

    final rawSpells = entriesMap['spells'];
    if (rawSpells != null) {
      if (rawSpells is! List<Object?>) {
        errors.add('entries.spells: esperado array.');
      } else {
        for (var i = 0; i < rawSpells.length; i++) {
          final item = rawSpells[i];
          if (item is! Map<String, Object?>) {
            errors.add('entries.spells[$i]: esperado objeto.');
            continue;
          }
          try {
            final parsed = SpellEntry.fromJson(Map<String, dynamic>.from(item));
            if (parsed.level < 0 || parsed.level > 9) {
              errors.add('entries.spells[$i].level: esperado 0..9.');
            } else {
              spells.add(parsed.copyWith(source: manifest.id));
            }
          } on Object catch (e) {
            errors.add('entries.spells[$i]: $e');
          }
        }
      }
    }

    final rawItems = entriesMap['items'];
    if (rawItems != null) {
      if (rawItems is! List<Object?>) {
        errors.add('entries.items: esperado array.');
      } else {
        for (var i = 0; i < rawItems.length; i++) {
          final item = rawItems[i];
          if (item is! Map<String, Object?>) {
            errors.add('entries.items[$i]: esperado objeto.');
            continue;
          }
          try {
            final parsed = ItemEntry.fromJson(Map<String, dynamic>.from(item));
            items.add(parsed.copyWith(source: manifest.id));
          } on Object catch (e) {
            errors.add('entries.items[$i]: $e');
          }
        }
      }
    }

    if (errors.isNotEmpty) {
      return PackValidationResult.invalid(errors);
    }

    return PackValidationResult.valid(
      ContentPackDocument(manifest: manifest, spells: spells, items: items),
    );
  }
}

import 'dart:convert';

import 'package:brom/data/campaigns/campaign_repository.dart';
import 'package:brom/features/export/character_json_service.dart';
import 'package:content_model/content_model.dart';
import 'package:uuid/uuid.dart';

const String campaignExportFormat = 'brom.campaign';
const int currentCampaignSchemaVersion = 1;

class CampaignImportPreview {
  const CampaignImportPreview.valid({
    required this.campaign,
    required this.sessions,
    required this.notes,
    required this.characterSnapshots,
    required this.hasIdConflict,
  }) : errors = const [];

  const CampaignImportPreview.invalid(this.errors)
    : campaign = null,
      sessions = const [],
      notes = const [],
      characterSnapshots = const [],
      hasIdConflict = false;

  final CampaignDocument? campaign;
  final List<SessionLogDocument> sessions;
  final List<CampaignNoteDocument> notes;
  final List<CharacterDocument> characterSnapshots;
  final bool hasIdConflict;
  final List<String> errors;

  bool get isValid => campaign != null && errors.isEmpty;
}

/// Exports a campaign, its session logs, notes, and party snapshots as `.bromcampaign.json` (`RF-CAM-006`).
String exportCampaignJson(
  CampaignDocument campaign, {
  required List<SessionLogDocument> sessions,
  required List<CampaignNoteDocument> notes,
  required List<CharacterDocument> localCharacters,
  DateTime? exportedAt,
}) {
  final snapshotsById = <String, CharacterDocument>{
    for (final c in campaign.referenceCharacters) c.id: c,
    for (final c in localCharacters) c.id: c,
  };

  final payload = <String, dynamic>{
    'format': campaignExportFormat,
    'schemaVersion': currentCampaignSchemaVersion,
    'exportedAt': (exportedAt ?? DateTime.now()).toIso8601String(),
    'appVersion': bromAppVersion,
    'campaign': campaign
        .copyWith(schemaVersion: currentCampaignSchemaVersion)
        .toJson(),
    'sessionLogs': sessions.map((s) => s.toJson()).toList(),
    'notes': notes.map((n) => n.toJson()).toList(),
    'characterSnapshots': snapshotsById.values
        .map(
          (c) =>
              c.copyWith(schemaVersion: currentCharacterSchemaVersion).toJson(),
        )
        .toList(),
  };

  return const JsonEncoder.withIndent('  ').convert(payload);
}

/// Validates and parses an imported `.bromcampaign.json` archive (`RF-CAM-006`).
CampaignImportPreview parseCampaignImportJson(
  String rawJson, {
  required Set<String> existingCampaignIds,
}) {
  final Object? decoded;
  try {
    decoded = jsonDecode(rawJson);
  } on FormatException catch (e) {
    return CampaignImportPreview.invalid(['JSON inválido: ${e.message}']);
  }

  if (decoded is! Map<String, Object?>) {
    return const CampaignImportPreview.invalid(['Raiz: esperado objeto JSON.']);
  }
  if (decoded['format'] != campaignExportFormat) {
    return const CampaignImportPreview.invalid([
      'Formato inválido: esperado "$campaignExportFormat".',
    ]);
  }
  final schemaVersion = decoded['schemaVersion'];
  if (schemaVersion is! int || schemaVersion < 1) {
    return const CampaignImportPreview.invalid([
      'schemaVersion inválido no arquivo de campanha.',
    ]);
  }
  if (schemaVersion > currentCampaignSchemaVersion) {
    return CampaignImportPreview.invalid([
      'Campanha criada em versão mais nova do Brom (schema $schemaVersion).',
    ]);
  }

  final rawCampaign = decoded['campaign'];
  if (rawCampaign is! Map<String, Object?>) {
    return const CampaignImportPreview.invalid([
      'Campo "campaign" ausente ou inválido.',
    ]);
  }

  final CampaignDocument campaign;
  try {
    campaign = CampaignDocument.fromJson(
      Map<String, dynamic>.from(rawCampaign),
    );
  } on Object catch (e) {
    return CampaignImportPreview.invalid([
      'Erro ao ler os dados da campanha: $e',
    ]);
  }

  final sessions = <SessionLogDocument>[];
  final rawSessions = decoded['sessionLogs'];
  if (rawSessions is List<Object?>) {
    for (final s in rawSessions) {
      if (s is! Map<String, Object?>) continue;
      try {
        sessions.add(SessionLogDocument.fromJson(Map<String, dynamic>.from(s)));
      } on Object catch (e) {
        return CampaignImportPreview.invalid([
          'Erro ao ler sessão da campanha: $e',
        ]);
      }
    }
  }

  final notes = <CampaignNoteDocument>[];
  final rawNotes = decoded['notes'];
  if (rawNotes is List<Object?>) {
    for (final n in rawNotes) {
      if (n is! Map<String, Object?>) continue;
      try {
        notes.add(CampaignNoteDocument.fromJson(Map<String, dynamic>.from(n)));
      } on Object catch (e) {
        return CampaignImportPreview.invalid([
          'Erro ao ler registro da campanha: $e',
        ]);
      }
    }
  }

  final snapshots = <CharacterDocument>[];
  final rawSnapshots = decoded['characterSnapshots'];
  if (rawSnapshots is List<Object?>) {
    for (final c in rawSnapshots) {
      if (c is! Map<String, Object?>) continue;
      try {
        final charMap = Map<String, dynamic>.from(c);
        final charSchema = (charMap['schemaVersion'] as int?) ?? 1;
        final migrated = CharacterSchemaMigrator.migrate(charMap, charSchema);
        snapshots.add(CharacterDocument.fromJson(migrated));
      } on Object catch (e) {
        return CampaignImportPreview.invalid([
          'Erro ao ler ficha de referência na campanha: $e',
        ]);
      }
    }
  }

  return CampaignImportPreview.valid(
    campaign: campaign,
    sessions: sessions,
    notes: notes,
    characterSnapshots: snapshots,
    hasIdConflict: existingCampaignIds.contains(campaign.id),
  );
}

/// Persists a validated [preview], keeping foreign character snapshots read-only.
Future<CampaignDocument> applyCampaignImport(
  CampaignImportPreview preview, {
  required CampaignRepository campaignRepo,
  required Set<String> localEditableCharacterIds,
  required bool replaceExistingIfConflict,
}) async {
  final source = preview.campaign;
  if (source == null) {
    throw ArgumentError('Preview de campanha inválido.');
  }

  const uuid = Uuid();
  final now = DateTime.now();
  final isCopy = preview.hasIdConflict && !replaceExistingIfConflict;
  final targetId = isCopy ? uuid.v4() : source.id;

  final linkedIds = <String>{
    for (final s in preview.characterSnapshots)
      if (localEditableCharacterIds.contains(s.id)) s.id,
    for (final cid in source.characterIds)
      if (localEditableCharacterIds.contains(cid)) cid,
  }.toList();

  final foreignSnapshots = <String, CharacterDocument>{
    for (final r in source.referenceCharacters)
      if (!localEditableCharacterIds.contains(r.id)) r.id: r,
    for (final s in preview.characterSnapshots)
      if (!localEditableCharacterIds.contains(s.id)) s.id: s,
  };

  final docToSave = source.copyWith(
    id: targetId,
    name: isCopy ? '${source.name} (Importada)' : source.name,
    characterIds: linkedIds,
    referenceCharacters: foreignSnapshots.values.toList(),
    createdAt: isCopy ? now : source.createdAt,
    updatedAt: isCopy ? now : source.updatedAt,
  );

  if (replaceExistingIfConflict && preview.hasIdConflict) {
    await campaignRepo.delete(targetId);
  }
  await campaignRepo.save(docToSave);

  for (final s in preview.sessions) {
    await campaignRepo.saveSession(
      s.copyWith(id: isCopy ? uuid.v4() : s.id, campaignId: targetId),
    );
  }
  for (final n in preview.notes) {
    await campaignRepo.saveNote(
      n.copyWith(id: isCopy ? uuid.v4() : n.id, campaignId: targetId),
    );
  }

  return docToSave;
}

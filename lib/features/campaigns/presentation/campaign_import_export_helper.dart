import 'dart:convert';

import 'package:brom/app/providers.dart';
import 'package:brom/core/platform/file_export.dart';
import 'package:brom/features/campaigns/campaign_export_service.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:content_model/content_model.dart' hide Alignment;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Exports [campaign] as a `.bromcampaign.json` file (`RF-CAM-006`).
Future<void> exportCampaignFlow(
  BuildContext context,
  WidgetRef ref,
  CampaignDocument campaign,
) async {
  final l10n = AppLocalizations.of(context);
  final campaignRepo = ref.read(campaignRepositoryProvider);
  final charRepo = ref.read(characterRepositoryProvider);

  final sessions = await campaignRepo.getSessions(campaign.id);
  final notes = await campaignRepo.getNotes(campaign.id);
  final localChars = <CharacterDocument>[];
  for (final charId in campaign.characterIds) {
    final doc = await charRepo.getById(charId);
    if (doc != null) localChars.add(doc);
  }

  final rawJson = exportCampaignJson(
    campaign,
    sessions: sessions,
    notes: notes,
    localCharacters: localChars,
  );
  final filename = sanitizeExportFilename(campaign.name, '.bromcampaign.json');
  await ref.read(fileExporterProvider)(
    bytes: Uint8List.fromList(utf8.encode(rawJson)),
    filename: filename,
    mimeType: 'application/json',
    subject: campaign.name,
  );
  if (context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(l10n.exportSuccessSnackbar(filename))),
      );
  }
}

/// Picks and imports a `.bromcampaign.json` file (`RF-CAM-006`).
Future<CampaignDocument?> pickAndImportCampaignFlow(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = AppLocalizations.of(context);
  final picked = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: const ['json'],
  );
  if (picked == null) return null;

  final bytes = await picked.readAsBytes();
  final String rawJson;
  try {
    rawJson = utf8.decode(bytes, allowMalformed: false);
  } on FormatException catch (e) {
    if (context.mounted) {
      await _showCampaignImportErrors(context, ['UTF-8: ${e.message}']);
    }
    return null;
  }

  final campaignRepo = ref.read(campaignRepositoryProvider);
  final charRepo = ref.read(characterRepositoryProvider);
  final existingCampaigns = await campaignRepo.getAllDocuments();
  final existingChars = await charRepo.getAllDocuments();

  final preview = parseCampaignImportJson(
    rawJson,
    existingCampaignIds: existingCampaigns.map((c) => c.id).toSet(),
  );
  if (!preview.isValid) {
    if (context.mounted) {
      await _showCampaignImportErrors(context, preview.errors);
    }
    return null;
  }

  var replaceExisting = false;
  if (preview.hasIdConflict && context.mounted) {
    final choice = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.campaignImportConflictTitle),
        content: Text(l10n.campaignImportConflictBody(preview.campaign!.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonCancel),
          ),
          OutlinedButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.importCharacterKeepCopy),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.importCharacterReplace),
          ),
        ],
      ),
    );
    if (choice == null) return null;
    replaceExisting = choice;
  }

  final saved = await applyCampaignImport(
    preview,
    campaignRepo: campaignRepo,
    localEditableCharacterIds: existingChars.map((c) => c.id).toSet(),
    replaceExistingIfConflict: replaceExisting,
  );

  if (context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(l10n.campaignImportSuccess(saved.name))),
      );
  }
  return saved;
}

Future<void> _showCampaignImportErrors(
  BuildContext context,
  List<String> errors,
) {
  final l10n = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.campaignImportErrorTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [for (final err in errors) Text('• $err')],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l10n.commonConfirm),
        ),
      ],
    ),
  );
}

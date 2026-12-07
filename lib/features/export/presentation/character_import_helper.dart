import 'dart:convert';

import 'package:brom/app/providers.dart';
import 'package:brom/features/export/character_json_service.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:content_model/content_model.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Picks and imports a `.bromchar.json` file with missing-pack and UUID conflict handling (`RF-EXP-002`).
Future<CharacterDocument?> pickAndImportCharacter(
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
      await _showImportError(context, ['UTF-8: ${e.message}']);
    }
    return null;
  }

  final contentRepo = ref.read(contentRepositoryProvider);
  final characterRepo = ref.read(characterRepositoryProvider);

  final packs = await contentRepo.getAllPacks();
  final chars = await characterRepo.getAllDocuments();
  final preview = parseCharacterImportJson(
    rawJson,
    installedPackIds: packs.map((p) => p.id).toSet(),
    existingCharacterIds: chars.map((c) => c.id).toSet(),
  );

  if (!preview.isValid) {
    if (context.mounted) {
      await _showImportError(context, preview.errors);
    }
    return null;
  }

  var replaceExisting = false;
  if (preview.hasIdConflict && context.mounted) {
    final choice = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.importCharacterConflictTitle),
        content: Text(l10n.importCharacterConflictBody(preview.document!.name)),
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

  if (preview.missingPacks.isNotEmpty && context.mounted) {
    final packList = preview.missingPacks.map((p) => p.name).join(', ');
    final proceed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.importCharacterMissingPacksTitle),
        content: Text(l10n.importCharacterMissingPacksBody(packList)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.commonConfirm),
          ),
        ],
      ),
    );
    if (proceed != true) return null;
  }

  final currentContent =
      ref.read(activeContentIndexProvider).value ?? ContentIndex();
  final saved = await applyCharacterImport(
    preview,
    characterRepo: characterRepo,
    contentRepo: contentRepo,
    currentContent: currentContent,
    replaceExistingIfConflict: replaceExisting,
  );

  if (context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(l10n.importCharacterSuccess(saved.name))),
      );
  }
  return saved;
}

Future<void> _showImportError(BuildContext context, List<String> errors) {
  final l10n = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.importCharacterErrorTitle),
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

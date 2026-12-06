import 'dart:convert';

import 'package:brom/app/providers.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Shared helper to pick, validate, and import a `.brompack.json` file
/// without `dart:io` (works identically on Android and Web).
Future<void> pickAndImportContentPack(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = AppLocalizations.of(context);
  final picked = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: const ['json'],
  );
  if (picked == null) return;

  final bytes = await picked.readAsBytes();
  final String rawJson;
  try {
    rawJson = utf8.decode(bytes, allowMalformed: false);
  } on FormatException catch (e) {
    if (context.mounted) {
      await showPackImportErrorsDialog(context, ['UTF-8: ${e.message}']);
    }
    return;
  }

  final repo = ref.read(contentRepositoryProvider);
  var outcome = await repo.importPackJson(rawJson);

  if (outcome.requiresOverwriteConfirmation && context.mounted) {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.sourcesOverwriteTitle),
        content: Text(l10n.sourcesOverwriteBody(outcome.packName)),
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
    if (confirm != true) return;
    outcome = await repo.importPackJson(rawJson, overwriteExisting: true);
  }

  if (!context.mounted) return;
  if (outcome.isSuccess) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.sourcesImportSuccess(
            outcome.packName,
            outcome.spellsCount,
            outcome.itemsCount,
          ),
        ),
      ),
    );
    return;
  }

  if (outcome.errors.isNotEmpty) {
    await showPackImportErrorsDialog(context, outcome.errors);
  }
}

Future<void> showPackImportErrorsDialog(
  BuildContext context,
  List<String> errors,
) {
  final l10n = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.sourcesImportErrorTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final err in errors)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('• $err'),
              ),
          ],
        ),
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

import 'dart:convert';
import 'dart:typed_data';

import 'package:brom/app/providers.dart';
import 'package:brom/features/export/backup_service.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Exports a full `.brombackup.json` archive (`RF-EXP-006`) and refreshes reminder providers.
Future<void> exportFullBackupFlow(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final backupService = ref.read(backupServiceProvider);
  final jsonStr = await backupService.exportBackupJson();
  final stamp = DateFormat('yyyyMMdd-HHmm').format(DateTime.now());
  final filename = 'brom-backup-$stamp.brombackup.json';

  await ref.read(fileExporterProvider)(
    bytes: Uint8List.fromList(utf8.encode(jsonStr)),
    filename: filename,
    mimeType: 'application/json',
    subject: 'Brom Backup',
  );

  ref.invalidate(lastBackupAtProvider);
  ref.invalidate(backupReminderProvider);

  if (context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.settingsBackupExportSuccess)));
  }
}

/// Picks, previews, confirms mode (`Merge` vs `Replace All`), and restores a `.brombackup.json`.
Future<void> pickAndRestoreBackupFlow(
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
      await _showBackupErrorsDialog(context, ['UTF-8: ${e.message}']);
    }
    return;
  }

  final parsed = BackupService.parseBackupJson(rawJson);
  if (!parsed.isValid) {
    if (context.mounted) {
      await _showBackupErrorsDialog(context, parsed.errors);
    }
    return;
  }

  final backup = parsed.document!;
  if (!context.mounted) return;
  final mode = await showDialog<BackupRestoreMode>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.settingsBackupConfirmTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.settingsBackupConfirmSummary(
              backup.importedPacks.length,
              backup.mySpells.length + backup.myItems.length,
              backup.characters.length,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.settingsBackupNoApiKeysNote,
            style: Theme.of(dialogContext).textTheme.bodySmall,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l10n.commonCancel),
        ),
        OutlinedButton(
          onPressed: () =>
              Navigator.of(dialogContext).pop(BackupRestoreMode.mergeByUuid),
          child: Text(l10n.settingsBackupMergeOption),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(dialogContext).pop(BackupRestoreMode.replaceAll),
          child: Text(l10n.settingsBackupReplaceOption),
        ),
      ],
    ),
  );
  if (mode == null) return;

  final report = await ref
      .read(backupServiceProvider)
      .restoreBackup(backup, mode: mode);

  ref.invalidate(themeModeControllerProvider);
  ref.invalidate(unitSystemControllerProvider);
  ref.invalidate(lastBackupAtProvider);
  ref.invalidate(backupReminderProvider);

  if (context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            l10n.settingsBackupRestoreSuccess(
              report.charactersAdded,
              report.charactersUpdated,
            ),
          ),
        ),
      );
  }
}

Future<void> _showBackupErrorsDialog(
  BuildContext context,
  List<String> errors,
) {
  final l10n = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.settingsBackupInvalidTitle),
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

import 'dart:convert';
import 'dart:typed_data';

import 'package:brom/app/providers.dart';
import 'package:brom/core/platform/file_export.dart';
import 'package:brom/data/content/content_repository.dart';
import 'package:brom/data/content/known_sources_catalog.dart';
import 'package:brom/features/sources/presentation/pack_import_helper.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:content_model/content_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SourcesScreen extends ConsumerWidget {
  const SourcesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final packsAsync = ref.watch(contentPacksProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.sourcesTitle)),
      body: packsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(l10n.commonErrorLoading)),
        data: (packs) {
          final importedCatalogIds = packs
              .map((p) => p.catalogId)
              .whereType<String>()
              .toSet();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l10n.sourcesInstalledSection,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final pack in packs) _InstalledPackTile(pack: pack),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => pickAndImportContentPack(context, ref),
                icon: const Icon(Icons.upload_file),
                label: Text(l10n.sourcesImportButton),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.sourcesCatalogSection,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.sourcesCatalogHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              for (final meta in knownSourcesCatalog)
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        meta.code,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                    title: Text(meta.namePtBr),
                    subtitle: Text('${meta.code} · ${meta.year}'),
                    trailing: Chip(
                      label: Text(
                        importedCatalogIds.contains(meta.catalogId)
                            ? l10n.sourcesImportedLabel
                            : l10n.sourcesNotAvailableLabel,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _InstalledPackTile extends ConsumerWidget {
  const _InstalledPackTile({required this.pack});

  final ContentPackInfo pack;

  Future<void> _exportMyContent(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(contentRepositoryProvider);
    final spells = await repo.getPackSpells(ContentRepository.myContentPackId);
    final items = await repo.getPackItems(ContentRepository.myContentPackId);
    if (!context.mounted) return;
    if (spells.isEmpty && items.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.sourcesExportMyContentEmpty)),
        );
      return;
    }

    final nameCtrl = TextEditingController(text: 'Meu Pacote Brom');
    final idCtrl = TextEditingController(text: 'meu-pacote-brom');
    final versionCtrl = TextEditingController(text: '1.0.0');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.sourcesExportMyContentTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: l10n.sourcesExportMyContentNameLabel,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: idCtrl,
              decoration: InputDecoration(
                labelText: l10n.sourcesExportMyContentIdLabel,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: versionCtrl,
              decoration: InputDecoration(
                labelText: l10n.sourcesExportMyContentVersionLabel,
              ),
            ),
          ],
        ),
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
    if (confirmed != true) return;

    final rawId = normalizeForSearch(idCtrl.text)
        .replaceAll(RegExp(r'[^a-z0-9-]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final packId =
        (rawId.isEmpty || ContentPackValidator.reservedIds.contains(rawId))
        ? 'meu-pacote-brom'
        : rawId;
    final packName = nameCtrl.text.trim().isEmpty
        ? 'Meu Pacote Brom'
        : nameCtrl.text.trim();
    final rawJson = await repo.exportMyContentPackJson(
      packId: packId,
      packName: packName,
      version: versionCtrl.text.trim(),
    );
    final filename = sanitizeExportFilename(packId, '.brompack.json');
    await ref.read(fileExporterProvider)(
      bytes: Uint8List.fromList(utf8.encode(rawJson)),
      filename: filename,
      mimeType: 'application/json',
      subject: packName,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.exportSuccessSnackbar(filename))),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final statusLabel = pack.isBuiltIn
        ? l10n.sourcesBuiltInLabel
        : pack.isMyContent
        ? l10n.badgeMyContent
        : l10n.sourcesImportedLabel;

    return Card(
      child: SwitchListTile(
        value: pack.enabled,
        onChanged: (value) {
          ref.read(contentRepositoryProvider).setPackEnabled(pack.id, value);
        },
        title: Text(pack.name),
        subtitle: Text('$statusLabel · v${pack.version}'),
        secondary: pack.isMyContent
            ? IconButton(
                tooltip: l10n.sourcesExportMyContentTooltip,
                icon: const Icon(Icons.download_outlined),
                onPressed: () => _exportMyContent(context, ref),
              )
            : !pack.isBuiltIn && !pack.isMyContent
            ? IconButton(
                tooltip: l10n.commonDelete,
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: Text(l10n.sourcesDeletePackTitle),
                      content: Text(l10n.sourcesDeletePackBody(pack.name)),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(false),
                          child: Text(l10n.commonCancel),
                        ),
                        FilledButton(
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(true),
                          child: Text(l10n.commonDelete),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await ref
                        .read(contentRepositoryProvider)
                        .deleteImportedPack(pack.id);
                  }
                },
              )
            : null,
      ),
    );
  }
}

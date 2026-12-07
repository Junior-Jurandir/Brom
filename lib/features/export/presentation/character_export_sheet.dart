import 'dart:convert';

import 'package:brom/app/providers.dart';
import 'package:brom/core/platform/file_export.dart';
import 'package:brom/data/content/content_repository.dart';
import 'package:brom/features/export/character_json_service.dart';
import 'package:brom/features/export/character_markdown_service.dart';
import 'package:brom/features/export/character_pdf_service.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:content_model/content_model.dart';
import 'package:dnd_rules/dnd_rules.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a bottom sheet with JSON, Markdown, Clipboard, and PDF export actions (`RF-EXP-001`, `003`, `004`, `005`).
Future<void> showCharacterExportSheet({
  required BuildContext context,
  required WidgetRef ref,
  required CharacterDocument doc,
  required ComputedSheet sheet,
  required ContentIndex content,
  required UnitSystem unitSystem,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => _CharacterExportSheet(
      doc: doc,
      sheet: sheet,
      content: content,
      unitSystem: unitSystem,
    ),
  );
}

class _CharacterExportSheet extends ConsumerStatefulWidget {
  const _CharacterExportSheet({
    required this.doc,
    required this.sheet,
    required this.content,
    required this.unitSystem,
  });

  final CharacterDocument doc;
  final ComputedSheet sheet;
  final ContentIndex content;
  final UnitSystem unitSystem;

  @override
  ConsumerState<_CharacterExportSheet> createState() =>
      _CharacterExportSheetState();
}

class _CharacterExportSheetState extends ConsumerState<_CharacterExportSheet> {
  bool _busy = false;

  Future<void> _exportJson() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final contentRepo = ref.read(contentRepositoryProvider);
      final packs = await contentRepo.getAllPacks();
      final customSpells = await contentRepo.getPackSpells(
        ContentRepository.myContentPackId,
      );
      final customItems = await contentRepo.getPackItems(
        ContentRepository.myContentPackId,
      );
      final jsonStr = exportCharacterJson(
        widget.doc,
        installedPacks: packs,
        myCustomSpells: customSpells,
        myCustomItems: customItems,
      );
      final filename = sanitizeExportFilename(
        widget.doc.name,
        '.bromchar.json',
      );
      await ref.read(fileExporterProvider)(
        bytes: Uint8List.fromList(utf8.encode(jsonStr)),
        filename: filename,
        mimeType: 'application/json',
        subject: widget.doc.name,
      );
      _finishWithSnackbar(l10n.exportSuccessSnackbar(filename));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportMarkdown() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final md = exportCharacterMarkdown(
        widget.doc,
        widget.sheet,
        widget.content,
        unitSystem: widget.unitSystem,
      );
      final filename = sanitizeExportFilename(widget.doc.name, '.md');
      await ref.read(fileExporterProvider)(
        bytes: Uint8List.fromList(utf8.encode(md)),
        filename: filename,
        mimeType: 'text/markdown',
        subject: widget.doc.name,
      );
      _finishWithSnackbar(l10n.exportSuccessSnackbar(filename));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copyMarkdown() async {
    final l10n = AppLocalizations.of(context);
    final md = exportCharacterMarkdown(
      widget.doc,
      widget.sheet,
      widget.content,
      unitSystem: widget.unitSystem,
    );
    await Clipboard.setData(ClipboardData(text: md));
    _finishWithSnackbar(l10n.exportMarkdownCopied);
  }

  Future<void> _exportPdf() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final fonts = await CharacterPdfFonts.loadFromBundle();
      final input = CharacterPdfInput.fromCharacter(
        doc: widget.doc,
        sheet: widget.sheet,
        content: widget.content,
        unitSystem: widget.unitSystem,
      );
      final bytes = await CharacterPdfService.generateOffMainThread(
        input,
        fonts,
      );
      final filename = sanitizeExportFilename(widget.doc.name, '.pdf');
      await ref.read(fileExporterProvider)(
        bytes: bytes,
        filename: filename,
        mimeType: 'application/pdf',
        subject: widget.doc.name,
      );
      _finishWithSnackbar(l10n.exportSuccessSnackbar(filename));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _finishWithSnackbar(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.exportSheetTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (_busy) ...[
              const SizedBox(height: 8),
              const LinearProgressIndicator(),
            ],
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.data_object),
              title: Text(l10n.exportJsonTitle),
              subtitle: Text(l10n.exportJsonSubtitle),
              enabled: !_busy,
              onTap: _exportJson,
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(l10n.exportMarkdownTitle),
              subtitle: Text(l10n.exportMarkdownSubtitle),
              enabled: !_busy,
              onTap: _exportMarkdown,
            ),
            ListTile(
              leading: const Icon(Icons.copy_all_outlined),
              title: Text(l10n.exportCopyMarkdownTitle),
              subtitle: Text(l10n.exportCopyMarkdownSubtitle),
              enabled: !_busy,
              onTap: _copyMarkdown,
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf_outlined),
              title: Text(l10n.exportPdfTitle),
              subtitle: Text(
                _busy ? l10n.exportPdfGenerating : l10n.exportPdfSubtitle,
              ),
              enabled: !_busy,
              onTap: _exportPdf,
            ),
          ],
        ),
      ),
    );
  }
}

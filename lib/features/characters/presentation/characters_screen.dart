import 'dart:async';

import 'package:brom/app/providers.dart';
import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/features/export/presentation/character_export_sheet.dart';
import 'package:brom/features/export/presentation/character_import_helper.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:content_model/content_model.dart';
import 'package:dnd_rules/dnd_rules.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class CharactersScreen extends ConsumerStatefulWidget {
  const CharactersScreen({super.key});

  @override
  ConsumerState<CharactersScreen> createState() => _CharactersScreenState();
}

class _CharactersScreenState extends ConsumerState<CharactersScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(CharacterSummary summary) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.charactersDeleteTitle),
        content: Text(l10n.charactersDeleteBody(summary.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(characterRepositoryProvider).delete(summary.id);
    }
  }

  Future<void> _duplicate(CharacterSummary summary) async {
    final l10n = AppLocalizations.of(context);
    final copy = await ref
        .read(characterRepositoryProvider)
        .duplicate(summary.id);
    if (copy != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.charactersDuplicatedSnackbar(summary.name)),
        ),
      );
    }
  }

  Future<void> _exportCharacter(CharacterSummary summary) async {
    final doc = await ref.read(characterRepositoryProvider).getById(summary.id);
    if (doc == null || !mounted) return;
    final content =
        ref.read(activeContentIndexProvider).value ?? ContentIndex();
    final sheet = computeSheet(doc, content);
    final unitSystem =
        ref.read(unitSystemControllerProvider).value ?? UnitSystem.metric;
    await showCharacterExportSheet(
      context: context,
      ref: ref,
      doc: doc,
      sheet: sheet,
      content: content,
      unitSystem: unitSystem,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final charsAsync = ref.watch(charactersProvider);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.charactersTitle),
        actions: [
          IconButton(
            tooltip: l10n.importCharacterAction,
            onPressed: () => pickAndImportCharacter(context, ref),
            icon: const Icon(Icons.file_upload_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/characters/new'),
        icon: const Icon(Icons.add),
        label: Text(l10n.charactersNewButton),
      ),
      body: charsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.commonErrorLoading)),
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.person_outline, size: 56, color: colors.primary),
                    const SizedBox(height: 12),
                    Text(
                      l10n.charactersEmptyTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(l10n.charactersEmptyBody, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => context.push('/characters/new'),
                      icon: const Icon(Icons.add),
                      label: Text(l10n.charactersNewButton),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => pickAndImportCharacter(context, ref),
                      icon: const Icon(Icons.file_upload_outlined),
                      label: Text(l10n.importCharacterAction),
                    ),
                  ],
                ),
              ),
            );
          }

          final normQuery = normalizeForSearch(_query);
          final filtered = normQuery.isEmpty
              ? list
              : list
                    .where(
                      (c) =>
                          normalizeForSearch(c.name).contains(normQuery) ||
                          normalizeForSearch(c.summary).contains(normQuery),
                    )
                    .toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: l10n.charactersSearchHint,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close),
                          )
                        : null,
                  ),
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            l10n.charactersEmptySearch,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: colors.primaryContainer,
                                foregroundColor: colors.onPrimaryContainer,
                                child: Text('${item.totalLevel}'),
                              ),
                              title: Text(item.name),
                              subtitle: Text(item.summary),
                              trailing: PopupMenuButton<String>(
                                onSelected: (action) {
                                  if (action == 'export') {
                                    unawaited(_exportCharacter(item));
                                  } else if (action == 'duplicate') {
                                    unawaited(_duplicate(item));
                                  } else if (action == 'delete') {
                                    unawaited(_confirmDelete(item));
                                  }
                                },
                                itemBuilder: (context) => [
                                  PopupMenuItem(
                                    value: 'export',
                                    child: Text(l10n.exportSheetTitle),
                                  ),
                                  PopupMenuItem(
                                    value: 'duplicate',
                                    child: Text(l10n.charactersDuplicate),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text(l10n.commonDelete),
                                  ),
                                ],
                              ),
                              onTap: () => context.push(
                                '/characters/${Uri.encodeComponent(item.id)}',
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

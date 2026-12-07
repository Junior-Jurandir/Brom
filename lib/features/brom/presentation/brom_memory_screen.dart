import 'dart:async';

import 'package:brom/app/providers.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:brom_ai/brom_ai.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

/// Full-screen memory manager route (`/brom/memory/:scopeId`, `RF-BRM-022`).
class BromMemoryScreen extends ConsumerWidget {
  const BromMemoryScreen({super.key, required this.scopeId});

  final String scopeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.bromMemoryTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            BromMemoryListView.openEditor(context, ref, scopeId: scopeId),
        icon: const Icon(Icons.add),
        label: Text(l10n.bromMemoryAddButton),
      ),
      body: BromMemoryListView(scopeId: scopeId, showAddButton: false),
    );
  }
}

/// Reusable memory list + filter + editor (`RF-BRM-022`), embedded in [BromMemoryScreen] and [CampaignDetailScreen].
class BromMemoryListView extends ConsumerStatefulWidget {
  const BromMemoryListView({
    super.key,
    required this.scopeId,
    this.showAddButton = true,
  });

  final String scopeId;
  final bool showAddButton;

  static Future<void> openEditor(
    BuildContext context,
    WidgetRef ref, {
    required String scopeId,
    MemoryEntry? existing,
  }) async {
    final saved = await showDialog<MemoryEntry>(
      context: context,
      builder: (_) => _MemoryEditorDialog(scopeId: scopeId, existing: existing),
    );
    if (saved == null) return;
    await ref.read(memoryRepositoryProvider).save(saved);
  }

  @override
  ConsumerState<BromMemoryListView> createState() => _BromMemoryListViewState();
}

class _BromMemoryListViewState extends ConsumerState<BromMemoryListView> {
  MemoryEntryKind? _filter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final memAsync = ref.watch(memoriesByScopeProvider(widget.scopeId));

    return memAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(child: Text(l10n.commonErrorLoading)),
      data: (entries) {
        final filtered = _filter == null
            ? entries
            : entries.where((e) => e.kind == _filter).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
          children: [
            if (widget.showAddButton)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.tonalIcon(
                    onPressed: () => BromMemoryListView.openEditor(
                      context,
                      ref,
                      scopeId: widget.scopeId,
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(l10n.bromMemoryAddButton),
                  ),
                ),
              ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FilterChip(
                      label: Text(l10n.bromMemoryFilterAll),
                      selected: _filter == null,
                      onSelected: (_) => setState(() => _filter = null),
                    ),
                  ),
                  for (final kind in MemoryEntryKind.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilterChip(
                        label: Text(kind.ptBr),
                        selected: _filter == kind,
                        onSelected: (sel) =>
                            setState(() => _filter = sel ? kind : null),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (filtered.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.bromMemoryEmpty),
                ),
              )
            else
              for (final entry in filtered)
                Card(
                  child: ListTile(
                    title: Row(
                      children: [
                        Expanded(child: Text(entry.title)),
                        if (entry.editedByUser)
                          Chip(
                            visualDensity: VisualDensity.compact,
                            backgroundColor: colors.secondaryContainer,
                            label: Text(
                              l10n.bromMemoryEditedBadge,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: colors.onSecondaryContainer,
                                  ),
                            ),
                          ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          '${entry.kind.ptBr} · ${l10n.bromCampaignSessionTitle(entry.sessionIndex)}',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: colors.primary),
                        ),
                        const SizedBox(height: 4),
                        Text(entry.body),
                        if (entry.keywords.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              for (final kw in entry.keywords)
                                Chip(
                                  visualDensity: VisualDensity.compact,
                                  label: Text(
                                    kw,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                    trailing: IconButton(
                      tooltip: l10n.commonDelete,
                      onPressed: () => unawaited(
                        ref.read(memoryRepositoryProvider).delete(entry.id),
                      ),
                      icon: const Icon(Icons.delete_outline, size: 18),
                    ),
                    onTap: () => BromMemoryListView.openEditor(
                      context,
                      ref,
                      scopeId: widget.scopeId,
                      existing: entry,
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _MemoryEditorDialog extends StatefulWidget {
  const _MemoryEditorDialog({required this.scopeId, this.existing});

  final String scopeId;
  final MemoryEntry? existing;

  @override
  State<_MemoryEditorDialog> createState() => _MemoryEditorDialogState();
}

class _MemoryEditorDialogState extends State<_MemoryEditorDialog> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  late final TextEditingController _kwCtrl;
  late MemoryEntryKind _kind;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
    _bodyCtrl = TextEditingController(text: widget.existing?.body ?? '');
    _kwCtrl = TextEditingController(
      text: widget.existing?.keywords.join(', ') ?? '',
    );
    _kind = widget.existing?.kind ?? MemoryEntryKind.fact;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    _kwCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.bromMemoryEditTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.bromMemoryKindLabel,
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final k in MemoryEntryKind.values)
                  ChoiceChip(
                    label: Text(k.ptBr),
                    selected: _kind == k,
                    onSelected: (_) => setState(() => _kind = k),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleCtrl,
              decoration: InputDecoration(
                labelText: l10n.bromMemoryTitleLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _bodyCtrl,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: l10n.bromMemoryBodyLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _kwCtrl,
              decoration: InputDecoration(
                labelText: l10n.bromMemoryKeywordsLabel,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () {
            final title = _titleCtrl.text.trim();
            final body = _bodyCtrl.text.trim();
            if (title.isEmpty || body.isEmpty) return;
            final keywords = _kwCtrl.text
                .split(',')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList();
            final now = DateTime.now();
            final entry = MemoryEntry(
              id: widget.existing?.id ?? const Uuid().v4(),
              scopeId: widget.scopeId,
              kind: _kind,
              title: title,
              body: body,
              keywords: keywords.isEmpty ? [title] : keywords,
              sessionIndex: widget.existing?.sessionIndex ?? 1,
              editedByUser: true,
              updatedAt: now,
            );
            Navigator.of(context).pop(entry);
          },
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}

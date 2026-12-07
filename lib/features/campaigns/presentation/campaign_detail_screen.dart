import 'dart:async';
import 'dart:convert';

import 'package:brom/app/providers.dart';
import 'package:brom/core/widgets/simple_markdown_view.dart';
import 'package:brom/features/brom/presentation/brom_memory_screen.dart';
import 'package:brom/features/campaigns/presentation/campaign_import_export_helper.dart';
import 'package:brom/features/export/character_json_service.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:content_model/content_model.dart' hide Alignment;
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

class CampaignDetailScreen extends ConsumerWidget {
  const CampaignDetailScreen({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final campAsync = ref.watch(campaignByIdProvider(campaignId));

    return campAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, _) =>
          Scaffold(body: Center(child: Text(l10n.commonErrorLoading))),
      data: (campaign) {
        if (campaign == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(l10n.campaignDetailNotFound)),
          );
        }

        return DefaultTabController(
          length: campaign.gmIsBrom ? 4 : 3,
          child: Scaffold(
            appBar: AppBar(
              title: Text(campaign.name, overflow: TextOverflow.ellipsis),
              actions: [
                IconButton(
                  tooltip: l10n.campaignExportAction,
                  onPressed: () => exportCampaignFlow(context, ref, campaign),
                  icon: const Icon(Icons.share_outlined),
                ),
                PopupMenuButton<String>(
                  onSelected: (action) async {
                    if (action == 'ask_brom') {
                      if (context.mounted) {
                        await context.push(
                          '/brom/advisor/new?campaignId=${Uri.encodeComponent(campaign.id)}',
                        );
                      }
                    } else if (action == 'edit') {
                      if (context.mounted) {
                        await context.push(
                          '/campaigns/${Uri.encodeComponent(campaign.id)}/edit',
                        );
                      }
                    } else if (action == 'delete') {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          title: Text(l10n.campaignsDeleteTitle),
                          content: Text(
                            l10n.campaignsDeleteBody(campaign.name),
                          ),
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
                      if (ok == true) {
                        await ref
                            .read(campaignRepositoryProvider)
                            .delete(campaign.id);
                        if (context.mounted) context.go('/campaigns');
                      }
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'ask_brom',
                      child: Text(l10n.bromAdvisorAskShortcut),
                    ),
                    PopupMenuItem(value: 'edit', child: Text(l10n.commonEdit)),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(l10n.commonDelete),
                    ),
                  ],
                ),
              ],
              bottom: TabBar(
                tabs: [
                  Tab(text: l10n.campaignTabParty),
                  Tab(text: l10n.campaignTabDiary),
                  Tab(text: l10n.campaignTabNotes),
                  if (campaign.gmIsBrom) Tab(text: l10n.campaignTabMemory),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _PartyTab(campaign: campaign),
                _DiaryTab(campaign: campaign),
                _NotesTab(campaign: campaign),
                if (campaign.gmIsBrom) BromMemoryListView(scopeId: campaign.id),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PartyTab extends ConsumerWidget {
  const _PartyTab({required this.campaign});

  final CampaignDocument campaign;

  Future<void> _openLinkCharacterSheet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l10n = AppLocalizations.of(context);
    final allChars = ref.read(charactersProvider).value ?? const [];
    final available = allChars
        .where((c) => !campaign.characterIds.contains(c.id))
        .toList();

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: available.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l10n.campaignLinkCharNoneAvailable,
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView(
                  shrinkWrap: true,
                  children: [
                    Text(
                      l10n.campaignLinkCharAction,
                      style: Theme.of(sheetContext).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    for (final c in available)
                      ListTile(
                        leading: CircleAvatar(child: Text('${c.totalLevel}')),
                        title: Text(c.name),
                        subtitle: Text(c.summary),
                        onTap: () async {
                          await ref
                              .read(campaignRepositoryProvider)
                              .linkCharacter(campaign.id, c.id);
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                        },
                      ),
                  ],
                ),
        ),
      ),
    );
  }

  Future<void> _importReferenceCharacter(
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
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('UTF-8: ${e.message}')));
      }
      return;
    }

    final packs = await ref.read(contentRepositoryProvider).getAllPacks();
    final preview = parseCharacterImportJson(
      rawJson,
      installedPackIds: packs.map((p) => p.id).toSet(),
      existingCharacterIds: const {},
    );
    if (!preview.isValid) {
      if (context.mounted) {
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.importCharacterErrorTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final err in preview.errors) Text('• $err')],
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
      return;
    }

    await ref
        .read(campaignRepositoryProvider)
        .addReferenceCharacter(campaign.id, preview.document!);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.importCharacterSuccess(preview.document!.name)),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final allChars = ref.watch(charactersProvider).value ?? const [];
    final linkedAdventure = campaign.gmIsBrom
        ? ref.watch(adventureByCampaignProvider(campaign.id)).value
        : null;
    final charsById = {for (final c in allChars) c.id: c};
    final gmLabel = campaign.gmIsBrom
        ? l10n.campaignsGmBrom
        : (campaign.gmName.trim().isEmpty
              ? '—'
              : l10n.campaignsGmPrefix(campaign.gmName));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (campaign.coverImageBase64 != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(
              base64Decode(campaign.coverImageBase64!),
              height: 160,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 12),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Chip(label: Text(campaign.status.ptBr)),
                    Text(
                      gmLabel,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                if (campaign.synopsis.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(campaign.synopsis.trim()),
                ],
                if (campaign.sources.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final src in campaign.sources)
                        Chip(
                          label: Text(src),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                ],
                if (linkedAdventure != null) ...[
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => context.push(
                      '/brom/adventure/${Uri.encodeComponent(linkedAdventure.id)}',
                    ),
                    icon: const Icon(Icons.local_fire_department),
                    label: Text(l10n.bromOpenBromTableAction),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.campaignLinkedCharsTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: () => _openLinkCharacterSheet(context, ref),
              icon: const Icon(Icons.person_add_outlined, size: 18),
              label: Text(l10n.campaignLinkCharAction),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (campaign.characterIds.isEmpty)
          Card(child: ListTile(title: Text(l10n.campaignLinkedCharsEmpty)))
        else
          for (final charId in campaign.characterIds)
            Builder(
              builder: (context) {
                final summary = charsById[charId];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        summary != null ? '${summary.totalLevel}' : '?',
                      ),
                    ),
                    title: Text(summary?.name ?? charId),
                    subtitle: Text(
                      summary?.summary ?? l10n.exportMissingContentBadge,
                    ),
                    trailing: IconButton(
                      tooltip: l10n.commonDelete,
                      onPressed: () => unawaited(
                        ref
                            .read(campaignRepositoryProvider)
                            .unlinkCharacter(campaign.id, charId),
                      ),
                      icon: const Icon(Icons.link_off),
                    ),
                    onTap: summary != null
                        ? () => context.push(
                            '/characters/${Uri.encodeComponent(charId)}',
                          )
                        : null,
                  ),
                );
              },
            ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.campaignRefCharsTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => _importReferenceCharacter(context, ref),
              icon: const Icon(Icons.file_upload_outlined, size: 18),
              label: Text(l10n.campaignImportRefAction),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (campaign.referenceCharacters.isEmpty)
          Card(child: ListTile(title: Text(l10n.campaignRefCharsEmpty)))
        else
          for (final refDoc in campaign.referenceCharacters)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(
                    '${refDoc.levels.isEmpty ? 1 : refDoc.levels.length}',
                  ),
                ),
                title: Text(refDoc.name),
                subtitle: Text(l10n.campaignRefReadOnlyBanner),
                trailing: IconButton(
                  tooltip: l10n.commonDelete,
                  onPressed: () => unawaited(
                    ref
                        .read(campaignRepositoryProvider)
                        .removeReferenceCharacter(campaign.id, refDoc.id),
                  ),
                  icon: const Icon(Icons.close, size: 18),
                ),
                onTap: () => context.push(
                  '/campaigns/${Uri.encodeComponent(campaign.id)}/reference/${Uri.encodeComponent(refDoc.id)}',
                ),
              ),
            ),
      ],
    );
  }
}

class _DiaryTab extends ConsumerWidget {
  const _DiaryTab({required this.campaign});

  final CampaignDocument campaign;

  Future<void> _openSessionEditor(
    BuildContext context,
    WidgetRef ref, {
    SessionLogDocument? existing,
  }) async {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(campaignRepositoryProvider);
    final nextNum =
        existing?.number ?? await repo.nextSessionNumber(campaign.id);
    if (!context.mounted) return;

    final numCtrl = TextEditingController(text: '$nextNum');
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final summaryCtrl = TextEditingController(text: existing?.summary ?? '');
    final xpCtrl = TextEditingController(
      text: existing?.xpAwarded != null ? '${existing!.xpAwarded}' : '',
    );
    final gpCtrl = TextEditingController(
      text: existing != null && existing.currencyAwarded.gp > 0
          ? '${existing.currencyAwarded.gp}'
          : '',
    );
    final spCtrl = TextEditingController(
      text: existing != null && existing.currencyAwarded.sp > 0
          ? '${existing.currencyAwarded.sp}'
          : '',
    );
    final cpCtrl = TextEditingController(
      text: existing != null && existing.currencyAwarded.cp > 0
          ? '${existing.currencyAwarded.cp}'
          : '',
    );
    final customLootCtrl = TextEditingController();
    var selectedDate = existing?.date ?? DateTime.now();
    final lootList = List<SessionLootEntry>.from(existing?.loot ?? const []);
    final content =
        ref.read(activeContentIndexProvider).value ?? ContentIndex();

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(
            existing == null
                ? l10n.campaignNewSessionAction
                : l10n.campaignEditSessionTitle,
          ),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 88,
                        child: TextField(
                          controller: numCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: l10n.campaignSessionNumberLabel,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: dialogContext,
                              initialDate: selectedDate,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              setDialogState(() => selectedDate = picked);
                            }
                          },
                          icon: const Icon(Icons.calendar_today, size: 16),
                          label: Text(
                            DateFormat('dd/MM/yyyy').format(selectedDate),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: titleCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.campaignSessionTitleLabel,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: summaryCtrl,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: l10n.campaignSessionSummaryLabel,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: xpCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: l10n.campaignSessionXpLabel,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 68,
                        child: TextField(
                          controller: gpCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'PO'),
                        ),
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 68,
                        child: TextField(
                          controller: spCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'PP'),
                        ),
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 68,
                        child: TextField(
                          controller: cpCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'PC'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: customLootCtrl,
                          decoration: InputDecoration(
                            labelText: l10n.campaignSessionCustomLootHint,
                            isDense: true,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.campaignSessionAddLoot,
                        onPressed: () {
                          final txt = customLootCtrl.text.trim();
                          if (txt.isEmpty) return;
                          final norm = normalizeForSearch(txt);
                          ItemEntry? matched;
                          for (final item in content.items.values) {
                            if (normalizeForSearch(item.name.resolve().text) ==
                                norm) {
                              matched = item;
                              break;
                            }
                          }
                          setDialogState(() {
                            lootList.add(
                              SessionLootEntry(
                                itemRef: matched?.id,
                                label: matched?.name.resolve().text ?? txt,
                              ),
                            );
                            customLootCtrl.clear();
                          });
                        },
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                  if (lootList.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (var i = 0; i < lootList.length; i++)
                          InputChip(
                            label: Text(
                              '${lootList[i].qty}× ${lootList[i].label}',
                            ),
                            onDeleted: () =>
                                setDialogState(() => lootList.removeAt(i)),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) return;
                Navigator.of(dialogContext).pop(true);
              },
              child: Text(l10n.commonSave),
            ),
          ],
        ),
      ),
    );
    if (saved != true) return;

    final now = DateTime.now();
    final log = SessionLogDocument(
      id: existing?.id ?? const Uuid().v4(),
      campaignId: campaign.id,
      number: int.tryParse(numCtrl.text.trim()) ?? nextNum,
      date: selectedDate,
      title: titleCtrl.text.trim(),
      summary: summaryCtrl.text.trim(),
      xpAwarded: int.tryParse(xpCtrl.text.trim()),
      currencyAwarded: Currency(
        gp: int.tryParse(gpCtrl.text.trim()) ?? 0,
        sp: int.tryParse(spCtrl.text.trim()) ?? 0,
        cp: int.tryParse(cpCtrl.text.trim()) ?? 0,
      ),
      loot: lootList,
      rewardsApplied: existing?.rewardsApplied ?? false,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    await repo.saveSession(log);
  }

  Future<void> _openApplyRewardsDialog(
    BuildContext context,
    WidgetRef ref,
    SessionLogDocument session,
  ) async {
    final l10n = AppLocalizations.of(context);
    final allChars = ref.read(charactersProvider).value ?? const [];
    final linked = allChars
        .where((c) => campaign.characterIds.contains(c.id))
        .toList();
    if (linked.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.campaignSessionApplyNoTargets)),
        );
      return;
    }

    final selected = linked.map((c) => c.id).toSet();
    var splitCurrency = true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(l10n.campaignSessionApplyTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final c in linked)
                  CheckboxListTile(
                    value: selected.contains(c.id),
                    title: Text(c.name),
                    subtitle: Text(c.summary),
                    onChanged: (v) {
                      setDialogState(() {
                        if (v == true) {
                          selected.add(c.id);
                        } else {
                          selected.remove(c.id);
                        }
                      });
                    },
                  ),
                CheckboxListTile(
                  value: splitCurrency,
                  title: Text(l10n.campaignSessionSplitCurrencyLabel),
                  onChanged: (v) =>
                      setDialogState(() => splitCurrency = v ?? true),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: selected.isEmpty
                  ? null
                  : () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.commonConfirm),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || selected.isEmpty) return;

    final content =
        ref.read(activeContentIndexProvider).value ?? ContentIndex();
    final count = await ref
        .read(campaignRepositoryProvider)
        .applySessionRewardsToCharacters(
          session: session,
          targetCharacterIds: selected.toList(),
          characterRepo: ref.read(characterRepositoryProvider),
          content: content,
          splitCurrencyEvenly: splitCurrency,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.campaignSessionAppliedSnackbar(count))),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sessionsAsync = ref.watch(campaignSessionsProvider(campaign.id));

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openSessionEditor(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l10n.campaignNewSessionAction),
      ),
      body: sessionsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.commonErrorLoading)),
        data: (sessions) {
          if (sessions.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.campaignSessionsEmpty,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            itemCount: sessions.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final s = sessions[index];
              final hasRewards =
                  (s.xpAwarded ?? 0) > 0 ||
                  s.currencyAwarded.totalCp > 0 ||
                  s.loot.isNotEmpty;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '#${s.number} · ${s.title}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          Text(
                            DateFormat('dd/MM/yyyy').format(s.date),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          IconButton(
                            tooltip: l10n.commonEdit,
                            onPressed: () =>
                                _openSessionEditor(context, ref, existing: s),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                          ),
                          IconButton(
                            tooltip: l10n.commonDelete,
                            onPressed: () => unawaited(
                              ref
                                  .read(campaignRepositoryProvider)
                                  .deleteSession(s.id),
                            ),
                            icon: const Icon(Icons.delete_outline, size: 18),
                          ),
                        ],
                      ),
                      if (s.summary.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        SimpleMarkdownView(data: s.summary),
                      ],
                      if (hasRewards) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            if ((s.xpAwarded ?? 0) > 0)
                              Chip(
                                label: Text('+${s.xpAwarded} XP'),
                                visualDensity: VisualDensity.compact,
                              ),
                            if (s.currencyAwarded.gp > 0)
                              Chip(
                                label: Text('${s.currencyAwarded.gp} PO'),
                                visualDensity: VisualDensity.compact,
                              ),
                            if (s.currencyAwarded.sp > 0)
                              Chip(
                                label: Text('${s.currencyAwarded.sp} PP'),
                                visualDensity: VisualDensity.compact,
                              ),
                            if (s.currencyAwarded.cp > 0)
                              Chip(
                                label: Text('${s.currencyAwarded.cp} PC'),
                                visualDensity: VisualDensity.compact,
                              ),
                            for (final loot in s.loot)
                              Chip(
                                label: Text('${loot.qty}× ${loot.label}'),
                                visualDensity: VisualDensity.compact,
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: s.rewardsApplied
                              ? Chip(
                                  avatar: const Icon(Icons.check, size: 16),
                                  label: Text(
                                    l10n.campaignSessionRewardsApplied,
                                  ),
                                )
                              : FilledButton.tonal(
                                  onPressed: () =>
                                      _openApplyRewardsDialog(context, ref, s),
                                  child: Text(
                                    l10n.campaignSessionApplyRewardsAction,
                                  ),
                                ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _NotesTab extends ConsumerStatefulWidget {
  const _NotesTab({required this.campaign});

  final CampaignDocument campaign;

  @override
  ConsumerState<_NotesTab> createState() => _NotesTabState();
}

class _NotesTabState extends ConsumerState<_NotesTab> {
  CampaignNoteKind? _kindFilter;

  Future<void> _openNoteEditor({CampaignNoteDocument? existing}) async {
    final l10n = AppLocalizations.of(context);
    var kind = existing?.kind ?? _kindFilter ?? CampaignNoteKind.npc;
    var questStatus = existing?.questStatus ?? QuestStatus.open;
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final bodyCtrl = TextEditingController(text: existing?.body ?? '');
    final tagsCtrl = TextEditingController(
      text: existing?.tags.join(', ') ?? '',
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(
            existing == null
                ? l10n.campaignNewNoteAction
                : l10n.campaignEditNoteTitle,
          ),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<CampaignNoteKind>(
                    initialValue: kind,
                    decoration: InputDecoration(
                      labelText: l10n.campaignNoteKindLabel,
                    ),
                    items: [
                      for (final k in CampaignNoteKind.values)
                        DropdownMenuItem(value: k, child: Text(k.ptBr)),
                    ],
                    onChanged: (v) {
                      if (v != null) setDialogState(() => kind = v);
                    },
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: titleCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.campaignNoteTitleLabel,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: bodyCtrl,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: l10n.campaignNoteBodyLabel,
                    ),
                  ),
                  if (kind == CampaignNoteKind.quest) ...[
                    const SizedBox(height: 8),
                    DropdownButtonFormField<QuestStatus>(
                      initialValue: questStatus,
                      decoration: InputDecoration(
                        labelText: l10n.campaignNoteQuestStatusLabel,
                      ),
                      items: [
                        for (final qs in QuestStatus.values)
                          DropdownMenuItem(value: qs, child: Text(qs.ptBr)),
                      ],
                      onChanged: (v) {
                        if (v != null) setDialogState(() => questStatus = v);
                      },
                    ),
                  ],
                  const SizedBox(height: 8),
                  TextField(
                    controller: tagsCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.campaignNoteTagsLabel,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) return;
                Navigator.of(dialogContext).pop(true);
              },
              child: Text(l10n.commonSave),
            ),
          ],
        ),
      ),
    );
    if (saved != true) return;

    final now = DateTime.now();
    final tags = tagsCtrl.text
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    final note = CampaignNoteDocument(
      id: existing?.id ?? const Uuid().v4(),
      campaignId: widget.campaign.id,
      kind: kind,
      title: titleCtrl.text.trim(),
      body: bodyCtrl.text.trim(),
      questStatus: kind == CampaignNoteKind.quest ? questStatus : null,
      tags: tags,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    await ref.read(campaignRepositoryProvider).saveNote(note);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final notesAsync = ref.watch(campaignNotesProvider(widget.campaign.id));

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openNoteEditor,
        icon: const Icon(Icons.add),
        label: Text(l10n.campaignNewNoteAction),
      ),
      body: notesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.commonErrorLoading)),
        data: (notes) {
          final filtered = _kindFilter == null
              ? notes
              : notes.where((n) => n.kind == _kindFilter).toList();
          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    FilterChip(
                      label: Text(l10n.campaignsFilterAll),
                      selected: _kindFilter == null,
                      onSelected: (_) => setState(() => _kindFilter = null),
                    ),
                    for (final kind in CampaignNoteKind.values) ...[
                      const SizedBox(width: 8),
                      FilterChip(
                        label: Text(kind.ptBr),
                        selected: _kindFilter == kind,
                        onSelected: (_) => setState(() => _kindFilter = kind),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            l10n.campaignNotesEmpty,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 88),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final note = filtered[index];
                          final isQuest = note.kind == CampaignNoteKind.quest;
                          final isDone =
                              note.questStatus == QuestStatus.completed;
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      if (isQuest)
                                        Checkbox(
                                          value: isDone,
                                          onChanged: (v) {
                                            final nextStatus = v == true
                                                ? QuestStatus.completed
                                                : QuestStatus.open;
                                            unawaited(
                                              ref
                                                  .read(
                                                    campaignRepositoryProvider,
                                                  )
                                                  .saveNote(
                                                    note.copyWith(
                                                      questStatus: nextStatus,
                                                      updatedAt: DateTime.now(),
                                                    ),
                                                  ),
                                            );
                                          },
                                        )
                                      else
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            right: 8,
                                          ),
                                          child: Chip(
                                            label: Text(note.kind.ptBr),
                                            visualDensity:
                                                VisualDensity.compact,
                                          ),
                                        ),
                                      Expanded(
                                        child: Text(
                                          note.title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: l10n.commonEdit,
                                        onPressed: () =>
                                            _openNoteEditor(existing: note),
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 18,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: l10n.commonDelete,
                                        onPressed: () => unawaited(
                                          ref
                                              .read(campaignRepositoryProvider)
                                              .deleteNote(note.id),
                                        ),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          size: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (note.body.trim().isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    SimpleMarkdownView(data: note.body),
                                  ],
                                  if (note.tags.isNotEmpty ||
                                      note.questStatus != null) ...[
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: [
                                        if (note.questStatus != null)
                                          Chip(
                                            label: Text(note.questStatus!.ptBr),
                                            visualDensity:
                                                VisualDensity.compact,
                                          ),
                                        for (final tag in note.tags)
                                          Chip(
                                            label: Text(tag),
                                            visualDensity:
                                                VisualDensity.compact,
                                          ),
                                      ],
                                    ),
                                  ],
                                ],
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

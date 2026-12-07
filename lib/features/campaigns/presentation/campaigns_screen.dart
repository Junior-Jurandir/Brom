import 'dart:async';

import 'package:brom/app/providers.dart';
import 'package:brom/data/campaigns/campaign_repository.dart';
import 'package:brom/features/campaigns/presentation/campaign_import_export_helper.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:content_model/content_model.dart' hide Alignment;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class CampaignsScreen extends ConsumerStatefulWidget {
  const CampaignsScreen({super.key});

  @override
  ConsumerState<CampaignsScreen> createState() => _CampaignsScreenState();
}

class _CampaignsScreenState extends ConsumerState<CampaignsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  CampaignStatus? _statusFilter;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(CampaignSummary item) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.campaignsDeleteTitle),
        content: Text(l10n.campaignsDeleteBody(item.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(campaignRepositoryProvider).delete(item.id);
    }
  }

  Future<void> _exportCampaign(CampaignSummary item) async {
    final doc = await ref.read(campaignRepositoryProvider).getById(item.id);
    if (doc == null || !mounted) return;
    await exportCampaignFlow(context, ref, doc);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final campsAsync = ref.watch(campaignsProvider);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.campaignsTitle),
        actions: [
          IconButton(
            tooltip: l10n.campaignsImportButton,
            onPressed: () => pickAndImportCampaignFlow(context, ref),
            icon: const Icon(Icons.file_upload_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/campaigns/new'),
        icon: const Icon(Icons.add),
        label: Text(l10n.campaignsNewButton),
      ),
      body: campsAsync.when(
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
                    Icon(Icons.map_outlined, size: 56, color: colors.tertiary),
                    const SizedBox(height: 12),
                    Text(
                      l10n.campaignsEmptyTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(l10n.campaignsEmptyBody, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => context.push('/campaigns/new'),
                      icon: const Icon(Icons.add),
                      label: Text(l10n.campaignsNewButton),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => pickAndImportCampaignFlow(context, ref),
                      icon: const Icon(Icons.file_upload_outlined),
                      label: Text(l10n.campaignsImportButton),
                    ),
                  ],
                ),
              ),
            );
          }

          final normQuery = normalizeForSearch(_query);
          final filtered = list.where((c) {
            if (_statusFilter != null && c.status != _statusFilter) {
              return false;
            }
            if (normQuery.isEmpty) return true;
            return normalizeForSearch(c.name).contains(normQuery) ||
                normalizeForSearch(c.gmName).contains(normQuery);
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: l10n.campaignsSearchHint,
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
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    FilterChip(
                      label: Text(l10n.campaignsFilterAll),
                      selected: _statusFilter == null,
                      onSelected: (_) => setState(() => _statusFilter = null),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: Text(l10n.campaignsFilterActive),
                      selected: _statusFilter == CampaignStatus.active,
                      onSelected: (_) =>
                          setState(() => _statusFilter = CampaignStatus.active),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: Text(l10n.campaignsFilterPaused),
                      selected: _statusFilter == CampaignStatus.paused,
                      onSelected: (_) =>
                          setState(() => _statusFilter = CampaignStatus.paused),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: Text(l10n.campaignsFilterCompleted),
                      selected: _statusFilter == CampaignStatus.completed,
                      onSelected: (_) => setState(
                        () => _statusFilter = CampaignStatus.completed,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            l10n.campaignsEmptySearch,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 88),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          final gmLabel = item.gmIsBrom
                              ? l10n.campaignsGmBrom
                              : (item.gmName.trim().isEmpty
                                    ? item.status.ptBr
                                    : l10n.campaignsGmPrefix(item.gmName));
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: colors.tertiaryContainer,
                                foregroundColor: colors.onTertiaryContainer,
                                child: const Icon(Icons.map_outlined),
                              ),
                              title: Text(item.name),
                              subtitle: Text(
                                '$gmLabel · ${item.status.ptBr} · '
                                '${l10n.campaignsPartyCount(item.characterCount, item.referenceCount)}',
                              ),
                              trailing: PopupMenuButton<String>(
                                onSelected: (action) {
                                  if (action == 'export') {
                                    unawaited(_exportCampaign(item));
                                  } else if (action == 'edit') {
                                    context.push(
                                      '/campaigns/${Uri.encodeComponent(item.id)}/edit',
                                    );
                                  } else if (action == 'delete') {
                                    unawaited(_confirmDelete(item));
                                  }
                                },
                                itemBuilder: (context) => [
                                  PopupMenuItem(
                                    value: 'export',
                                    child: Text(l10n.campaignExportAction),
                                  ),
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text(l10n.commonEdit),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text(l10n.commonDelete),
                                  ),
                                ],
                              ),
                              onTap: () => context.push(
                                '/campaigns/${Uri.encodeComponent(item.id)}',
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

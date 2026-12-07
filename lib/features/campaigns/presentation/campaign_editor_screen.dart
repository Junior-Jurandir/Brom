import 'dart:convert';

import 'package:brom/app/providers.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:content_model/content_model.dart' hide Alignment;
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

class CampaignEditorScreen extends ConsumerStatefulWidget {
  const CampaignEditorScreen({super.key, this.campaignId});

  final String? campaignId;

  @override
  ConsumerState<CampaignEditorScreen> createState() =>
      _CampaignEditorScreenState();
}

class _CampaignEditorScreenState extends ConsumerState<CampaignEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _synopsisCtrl = TextEditingController();
  final _gmNameCtrl = TextEditingController();

  bool _loaded = false;
  bool _saving = false;
  bool _gmIsBrom = false;
  CampaignStatus _status = CampaignStatus.active;
  Set<String> _selectedSources = {'srd-5.1'};
  String? _coverBase64;
  CampaignDocument? _existing;

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  Future<void> _loadExisting() async {
    if (widget.campaignId == null) {
      setState(() => _loaded = true);
      return;
    }
    final existing = await ref
        .read(campaignRepositoryProvider)
        .getById(widget.campaignId!);
    if (!mounted) return;
    if (existing != null) {
      _existing = existing;
      _nameCtrl.text = existing.name;
      _synopsisCtrl.text = existing.synopsis;
      _gmNameCtrl.text = existing.gmName;
      _gmIsBrom = existing.gmIsBrom;
      _status = existing.status;
      _selectedSources = existing.sources.toSet();
      if (_selectedSources.isEmpty) _selectedSources.add('srd-5.1');
      _coverBase64 = existing.coverImageBase64;
    }
    setState(() => _loaded = true);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _synopsisCtrl.dispose();
    _gmNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickCover() async {
    final picked = await FilePicker.pickFile(type: FileType.image);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    setState(() => _coverBase64 = base64Encode(bytes));
  }

  Future<void> _save() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final doc = CampaignDocument(
        id: _existing?.id ?? const Uuid().v4(),
        name: _nameCtrl.text.trim(),
        synopsis: _synopsisCtrl.text.trim(),
        gmName: _gmIsBrom ? 'Brom' : _gmNameCtrl.text.trim(),
        gmIsBrom: _gmIsBrom,
        sources: _selectedSources.isEmpty
            ? const ['srd-5.1']
            : _selectedSources.toList(),
        status: _status,
        coverImageBase64: _coverBase64,
        characterIds: _existing?.characterIds ?? const [],
        referenceCharacters: _existing?.referenceCharacters ?? const [],
        createdAt: _existing?.createdAt ?? now,
        updatedAt: now,
      );
      await ref.read(campaignRepositoryProvider).save(doc);
      if (mounted) {
        if (widget.campaignId == null) {
          context.pushReplacement('/campaigns/${Uri.encodeComponent(doc.id)}');
        } else {
          context.pop();
        }
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final packs = ref.watch(contentPacksProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.campaignId == null
              ? l10n.campaignEditorNewTitle
              : l10n.campaignEditorEditTitle,
        ),
        actions: [
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(l10n.commonSave),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.campaignEditorNameLabel,
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? l10n.campaignEditorNameRequired
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _synopsisCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: l10n.campaignEditorSynopsisLabel,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _gmIsBrom,
                    title: Text(l10n.campaignEditorGmIsBromLabel),
                    onChanged: (v) => setState(() => _gmIsBrom = v),
                  ),
                  if (!_gmIsBrom) ...[
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _gmNameCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.campaignEditorGmNameLabel,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    l10n.campaignEditorStatusLabel,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<CampaignStatus>(
                    showSelectedIcon: false,
                    segments: [
                      for (final st in CampaignStatus.values)
                        ButtonSegment(value: st, label: Text(st.ptBr)),
                    ],
                    selected: {_status},
                    onSelectionChanged: (set) =>
                        setState(() => _status = set.first),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.campaignEditorSourcesLabel,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final pack in packs)
                        FilterChip(
                          label: Text(pack.name),
                          selected: _selectedSources.contains(pack.id),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedSources.add(pack.id);
                              } else if (_selectedSources.length > 1) {
                                _selectedSources.remove(pack.id);
                              }
                            });
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.campaignEditorCoverLabel,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  if (_coverBase64 != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        base64Decode(_coverBase64!),
                        height: 160,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _pickCover,
                        icon: const Icon(Icons.image_outlined),
                        label: Text(l10n.campaignEditorPickCover),
                      ),
                      if (_coverBase64 != null)
                        TextButton.icon(
                          onPressed: () => setState(() => _coverBase64 = null),
                          icon: const Icon(Icons.delete_outline),
                          label: Text(l10n.campaignEditorRemoveCover),
                        ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

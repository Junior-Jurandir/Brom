import 'package:brom/app/providers.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:brom_ai/brom_ai.dart';
import 'package:content_model/content_model.dart' hide Alignment;
import 'package:dnd_rules/dnd_rules.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

class SessionZeroScreen extends ConsumerStatefulWidget {
  const SessionZeroScreen({
    super.key,
    this.initialCharacterId,
    this.initialMode = 'oneShot',
  });

  final String? initialCharacterId;
  final String initialMode;

  @override
  ConsumerState<SessionZeroScreen> createState() => _SessionZeroScreenState();
}

class _SessionZeroScreenState extends ConsumerState<SessionZeroScreen> {
  final _themeCtrl = TextEditingController();
  final _lineCtrl = TextEditingController();
  final _veilCtrl = TextEditingController();

  late String _mode;
  String? _selectedCharacterId;
  AdventureTone _tone = AdventureTone.heroic;
  AdventureDuration _duration = AdventureDuration.short;
  bool _includeCompanion = false;
  bool _companionEditedByUser = false;
  bool _showDc = true;
  final Set<String> _lines = <String>{};
  final Set<String> _veils = <String>{};
  bool _creating = false;

  static const _presetLines = <String>[
    'Aranhas',
    'Tortura',
    'Violência extrema',
    'Altura',
  ];
  static const _presetVeils = <String>['Sangue explícito', 'Romance', 'Luto'];

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode == 'campaign' ? 'campaign' : 'oneShot';
    _selectedCharacterId = widget.initialCharacterId;
  }

  @override
  void dispose() {
    _themeCtrl.dispose();
    _lineCtrl.dispose();
    _veilCtrl.dispose();
    super.dispose();
  }

  Future<void> _startAdventure() async {
    final l10n = AppLocalizations.of(context);
    final charId = _selectedCharacterId;
    if (charId == null) return;

    final cfg =
        ref.read(aiConfigControllerProvider).value ?? AiConfigState.defaults();
    final apiKey =
        await ref.read(secureKeyStoreProvider).readApiKey(cfg.activeProvider) ??
        '';
    if (!mounted) return;

    if (apiKey.trim().isEmpty) {
      await showDialog<void>(
        context: context,
        builder: (dlgCtx) => AlertDialog(
          title: Text(l10n.bromSessionZeroMissingKeyTitle),
          content: Text(l10n.bromSessionZeroMissingKeyBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dlgCtx).pop(),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dlgCtx).pop();
                context.push('/settings/ai');
              },
              child: Text(l10n.bromAdvisorOpenSettingsAction),
            ),
          ],
        ),
      );
      return;
    }

    setState(() => _creating = true);
    try {
      final charDoc = await ref
          .read(characterRepositoryProvider)
          .getById(charId);
      if (charDoc == null || !mounted) return;
      final content =
          ref.read(activeContentIndexProvider).value ?? ContentIndex();
      final sheet = computeSheet(charDoc, content);

      final sessionZero = SessionZeroConfig(
        tone: _tone,
        duration: _duration,
        customTheme: _themeCtrl.text.trim(),
        lines: _lines.toList(),
        veils: _veils.toList(),
        showDc: _showDc,
        includeCompanion: _includeCompanion,
      );

      final provider = ref.read(llmProviderFactoryProvider)(cfg.activeProvider);
      final orchestrator = BromOneShotOrchestrator(provider: provider);
      final generated = await orchestrator.generateBlueprint(
        apiKey: apiKey,
        model: cfg.activeModel,
        character: charDoc,
        content: content,
        sessionZero: sessionZero,
      );

      if (!mounted) return;
      final now = DateTime.now();
      final firstSceneId = generated.blueprint.scenes.isEmpty
          ? 'scene_1'
          : generated.blueprint.scenes.first.id;
      final companion = _includeCompanion
          ? buildCompanionPreset(sheet.totalLevel)
          : null;

      String? createdCampaignId;
      if (_mode == 'campaign') {
        createdCampaignId = const Uuid().v4();
        final campaignDoc = CampaignDocument(
          id: createdCampaignId,
          name: generated.blueprint.title,
          synopsis: generated.blueprint.premise,
          gmName: 'Brom',
          gmIsBrom: true,
          sources: const ['srd-5.1'],
          status: CampaignStatus.active,
          characterIds: [charDoc.id],
          createdAt: now,
          updatedAt: now,
        );
        await ref.read(campaignRepositoryProvider).save(campaignDoc);

        final memRepo = ref.read(memoryRepositoryProvider);
        for (var i = 0; i < generated.blueprint.npcs.length; i++) {
          final npc = generated.blueprint.npcs[i];
          await memRepo.save(
            MemoryEntry(
              id: 'mem_${createdCampaignId}_npc_$i',
              scopeId: createdCampaignId,
              kind: MemoryEntryKind.npc,
              title: npc.name,
              body: '${npc.role}. ${npc.motivation}'.trim(),
              keywords: [npc.name, npc.role],
              sessionIndex: 1,
              updatedAt: now,
            ),
          );
        }
      }

      final doc = AdventureDocument(
        id: const Uuid().v4(),
        mode: _mode,
        campaignId: createdCampaignId,
        sessionNumber: 1,
        sessionActive: true,
        title: generated.blueprint.title,
        characterId: charDoc.id,
        sessionZero: sessionZero,
        blueprint: generated.blueprint,
        worldState: AdventureWorldState(
          currentSceneId: firstSceneId,
          visitedSceneIds: [firstSceneId],
          companion: companion,
        ),
        providerId: cfg.activeProvider,
        modelId: cfg.activeModel,
        totalInputTokens: generated.inputTokens,
        totalOutputTokens: generated.outputTokens,
        createdAt: now,
        updatedAt: now,
      );

      await ref.read(adventureRepositoryProvider).save(doc);
      if (!mounted) return;
      context.pushReplacement('/brom/adventure/${Uri.encodeComponent(doc.id)}');
    } on LlmFailure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final charsAsync = ref.watch(charactersProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.bromSessionZeroTitle)),
      body: charsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.commonErrorLoading)),
        data: (chars) {
          if (chars.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.person_add_outlined,
                          size: 40,
                          color: colors.primary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.bromSessionZeroNoCharsTitle,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.bromSessionZeroNoCharsBody,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 14),
                        FilledButton(
                          onPressed: () => context.push('/characters/new'),
                          child: Text(l10n.bromSessionZeroCreateCharAction),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          if (_selectedCharacterId == null ||
              !chars.any((c) => c.id == _selectedCharacterId)) {
            _selectedCharacterId = chars.first.id;
          }
          final selectedChar = chars.firstWhere(
            (c) => c.id == _selectedCharacterId,
          );
          if (!_companionEditedByUser) {
            _includeCompanion = selectedChar.totalLevel <= 2;
          }
          final companionPreset = buildCompanionPreset(selectedChar.totalLevel);

          return Stack(
            children: [
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: 'oneShot',
                        label: Text(l10n.bromModeOneShot),
                      ),
                      ButtonSegment(
                        value: 'campaign',
                        label: Text(l10n.bromModeCampaign),
                      ),
                    ],
                    selected: {_mode},
                    onSelectionChanged: (s) => setState(() => _mode = s.first),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.bromSessionZeroCharLabel,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  for (final c in chars)
                    Card(
                      color: c.id == selectedChar.id
                          ? colors.primaryContainer
                          : null,
                      child: ListTile(
                        leading: CircleAvatar(child: Text('${c.totalLevel}')),
                        title: Text(c.name),
                        subtitle: Text(c.summary),
                        trailing: c.id == selectedChar.id
                            ? Icon(Icons.check_circle, color: colors.primary)
                            : const Icon(Icons.circle_outlined),
                        onTap: () {
                          setState(() {
                            _selectedCharacterId = c.id;
                            if (!_companionEditedByUser) {
                              _includeCompanion = c.totalLevel <= 2;
                            }
                          });
                        },
                      ),
                    ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    value: _includeCompanion,
                    onChanged: (v) {
                      setState(() {
                        _companionEditedByUser = true;
                        _includeCompanion = v;
                      });
                    },
                    title: Text(
                      l10n.bromSessionZeroCompanionToggle(companionPreset.name),
                    ),
                    subtitle: selectedChar.totalLevel <= 2
                        ? Text(l10n.bromSessionZeroCompanionRecommended)
                        : null,
                  ),
                  const Divider(height: 24),
                  Text(
                    l10n.bromSessionZeroToneLabel,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final t in AdventureTone.values)
                        ChoiceChip(
                          label: Text(t.ptBr),
                          selected: _tone == t,
                          onSelected: (_) => setState(() => _tone = t),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.bromSessionZeroDurationLabel,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<AdventureDuration>(
                    showSelectedIcon: false,
                    segments: [
                      for (final d in AdventureDuration.values)
                        ButtonSegment(value: d, label: Text(d.ptBr)),
                    ],
                    selected: {_duration},
                    onSelectionChanged: (s) =>
                        setState(() => _duration = s.first),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _themeCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.bromSessionZeroThemeLabel,
                      hintText: l10n.bromSessionZeroThemeHint,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.bromSessionZeroLinesLabel,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final item in {..._presetLines, ..._lines})
                        FilterChip(
                          label: Text(item),
                          selected: _lines.contains(item),
                          onSelected: (sel) {
                            setState(() {
                              if (sel) {
                                _lines.add(item);
                              } else {
                                _lines.remove(item);
                              }
                            });
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _lineCtrl,
                          decoration: InputDecoration(
                            hintText: l10n.bromSessionZeroCustomSafetyHint,
                            isDense: true,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.outlined(
                        onPressed: () {
                          final txt = _lineCtrl.text.trim();
                          if (txt.isEmpty) return;
                          setState(() {
                            _lines.add(txt);
                            _lineCtrl.clear();
                          });
                        },
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.bromSessionZeroVeilsLabel,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final item in {..._presetVeils, ..._veils})
                        FilterChip(
                          label: Text(item),
                          selected: _veils.contains(item),
                          onSelected: (sel) {
                            setState(() {
                              if (sel) {
                                _veils.add(item);
                              } else {
                                _veils.remove(item);
                              }
                            });
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _veilCtrl,
                          decoration: InputDecoration(
                            hintText: l10n.bromSessionZeroCustomSafetyHint,
                            isDense: true,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.outlined(
                        onPressed: () {
                          final txt = _veilCtrl.text.trim();
                          if (txt.isEmpty) return;
                          setState(() {
                            _veils.add(txt);
                            _veilCtrl.clear();
                          });
                        },
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    value: _showDc,
                    onChanged: (v) => setState(() => _showDc = v),
                    title: Text(l10n.bromSessionZeroShowDcToggle),
                    subtitle: Text(l10n.bromSessionZeroShowDcHint),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: _creating ? null : _startAdventure,
                    icon: const Icon(Icons.local_fire_department),
                    label: Text(l10n.bromSessionZeroStartButton),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
              if (_creating)
                Positioned.fill(
                  child: ColoredBox(
                    color: colors.scrim.withValues(alpha: 0.45),
                    child: Center(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const CircularProgressIndicator(),
                              const SizedBox(height: 14),
                              Text(l10n.bromSessionZeroPreparing),
                            ],
                          ),
                        ),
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

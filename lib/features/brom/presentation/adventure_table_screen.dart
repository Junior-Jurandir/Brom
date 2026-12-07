import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:brom/app/providers.dart';
import 'package:brom/core/platform/file_export.dart';
import 'package:brom/core/widgets/simple_markdown_view.dart';
import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:brom_ai/brom_ai.dart';
import 'package:content_model/content_model.dart' hide Alignment;
import 'package:dnd_rules/dnd_rules.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

class AdventureTableScreen extends ConsumerStatefulWidget {
  const AdventureTableScreen({super.key, required this.adventureId});

  final String adventureId;

  @override
  ConsumerState<AdventureTableScreen> createState() =>
      _AdventureTableScreenState();
}

class _AdventureTableScreenState extends ConsumerState<AdventureTableScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  bool _busy = false;
  bool _autoStarted = false;
  String _streamingText = '';
  String? _activeToolName;
  LlmFailure? _lastError;

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<(AiConfigState, String)?> _requireApiConfig() async {
    final cfg =
        ref.read(aiConfigControllerProvider).value ?? AiConfigState.defaults();
    final apiKey =
        await ref.read(secureKeyStoreProvider).readApiKey(cfg.activeProvider) ??
        '';
    if (apiKey.trim().isEmpty) {
      if (mounted) {
        setState(() {
          _lastError = const LlmFailure(
            LlmFailureKind.invalidKey,
            'Chave de API não configurada para o provedor ativo.',
          );
        });
      }
      return null;
    }
    return (cfg, apiKey);
  }

  Future<void> _consumeStream(
    Stream<OneShotStreamEvent> stream, {
    required ContentIndex content,
    required CharacterDocument initialCharacter,
    required AdventureDocument initialAdventure,
  }) async {
    var latestChar = initialCharacter;
    var latestAdv = initialAdventure;
    PendingRollRequest? pendingRollRequested;
    LlmFailure? failure;

    await for (final ev in stream) {
      if (!mounted) return;
      switch (ev) {
        case OneShotToolActivity(:final toolName):
          setState(() => _activeToolName = toolName);
        case OneShotTextDelta(:final delta):
          setState(() {
            _activeToolName = null;
            _streamingText += delta;
          });
          _scrollToBottom();
        case OneShotEventEmitted():
          break;
        case OneShotStateUpdated(:final character, :final adventure):
          latestChar = character;
          latestAdv = adventure;
          await _persistStates(latestChar, latestAdv, content);
        case OneShotRollRequested(
          :final request,
          :final character,
          :final adventure,
        ):
          latestChar = character;
          latestAdv = adventure;
          pendingRollRequested = request;
          await _persistStates(latestChar, latestAdv, content);
        case OneShotTurnDone(:final character, :final adventure):
          latestChar = character;
          latestAdv = adventure;
          await _persistStates(latestChar, latestAdv, content);
        case OneShotError(failure: final err):
          failure = err;
      }
    }

    if (!mounted) return;
    setState(() {
      _busy = false;
      _streamingText = '';
      _activeToolName = null;
      _lastError = failure;
    });
    _scrollToBottom();

    if (pendingRollRequested != null) {
      await _openRollModal(
        adventure: latestAdv,
        character: latestChar,
        content: content,
        pendingRoll: pendingRollRequested,
      );
    }
  }

  Future<void> _persistStates(
    CharacterDocument charDoc,
    AdventureDocument advDoc,
    ContentIndex content,
  ) async {
    await ref
        .read(characterRepositoryProvider)
        .save(charDoc, summary: buildCharacterSummary(charDoc, content));
    await ref.read(adventureRepositoryProvider).save(advDoc);
    if (advDoc.worldState.memories.isNotEmpty) {
      final scopeId = advDoc.campaignId ?? advDoc.id;
      final now = DateTime.now();
      final mirrored = <MemoryEntry>[
        for (var i = 0; i < advDoc.worldState.memories.length; i++)
          if ((advDoc.worldState.memories[i]['title'] as String?)
                  ?.trim()
                  .isNotEmpty ==
              true)
            MemoryEntry(
              id: 'mem_${scopeId}_s${advDoc.sessionNumber}_live_$i',
              scopeId: scopeId,
              kind: MemoryEntryKind.parse(
                advDoc.worldState.memories[i]['kind'] as String?,
              ),
              title: (advDoc.worldState.memories[i]['title'] as String).trim(),
              body:
                  (advDoc.worldState.memories[i]['body'] as String?)?.trim() ??
                  '',
              keywords:
                  (advDoc.worldState.memories[i]['keywords']
                              as List<Object?>? ??
                          const [])
                      .whereType<String>()
                      .toList(),
              sessionIndex: advDoc.sessionNumber,
              updatedAt: now,
            ),
      ];
      await ref
          .read(memoryRepositoryProvider)
          .upsertPreservingUserEdits(mirrored);
    }
  }

  Future<List<MemoryEntry>> _loadScopeMemories(AdventureDocument adv) {
    return ref
        .read(memoryRepositoryProvider)
        .getByScope(adv.campaignId ?? adv.id);
  }

  Future<void> _startOpening(
    AdventureDocument adv,
    CharacterDocument charDoc,
    ContentIndex content,
  ) async {
    if (_busy || _autoStarted) return;
    _autoStarted = true;
    final creds = await _requireApiConfig();
    if (creds == null || !mounted) return;
    final (cfg, apiKey) = creds;
    final unitSystem =
        ref.read(unitSystemControllerProvider).value ?? UnitSystem.metric;
    final memories = await _loadScopeMemories(adv);
    if (!mounted) return;
    final provider = ref.read(llmProviderFactoryProvider)(cfg.activeProvider);
    final orchestrator = BromOneShotOrchestrator(provider: provider);

    setState(() {
      _busy = true;
      _lastError = null;
      _streamingText = '';
      _activeToolName = null;
    });
    try {
      await _consumeStream(
        orchestrator.startAdventure(
          apiKey: apiKey,
          model: cfg.activeModel,
          useNativeTools: cfg.activeUseNativeTools,
          adventure: adv,
          character: charDoc,
          content: content,
          longTermMemories: memories,
          unitSystem: unitSystem,
        ),
        content: content,
        initialCharacter: charDoc,
        initialAdventure: adv,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendPlayerMessage(
    AdventureDocument adv,
    CharacterDocument charDoc,
    ContentIndex content, [
    String? preset,
  ]) async {
    final text = (preset ?? _inputCtrl.text).trim();
    if (_busy || text.isEmpty || adv.worldState.pendingRoll != null) return;
    if (preset == null) _inputCtrl.clear();

    final creds = await _requireApiConfig();
    if (creds == null || !mounted) return;
    final (cfg, apiKey) = creds;
    final unitSystem =
        ref.read(unitSystemControllerProvider).value ?? UnitSystem.metric;
    final memories = await _loadScopeMemories(adv);
    if (!mounted) return;
    final provider = ref.read(llmProviderFactoryProvider)(cfg.activeProvider);
    final orchestrator = BromOneShotOrchestrator(provider: provider);

    setState(() {
      _busy = true;
      _lastError = null;
      _streamingText = '';
      _activeToolName = null;
    });
    _scrollToBottom();

    try {
      await _consumeStream(
        orchestrator.runPlayerTurn(
          apiKey: apiKey,
          model: cfg.activeModel,
          useNativeTools: cfg.activeUseNativeTools,
          adventure: adv,
          character: charDoc,
          content: content,
          playerMessage: text,
          longTermMemories: memories,
          unitSystem: unitSystem,
        ),
        content: content,
        initialCharacter: charDoc,
        initialAdventure: adv,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openRollModal({
    required AdventureDocument adventure,
    required CharacterDocument character,
    required ContentIndex content,
    required PendingRollRequest pendingRoll,
  }) async {
    final sheet = computeSheet(character, content);
    final int modifier;
    final String checkLabel;
    if (pendingRoll.isSavingThrow) {
      modifier = sheet.savingThrows[pendingRoll.ability]?.total ?? 0;
      checkLabel = 'Salvaguarda de ${pendingRoll.ability.ptBr}';
    } else if (pendingRoll.skill != null) {
      modifier = sheet.skills[pendingRoll.skill!]?.bonus ?? 0;
      checkLabel = 'Teste de ${pendingRoll.skill!.ptBr}';
    } else {
      modifier = sheet.abilityModifiers[pendingRoll.ability] ?? 0;
      checkLabel = 'Teste de ${pendingRoll.ability.ptBr}';
    }

    final submission =
        await showModalBottomSheet<
          ({int natural, List<int> all, bool isPhysical})
        >(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (_) => _RollModalSheet(
            checkLabel: checkLabel,
            reason: pendingRoll.reason,
            showDc: adventure.sessionZero.showDc,
            dc: pendingRoll.dc,
            modifier: modifier,
            advantage: pendingRoll.advantage,
            disadvantage: pendingRoll.disadvantage,
          ),
        );

    if (submission == null || !mounted) return;
    final creds = await _requireApiConfig();
    if (creds == null || !mounted) return;
    final (cfg, apiKey) = creds;
    final unitSystem =
        ref.read(unitSystemControllerProvider).value ?? UnitSystem.metric;
    final memories = await _loadScopeMemories(adventure);
    if (!mounted) return;
    final provider = ref.read(llmProviderFactoryProvider)(cfg.activeProvider);
    final orchestrator = BromOneShotOrchestrator(provider: provider);

    setState(() {
      _busy = true;
      _lastError = null;
      _streamingText = '';
      _activeToolName = null;
    });
    try {
      await _consumeStream(
        orchestrator.submitRollOutcome(
          apiKey: apiKey,
          model: cfg.activeModel,
          useNativeTools: cfg.activeUseNativeTools,
          adventure: adventure,
          character: character,
          content: content,
          pendingRoll: pendingRoll,
          naturalRoll: submission.natural,
          allRolls: submission.all,
          modifier: modifier,
          isPhysicalDie: submission.isPhysical,
          longTermMemories: memories,
          unitSystem: unitSystem,
        ),
        content: content,
        initialCharacter: character,
        initialAdventure: adventure,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _undoEvent(
    AdventureDocument adv,
    AdventureTurn turn,
    AdventureEventCard ev,
    ContentIndex content,
  ) async {
    final l10n = AppLocalizations.of(context);
    final snap = ev.characterSnapshotBeforeJson;
    if (snap == null || ev.undone) return;

    final restoredChar = CharacterDocument.fromJson(snap);
    final nextTurns = adv.turns.map((t) {
      if (t.id != turn.id) return t;
      return t.copyWith(
        events: t.events
            .map((e) => e.id == ev.id ? e.copyWith(undone: true) : e)
            .toList(),
      );
    }).toList();
    final nextAdv = adv.copyWith(turns: nextTurns, updatedAt: DateTime.now());
    await _persistStates(restoredChar, nextAdv, content);
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.bromTableUndoDoneSnackbar)));
    }
  }

  Future<void> _promptXCard(
    AdventureDocument adv,
    CharacterDocument charDoc,
    ContentIndex content,
  ) async {
    final topic = await showDialog<String>(
      context: context,
      builder: (_) => const _XCardDialog(),
    );

    if (topic == null || !mounted || _busy) return;
    final creds = await _requireApiConfig();
    if (creds == null || !mounted) return;
    final (cfg, apiKey) = creds;
    final unitSystem =
        ref.read(unitSystemControllerProvider).value ?? UnitSystem.metric;
    final memories = await _loadScopeMemories(adv);
    if (!mounted) return;
    final provider = ref.read(llmProviderFactoryProvider)(cfg.activeProvider);
    final orchestrator = BromOneShotOrchestrator(provider: provider);

    setState(() {
      _busy = true;
      _lastError = null;
      _streamingText = '';
      _activeToolName = null;
    });
    try {
      await _consumeStream(
        orchestrator.triggerXCard(
          apiKey: apiKey,
          model: cfg.activeModel,
          useNativeTools: cfg.activeUseNativeTools,
          adventure: adv,
          character: charDoc,
          content: content,
          longTermMemories: memories,
          topic: topic,
          unitSystem: unitSystem,
        ),
        content: content,
        initialCharacter: charDoc,
        initialAdventure: adv,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _endCampaignSession(
    AdventureDocument adv,
    CharacterDocument charDoc,
    ContentIndex content,
  ) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        title: Text(l10n.bromEndSessionAction(adv.sessionNumber)),
        content: Text(l10n.bromEndSessionConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dlgCtx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dlgCtx).pop(true),
            child: Text(l10n.commonConfirm),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final cfg =
        ref.read(aiConfigControllerProvider).value ?? AiConfigState.defaults();
    final apiKey =
        await ref.read(secureKeyStoreProvider).readApiKey(cfg.activeProvider) ??
        'fake-offline';
    if (!mounted) return;

    setState(() => _busy = true);
    try {
      final memories = await _loadScopeMemories(adv);
      final provider = ref.read(llmProviderFactoryProvider)(cfg.activeProvider);
      final orchestrator = BromOneShotOrchestrator(provider: provider);
      final result = await orchestrator.endCampaignSession(
        apiKey: apiKey,
        model: cfg.activeModel,
        adventure: adv,
        character: charDoc,
        content: content,
        longTermMemories: memories,
      );

      await ref.read(adventureRepositoryProvider).save(result.adventure);
      await ref
          .read(memoryRepositoryProvider)
          .upsertPreservingUserEdits(result.extractedMemories);

      if (adv.campaignId != null) {
        final campRepo = ref.read(campaignRepositoryProvider);
        final now = DateTime.now();
        await campRepo.saveSession(
          SessionLogDocument(
            id: const Uuid().v4(),
            campaignId: adv.campaignId!,
            number: result.sessionNumber,
            date: now,
            title: result.sessionTitle,
            summary: result.chronicleSummary,
            createdAt: now,
            updatedAt: now,
          ),
        );

        final existingNotes = await campRepo.getNotes(adv.campaignId!);
        for (final m in result.extractedMemories) {
          final noteKind = switch (m.kind) {
            MemoryEntryKind.npc => CampaignNoteKind.npc,
            MemoryEntryKind.location => CampaignNoteKind.location,
            MemoryEntryKind.faction => CampaignNoteKind.faction,
            MemoryEntryKind.quest => CampaignNoteKind.quest,
            MemoryEntryKind.fact => CampaignNoteKind.note,
            MemoryEntryKind.chronicle => null,
          };
          if (noteKind == null) continue;
          final normTitle = normalizeForSearch(m.title);
          final alreadyExists = existingNotes.any(
            (n) =>
                n.kind == noteKind && normalizeForSearch(n.title) == normTitle,
          );
          if (alreadyExists) continue;
          await campRepo.saveNote(
            CampaignNoteDocument(
              id: const Uuid().v4(),
              campaignId: adv.campaignId!,
              kind: noteKind,
              title: m.title,
              body: m.body,
              questStatus: noteKind == CampaignNoteKind.quest
                  ? QuestStatus.open
                  : null,
              tags: m.keywords,
              createdAt: now,
              updatedAt: now,
            ),
          );
        }
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _startNextSession(
    AdventureDocument adv,
    CharacterDocument charDoc,
    ContentIndex content,
  ) async {
    if (_busy) return;
    final creds = await _requireApiConfig();
    if (creds == null || !mounted) return;
    final (cfg, apiKey) = creds;
    final unitSystem =
        ref.read(unitSystemControllerProvider).value ?? UnitSystem.metric;
    final memories = await _loadScopeMemories(adv);
    if (!mounted) return;
    final provider = ref.read(llmProviderFactoryProvider)(cfg.activeProvider);
    final orchestrator = BromOneShotOrchestrator(provider: provider);

    setState(() {
      _busy = true;
      _lastError = null;
      _streamingText = '';
      _activeToolName = null;
    });
    try {
      await _consumeStream(
        orchestrator.startNextCampaignSession(
          apiKey: apiKey,
          model: cfg.activeModel,
          useNativeTools: cfg.activeUseNativeTools,
          adventure: adv,
          character: charDoc,
          content: content,
          longTermMemories: memories,
          unitSystem: unitSystem,
        ),
        content: content,
        initialCharacter: charDoc,
        initialAdventure: adv,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _finishAdventure(
    AdventureDocument adv,
    CharacterDocument charDoc,
    ContentIndex content,
  ) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        title: Text(l10n.bromTableFinishAdventure),
        content: Text(l10n.bromTableFinishConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dlgCtx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dlgCtx).pop(true),
            child: Text(l10n.commonConfirm),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final cfg =
        ref.read(aiConfigControllerProvider).value ?? AiConfigState.defaults();
    final apiKey =
        await ref.read(secureKeyStoreProvider).readApiKey(cfg.activeProvider) ??
        'fake-offline';
    if (!mounted) return;

    setState(() => _busy = true);
    try {
      final provider = ref.read(llmProviderFactoryProvider)(cfg.activeProvider);
      final orchestrator = BromOneShotOrchestrator(provider: provider);
      final finished = await orchestrator.finishAdventure(
        apiKey: apiKey,
        model: cfg.activeModel,
        adventure: adv,
        character: charDoc,
        content: content,
      );
      await ref.read(adventureRepositoryProvider).save(finished.adventure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportMarkdown(
    AdventureDocument adv,
    String characterName,
  ) async {
    final l10n = AppLocalizations.of(context);
    final md = exportAdventureToMarkdown(adv, characterName: characterName);
    final filename = sanitizeExportFilename(adv.title, '.md');
    await ref.read(fileExporterProvider)(
      bytes: Uint8List.fromList(utf8.encode(md)),
      filename: filename,
      mimeType: 'text/markdown',
      subject: adv.title,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.bromTableExportSuccess(filename))),
      );
    }
  }

  void _showQuickSheet(
    BuildContext context,
    CharacterDocument charDoc,
    ComputedSheet sheet,
    ContentIndex content,
  ) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    charDoc.name,
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    context.push(
                      '/characters/${Uri.encodeComponent(charDoc.id)}',
                    );
                  },
                  child: Text(l10n.bromTableOpenFullSheet),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text('CA ${sheet.armorClass.total}')),
                Chip(
                  label: Text(
                    'PV ${charDoc.state.hpCurrent}/${sheet.hpMax.total}',
                  ),
                ),
                Chip(
                  label: Text(
                    'Iniciativa ${sheet.initiative.total >= 0 ? '+' : ''}${sheet.initiative.total}',
                  ),
                ),
                Chip(label: Text('XP ${charDoc.xp}')),
              ],
            ),
            if (sheet.attacks.isNotEmpty) ...[
              const Divider(height: 20),
              for (final atk in sheet.attacks)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(atk.name),
                  subtitle: Text(
                    '${atk.toHit >= 0 ? '+' : ''}${atk.toHit} · '
                    '${atk.damageDice}${atk.damageBonus >= 0 ? '+${atk.damageBonus}' : '${atk.damageBonus}'} '
                    '${atk.damageType.ptBr.toLowerCase()}',
                  ),
                ),
            ],
            if (charDoc.state.conditions.isNotEmpty) ...[
              const Divider(height: 16),
              Wrap(
                spacing: 6,
                children: [
                  for (final c in charDoc.state.conditions)
                    Chip(label: Text(c.ptBr)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _combatNextTurn(AdventureDocument adv) async {
    final combat = adv.worldState.combat;
    if (combat == null || !combat.active || combat.combatants.isEmpty) return;
    var nextIdx = combat.turnIndex;
    var nextRound = combat.round;
    for (var i = 0; i < combat.combatants.length; i++) {
      nextIdx++;
      if (nextIdx >= combat.combatants.length) {
        nextIdx = 0;
        nextRound++;
      }
      if (!combat.combatants[nextIdx].isDefeated) break;
    }
    final nextAdv = adv.copyWith(
      worldState: adv.worldState.copyWith(
        combat: combat.copyWith(round: nextRound, turnIndex: nextIdx),
      ),
      updatedAt: DateTime.now(),
    );
    await ref.read(adventureRepositoryProvider).save(nextAdv);
  }

  Future<void> _combatEnd(AdventureDocument adv) async {
    final nextAdv = adv.copyWith(
      worldState: adv.worldState.copyWith(clearCombat: true),
      updatedAt: DateTime.now(),
    );
    await ref.read(adventureRepositoryProvider).save(nextAdv);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final advAsync = ref.watch(adventureByIdProvider(widget.adventureId));
    final content =
        ref.watch(activeContentIndexProvider).value ?? ContentIndex();

    return advAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.bromTitle)),
        body: Center(child: Text(l10n.commonErrorLoading)),
      ),
      data: (adv) {
        if (adv == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.bromTitle)),
            body: Center(child: Text(l10n.commonErrorLoading)),
          );
        }

        final charAsync = ref.watch(characterByIdProvider(adv.characterId));
        return charAsync.when(
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (_, _) => Scaffold(
            appBar: AppBar(title: Text(adv.title)),
            body: Center(child: Text(l10n.commonErrorLoading)),
          ),
          data: (charDoc) {
            if (charDoc == null) {
              return Scaffold(
                appBar: AppBar(title: Text(adv.title)),
                body: Center(child: Text(l10n.commonErrorLoading)),
              );
            }
            final sheet = computeSheet(charDoc, content);

            if (adv.turns.isEmpty &&
                adv.status == AdventureStatus.active &&
                !_autoStarted) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _startOpening(adv, charDoc, content);
              });
            }

            final pendingRoll = adv.worldState.pendingRoll;
            final combat = adv.worldState.combat;
            final companion = adv.worldState.companion;
            final lastBrom = adv.turns
                .where((t) => t.role == 'brom' && t.suggestions.isNotEmpty)
                .lastOrNull;
            final suggestions = lastBrom?.suggestions ?? const <String>[];

            return Scaffold(
              appBar: AppBar(
                title: Text(adv.title, overflow: TextOverflow.ellipsis),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: ActionChip(
                      avatar: const Icon(Icons.favorite_outline, size: 16),
                      label: Text(
                        l10n.bromTableHpPill(
                          charDoc.state.hpCurrent,
                          sheet.hpMax.total,
                        ),
                      ),
                      onPressed: () =>
                          _showQuickSheet(context, charDoc, sheet, content),
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) async {
                      switch (value) {
                        case 'toggle_dc':
                          final updated = adv.copyWith(
                            sessionZero: adv.sessionZero.copyWith(
                              showDc: !adv.sessionZero.showDc,
                            ),
                            updatedAt: DateTime.now(),
                          );
                          await ref
                              .read(adventureRepositoryProvider)
                              .save(updated);
                        case 'end_session':
                          await _endCampaignSession(adv, charDoc, content);
                        case 'memory':
                          if (context.mounted) {
                            final scope = adv.campaignId ?? adv.id;
                            unawaited(
                              context.push(
                                '/brom/memory/${Uri.encodeComponent(scope)}',
                              ),
                            );
                          }
                        case 'open_campaign':
                          if (context.mounted && adv.campaignId != null) {
                            unawaited(
                              context.push(
                                '/campaigns/${Uri.encodeComponent(adv.campaignId!)}',
                              ),
                            );
                          }
                        case 'finish':
                          await _finishAdventure(adv, charDoc, content);
                        case 'export_md':
                          await _exportMarkdown(adv, charDoc.name);
                        case 'settings_ai':
                          if (context.mounted) {
                            unawaited(context.push('/settings/ai'));
                          }
                      }
                    },
                    itemBuilder: (_) => [
                      if (adv.isCampaign &&
                          adv.sessionActive &&
                          adv.status == AdventureStatus.active)
                        PopupMenuItem(
                          value: 'end_session',
                          child: Text(
                            l10n.bromEndSessionAction(adv.sessionNumber),
                          ),
                        ),
                      PopupMenuItem(
                        value: 'memory',
                        child: Text(l10n.bromOpenMemoryAction),
                      ),
                      if (adv.campaignId != null)
                        PopupMenuItem(
                          value: 'open_campaign',
                          child: Text(l10n.bromOpenCampaignAction),
                        ),
                      PopupMenuItem(
                        value: 'toggle_dc',
                        child: Text(
                          adv.sessionZero.showDc
                              ? l10n.bromTableHideDc
                              : l10n.bromTableToggleShowDc,
                        ),
                      ),
                      if (adv.status == AdventureStatus.active)
                        PopupMenuItem(
                          value: 'finish',
                          child: Text(l10n.bromTableFinishAdventure),
                        ),
                      PopupMenuItem(
                        value: 'export_md',
                        child: Text(l10n.bromTableExportMarkdown),
                      ),
                      PopupMenuItem(
                        value: 'settings_ai',
                        child: Text(l10n.bromConfigureAiAction),
                      ),
                    ],
                  ),
                ],
              ),
              body: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    color: colors.surfaceContainerLow,
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (adv.isCampaign)
                          Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              l10n.bromCampaignSessionTitle(adv.sessionNumber),
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ),
                        Text(
                          '${charDoc.name} · CA ${sheet.armorClass.total}',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        if (companion != null)
                          Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              '${companion.name} · PV ${companion.hpCurrent}/${companion.hpMax}',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ),
                        Text(
                          l10n.bromAdvisorTokensLabel(adv.totalTokens),
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  if (adv.totalTokens >= 25000)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      color: colors.tertiaryContainer,
                      child: Text(
                        l10n.bromAdvisorTokenLimitWarning,
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: colors.onTertiaryContainer),
                      ),
                    ),
                  if (combat != null && combat.active)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      color: colors.secondaryContainer.withValues(alpha: 0.6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.bromTableCombatRound(combat.round),
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                              ),
                              TextButton(
                                onPressed: () => _combatNextTurn(adv),
                                child: Text(l10n.bromTableNextTurnAction),
                              ),
                              TextButton(
                                onPressed: () => _combatEnd(adv),
                                child: Text(l10n.bromTableEndCombatAction),
                              ),
                            ],
                          ),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (
                                  var i = 0;
                                  i < combat.combatants.length;
                                  i++
                                )
                                  Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: Builder(
                                      builder: (_) {
                                        final c = combat.combatants[i];
                                        final active = i == combat.turnIndex;
                                        return Chip(
                                          backgroundColor: active
                                              ? colors.primaryContainer
                                              : null,
                                          label: Text(
                                            '${c.name} (${c.hpCurrent}/${c.hpMax})',
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: ListView(
                      controller: _scrollCtrl,
                      padding: const EdgeInsets.all(12),
                      children: [
                        for (final turn in adv.turns) ...[
                          if (turn.role == 'player' && turn.content.isNotEmpty)
                            Align(
                              alignment: Alignment.centerRight,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 520,
                                ),
                                child: Card(
                                  color: colors.primaryContainer,
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Text(
                                      turn.content,
                                      style: Theme.of(ctxText(context))
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: colors.onPrimaryContainer,
                                          ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (turn.role == 'brom' && turn.content.isNotEmpty)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 640,
                                ),
                                child: Card(
                                  color: colors.surfaceContainerHighest,
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: SimpleMarkdownView(
                                      data: turn.content,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          for (final ev in turn.events)
                            _EventCardTile(
                              event: ev,
                              onUndo:
                                  ev.undoable &&
                                      !ev.undone &&
                                      ev.characterSnapshotBeforeJson != null
                                  ? () => _undoEvent(adv, turn, ev, content)
                                  : null,
                            ),
                        ],
                        if (_busy)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 640),
                              child: Card(
                                color: colors.surfaceContainerHighest,
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (_activeToolName != null)
                                        Text(
                                          l10n.bromAdvisorConsultingTool(
                                            _activeToolName!,
                                          ),
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium
                                              ?.copyWith(color: colors.primary),
                                        ),
                                      if (_streamingText.isNotEmpty)
                                        SimpleMarkdownView(data: _streamingText)
                                      else
                                        const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (_lastError != null)
                          Card(
                            color: colors.errorContainer,
                            child: ListTile(
                              leading: Icon(
                                Icons.error_outline,
                                color: colors.onErrorContainer,
                              ),
                              title: Text(
                                _lastError!.message,
                                style: TextStyle(
                                  color: colors.onErrorContainer,
                                ),
                              ),
                              trailing:
                                  _lastError!.kind == LlmFailureKind.invalidKey
                                  ? TextButton(
                                      onPressed: () =>
                                          context.push('/settings/ai'),
                                      child: Text(
                                        l10n.bromAdvisorOpenSettingsAction,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        if (adv.isCampaign &&
                            !adv.sessionActive &&
                            adv.status == AdventureStatus.active)
                          Card(
                            color: colors.primaryContainer,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    l10n.bromIntermissionTitle(
                                      adv.sessionNumber,
                                    ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: colors.onPrimaryContainer,
                                        ),
                                  ),
                                  const SizedBox(height: 8),
                                  if (adv.rollingSummary.trim().isNotEmpty) ...[
                                    SimpleMarkdownView(
                                      data: adv.rollingSummary,
                                    ),
                                    const SizedBox(height: 10),
                                  ],
                                  Text(
                                    '${charDoc.name} · Nível ${sheet.totalLevel} · ${charDoc.xp} XP',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(
                                          color: colors.onPrimaryContainer,
                                        ),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      FilledButton.icon(
                                        onPressed: _busy
                                            ? null
                                            : () => _startNextSession(
                                                adv,
                                                charDoc,
                                                content,
                                              ),
                                        icon: const Icon(
                                          Icons.play_arrow_outlined,
                                        ),
                                        label: Text(
                                          l10n.bromStartNextSessionButton(
                                            adv.sessionNumber + 1,
                                          ),
                                        ),
                                      ),
                                      FilledButton.tonalIcon(
                                        onPressed: () => context.push(
                                          '/characters/${Uri.encodeComponent(charDoc.id)}/level-up',
                                        ),
                                        icon: const Icon(Icons.upgrade),
                                        label: Text(
                                          l10n.bromLevelUpBetweenSessions,
                                        ),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: () {
                                          final scope =
                                              adv.campaignId ?? adv.id;
                                          context.push(
                                            '/brom/memory/${Uri.encodeComponent(scope)}',
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.psychology_outlined,
                                        ),
                                        label: Text(l10n.bromOpenMemoryAction),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: () =>
                                            _exportMarkdown(adv, charDoc.name),
                                        icon: const Icon(
                                          Icons.download_outlined,
                                        ),
                                        label: Text(
                                          l10n.bromTableExportMarkdown,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        if (adv.status == AdventureStatus.completed)
                          Card(
                            color: colors.secondaryContainer,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    l10n.bromTableClosingSummaryTitle,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: colors.onSecondaryContainer,
                                        ),
                                  ),
                                  const SizedBox(height: 8),
                                  SimpleMarkdownView(data: adv.closingSummary),
                                  const SizedBox(height: 12),
                                  FilledButton.icon(
                                    onPressed: () =>
                                        _exportMarkdown(adv, charDoc.name),
                                    icon: const Icon(Icons.download_outlined),
                                    label: Text(l10n.bromTableExportMarkdown),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (pendingRoll != null &&
                      adv.status == AdventureStatus.active &&
                      (!adv.isCampaign || adv.sessionActive))
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      color: colors.tertiaryContainer,
                      child: Row(
                        children: [
                          Icon(
                            Icons.casino_outlined,
                            color: colors.onTertiaryContainer,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.bromTablePendingRollBanner(
                                pendingRoll.reason,
                              ),
                              style: TextStyle(
                                color: colors.onTertiaryContainer,
                              ),
                            ),
                          ),
                          FilledButton(
                            onPressed: _busy
                                ? null
                                : () => _openRollModal(
                                    adventure: adv,
                                    character: charDoc,
                                    content: content,
                                    pendingRoll: pendingRoll,
                                  ),
                            child: Text(l10n.bromTableRollNowButton),
                          ),
                        ],
                      ),
                    ),
                  if (adv.status == AdventureStatus.active &&
                      (!adv.isCampaign || adv.sessionActive)) ...[
                    if (suggestions.isNotEmpty)
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
                        child: Row(
                          children: [
                            for (final s in suggestions)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ActionChip(
                                  label: Text(s),
                                  onPressed: (_busy || pendingRoll != null)
                                      ? null
                                      : () => _sendPlayerMessage(
                                          adv,
                                          charDoc,
                                          content,
                                          s,
                                        ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
                        child: Row(
                          children: [
                            IconButton.outlined(
                              key: const ValueKey('x_card_button'),
                              tooltip: l10n.bromTableXCardTooltip,
                              onPressed: _busy
                                  ? null
                                  : () => _promptXCard(adv, charDoc, content),
                              icon: const Text(
                                'X',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _inputCtrl,
                                minLines: 1,
                                maxLines: 3,
                                enabled: !_busy && pendingRoll == null,
                                textInputAction: TextInputAction.send,
                                onSubmitted: (_) =>
                                    _sendPlayerMessage(adv, charDoc, content),
                                decoration: InputDecoration(
                                  hintText: l10n.bromTableInputHint,
                                  border: const OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filled(
                              onPressed: (_busy || pendingRoll != null)
                                  ? null
                                  : () => _sendPlayerMessage(
                                      adv,
                                      charDoc,
                                      content,
                                    ),
                              icon: const Icon(Icons.send),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  BuildContext ctxText(BuildContext context) => context;
}

class _EventCardTile extends StatelessWidget {
  const _EventCardTile({required this.event, this.onUndo});

  final AdventureEventCard event;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final (icon, bgColor) = switch (event.kind) {
      AdventureEventKind.roll || AdventureEventKind.npcRoll => (
        Icons.casino_outlined,
        colors.surfaceContainerHigh,
      ),
      AdventureEventKind.damage || AdventureEventKind.warning => (
        Icons.heart_broken_outlined,
        colors.errorContainer.withValues(alpha: 0.6),
      ),
      AdventureEventKind.healing || AdventureEventKind.rest => (
        Icons.favorite_outline,
        colors.secondaryContainer.withValues(alpha: 0.7),
      ),
      AdventureEventKind.xCard => (
        Icons.shield_outlined,
        colors.tertiaryContainer,
      ),
      AdventureEventKind.combat => (
        Icons.flash_on_outlined,
        colors.secondaryContainer,
      ),
      _ => (Icons.auto_awesome_outlined, colors.surfaceContainerHigh),
    };

    return Card(
      color: bgColor,
      child: ListTile(
        dense: true,
        leading: Icon(icon),
        title: Text(
          event.title,
          style: event.undone
              ? const TextStyle(decoration: TextDecoration.lineThrough)
              : null,
        ),
        subtitle: Text(
          event.undone
              ? '${event.detail} · (${l10n.bromTableUndoneTag})'
              : event.detail,
        ),
        trailing: onUndo != null
            ? TextButton(
                onPressed: onUndo,
                child: Text(l10n.bromTableUndoAction),
              )
            : null,
      ),
    );
  }
}

class _RollModalSheet extends StatefulWidget {
  const _RollModalSheet({
    required this.checkLabel,
    required this.reason,
    required this.showDc,
    required this.dc,
    required this.modifier,
    required this.advantage,
    required this.disadvantage,
  });

  final String checkLabel;
  final String reason;
  final bool showDc;
  final int dc;
  final int modifier;
  final bool advantage;
  final bool disadvantage;

  @override
  State<_RollModalSheet> createState() => _RollModalSheetState();
}

class _RollModalSheetState extends State<_RollModalSheet> {
  final _dice = DiceRoller();
  final _physicalCtrl = TextEditingController();
  bool _usePhysical = false;
  late D20RollResult _appRoll;

  @override
  void initState() {
    super.initState();
    _appRoll = _dice.rollD20(
      advantage: widget.advantage,
      disadvantage: widget.disadvantage,
    );
  }

  @override
  void dispose() {
    _physicalCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final modStr = widget.modifier >= 0
        ? '+${widget.modifier}'
        : '${widget.modifier}';
    final parsedPhysical = int.tryParse(_physicalCtrl.text.trim());
    final validPhysical =
        parsedPhysical != null && parsedPhysical >= 1 && parsedPhysical <= 20;
    final activeNatural = _usePhysical
        ? (validPhysical ? parsedPhysical : 0)
        : _appRoll.chosen;
    final totalPreview = activeNatural + widget.modifier;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.checkLabel,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.reason} · '
              '${widget.showDc ? l10n.bromTableShownDcLabel(widget.dc) : l10n.bromTableHiddenDcLabel}',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(l10n.bromTableRollAppTab),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(l10n.bromTableRollPhysicalTab),
                ),
              ],
              selected: {_usePhysical},
              onSelectionChanged: (s) => setState(() => _usePhysical = s.first),
            ),
            const SizedBox(height: 14),
            if (!_usePhysical)
              Card(
                color: _appRoll.isNatural20
                    ? colors.secondaryContainer
                    : _appRoll.isNatural1
                    ? colors.errorContainer
                    : colors.surfaceContainerHigh,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        '$totalPreview',
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'd20 (${_appRoll.rolls.join(' / ')}) $modStr',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () {
                          setState(() {
                            _appRoll = _dice.rollD20(
                              advantage: widget.advantage,
                              disadvantage: widget.disadvantage,
                            );
                          });
                        },
                        icon: const Icon(Icons.casino_outlined),
                        label: Text(l10n.bromTableRollAgainButton),
                      ),
                    ],
                  ),
                ),
              )
            else
              TextField(
                controller: _physicalCtrl,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.bromTableRollPhysicalLabel,
                  border: const OutlineInputBorder(),
                  helperText: validPhysical
                      ? 'Total: $parsedPhysical $modStr = ${parsedPhysical + widget.modifier}'
                      : null,
                ),
              ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: (!_usePhysical || validPhysical)
                  ? () {
                      final nat = _usePhysical
                          ? parsedPhysical!
                          : _appRoll.chosen;
                      final rolls = _usePhysical ? [nat] : _appRoll.rolls;
                      Navigator.of(context).pop((
                        natural: nat,
                        all: rolls,
                        isPhysical: _usePhysical,
                      ));
                    }
                  : null,
              icon: const Icon(Icons.check),
              label: Text(l10n.bromTableRollSubmitButton),
            ),
          ],
        ),
      ),
    );
  }
}

class _XCardDialog extends StatefulWidget {
  const _XCardDialog();

  @override
  State<_XCardDialog> createState() => _XCardDialogState();
}

class _XCardDialogState extends State<_XCardDialog> {
  final _topicCtrl = TextEditingController();

  @override
  void dispose() {
    _topicCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.bromTableXCardTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.bromTableXCardBody),
          const SizedBox(height: 12),
          TextField(
            controller: _topicCtrl,
            decoration: InputDecoration(
              labelText: l10n.bromTableXCardTopicLabel,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_topicCtrl.text.trim()),
          child: Text(l10n.bromTableXCardConfirm),
        ),
      ],
    );
  }
}

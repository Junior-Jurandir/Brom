import 'package:brom/app/providers.dart';
import 'package:brom/core/widgets/simple_markdown_view.dart';
import 'package:brom/data/brom/advisor_repository.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:brom_ai/brom_ai.dart';
import 'package:content_model/content_model.dart' hide Alignment;
import 'package:dnd_rules/dnd_rules.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

class AdvisorChatScreen extends ConsumerStatefulWidget {
  const AdvisorChatScreen({
    super.key,
    this.threadId,
    this.initialCharacterId,
    this.initialCampaignId,
  });

  final String? threadId;
  final String? initialCharacterId;
  final String? initialCampaignId;

  @override
  ConsumerState<AdvisorChatScreen> createState() => _AdvisorChatScreenState();
}

class _AdvisorChatScreenState extends ConsumerState<AdvisorChatScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  late String _threadId;
  String _title = '';
  String? _characterId;
  String? _campaignId;
  List<AdvisorTurnRecord> _messages = [];
  int _totalInputTokens = 0;
  int _totalOutputTokens = 0;

  bool _loaded = false;
  bool _sending = false;
  String _streamingText = '';
  String? _activeToolName;
  LlmFailure? _lastError;

  @override
  void initState() {
    super.initState();
    _threadId = widget.threadId ?? const Uuid().v4();
    _characterId = widget.initialCharacterId;
    _campaignId = widget.initialCampaignId;
    _loadThread();
  }

  Future<void> _loadThread() async {
    if (widget.threadId != null) {
      final existing = await ref
          .read(advisorRepositoryProvider)
          .getById(widget.threadId!);
      if (existing != null && mounted) {
        setState(() {
          _title = existing.title;
          _characterId = existing.characterId;
          _campaignId = existing.campaignId;
          _messages = List.of(existing.messages);
          _totalInputTokens = existing.totalInputTokens;
          _totalOutputTokens = existing.totalOutputTokens;
          _loaded = true;
        });
        return;
      }
    }
    if (mounted) setState(() => _loaded = true);
  }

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

  Future<AdvisorContextData> _buildContextData() async {
    final content =
        ref.read(activeContentIndexProvider).value ?? ContentIndex();
    final unitSystem =
        ref.read(unitSystemControllerProvider).value ?? UnitSystem.metric;
    final charRepo = ref.read(characterRepositoryProvider);
    final campRepo = ref.read(campaignRepositoryProvider);

    CharacterDocument? character;
    ComputedSheet? computedSheet;
    if (_characterId != null) {
      character = await charRepo.getById(_characterId!);
      if (character != null) {
        computedSheet = computeSheet(character, content);
      }
    }

    CampaignDocument? campaign;
    final partyCharacters = <CharacterDocument>[];
    var recentSessions = const <SessionLogDocument>[];
    var campaignNotes = const <CampaignNoteDocument>[];

    if (_campaignId != null) {
      campaign = await campRepo.getById(_campaignId!);
      if (campaign != null) {
        for (final cid in campaign.characterIds) {
          final member = await charRepo.getById(cid);
          if (member != null) partyCharacters.add(member);
        }
        recentSessions = await campRepo.getSessions(campaign.id);
        campaignNotes = await campRepo.getNotes(campaign.id);
      }
    }

    return AdvisorContextData(
      content: content,
      character: character,
      computedSheet: computedSheet,
      campaign: campaign,
      partyCharacters: partyCharacters,
      recentSessions: recentSessions.reversed.toList(),
      campaignNotes: campaignNotes,
      unitSystem: unitSystem,
    );
  }

  Future<void> _sendMessage([String? preset]) async {
    final text = (preset ?? _inputCtrl.text).trim();
    if (_sending || text.isEmpty) return;
    if (preset == null) _inputCtrl.clear();

    final cfg =
        ref.read(aiConfigControllerProvider).value ?? AiConfigState.defaults();
    final apiKey =
        await ref.read(secureKeyStoreProvider).readApiKey(cfg.activeProvider) ??
        '';
    if (apiKey.trim().isEmpty) {
      setState(() {
        _lastError = const LlmFailure(
          LlmFailureKind.invalidKey,
          'Chave de API não configurada para o provedor ativo.',
        );
      });
      return;
    }

    final historyLlm = _messages
        .map(
          (m) => LlmMessage(
            role: m.isUser ? LlmRole.user : LlmRole.assistant,
            content: m.content,
          ),
        )
        .toList();

    final userTurn = AdvisorTurnRecord(
      isUser: true,
      content: text,
      createdAt: DateTime.now(),
    );

    setState(() {
      _sending = true;
      _lastError = null;
      _streamingText = '';
      _activeToolName = null;
      _messages = [..._messages, userTurn];
      if (_title.isEmpty) {
        _title = text.length > 48 ? '${text.substring(0, 47)}…' : text;
      }
    });
    _scrollToBottom();

    try {
      final ctxData = await _buildContextData();
      final provider = ref.read(llmProviderFactoryProvider)(cfg.activeProvider);
      final orchestrator = BromAdvisorOrchestrator(provider: provider);

      AdvisorTurnDone? done;
      LlmFailure? failure;

      await for (final ev in orchestrator.ask(
        apiKey: apiKey,
        model: cfg.activeModel,
        useNativeTools: cfg.activeUseNativeTools,
        history: historyLlm,
        userMessage: text,
        contextData: ctxData,
      )) {
        if (!mounted) return;
        switch (ev) {
          case AdvisorToolActivity(:final toolName):
            setState(() => _activeToolName = toolName);
          case AdvisorTextDelta(:final delta):
            setState(() {
              _activeToolName = null;
              _streamingText += delta;
            });
            _scrollToBottom();
          case AdvisorTurnDone():
            done = ev;
          case AdvisorError(failure: final err):
            failure = err;
        }
      }

      if (!mounted) return;
      if (failure != null) {
        setState(() {
          _lastError = failure;
          _streamingText = '';
          _activeToolName = null;
        });
        return;
      }

      if (done != null) {
        final bromTurn = AdvisorTurnRecord(
          isUser: false,
          content: done.replyText,
          toolsUsed: done.toolsUsed,
          suggestions: done.suggestions,
          createdAt: DateTime.now(),
        );
        final updatedMessages = [..._messages, bromTurn];
        final nextIn = _totalInputTokens + done.inputTokens;
        final nextOut = _totalOutputTokens + done.outputTokens;
        setState(() {
          _messages = updatedMessages;
          _totalInputTokens = nextIn;
          _totalOutputTokens = nextOut;
          _streamingText = '';
          _activeToolName = null;
        });
        await _persistThread();
        _scrollToBottom();
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _persistThread() async {
    final doc = AdvisorThreadDocument(
      id: _threadId,
      title: _title.isEmpty ? 'Consulta ao Brom' : _title,
      characterId: _characterId,
      campaignId: _campaignId,
      messages: _messages,
      totalInputTokens: _totalInputTokens,
      totalOutputTokens: _totalOutputTokens,
      updatedAt: DateTime.now(),
    );
    await ref.read(advisorRepositoryProvider).save(doc);
  }

  Future<void> _pickCharacter() async {
    final l10n = AppLocalizations.of(context);
    final chars = ref.read(charactersProvider).value ?? const [];
    final picked = await showModalBottomSheet<String?>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              leading: const Icon(Icons.clear),
              title: Text(l10n.bromAdvisorNoneSelected),
              onTap: () => Navigator.of(sheetCtx).pop(''),
            ),
            for (final c in chars)
              ListTile(
                leading: CircleAvatar(child: Text('${c.totalLevel}')),
                title: Text(c.name),
                subtitle: Text(c.summary),
                selected: _characterId == c.id,
                onTap: () => Navigator.of(sheetCtx).pop(c.id),
              ),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _characterId = picked.isEmpty ? null : picked);
    if (_messages.isNotEmpty) await _persistThread();
  }

  Future<void> _pickCampaign() async {
    final l10n = AppLocalizations.of(context);
    final camps = ref.read(campaignsProvider).value ?? const [];
    final picked = await showModalBottomSheet<String?>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              leading: const Icon(Icons.clear),
              title: Text(l10n.bromAdvisorNoneSelected),
              onTap: () => Navigator.of(sheetCtx).pop(''),
            ),
            for (final camp in camps)
              ListTile(
                leading: const Icon(Icons.map_outlined),
                title: Text(camp.name),
                subtitle: Text(camp.status.ptBr),
                selected: _campaignId == camp.id,
                onTap: () => Navigator.of(sheetCtx).pop(camp.id),
              ),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _campaignId = picked.isEmpty ? null : picked);
    if (_messages.isNotEmpty) await _persistThread();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final chars = ref.watch(charactersProvider).value ?? const [];
    final camps = ref.watch(campaignsProvider).value ?? const [];
    final selectedChar = chars.where((c) => c.id == _characterId).firstOrNull;
    final selectedCamp = camps.where((c) => c.id == _campaignId).firstOrNull;

    final totalTokens = _totalInputTokens + _totalOutputTokens;
    final highTokens = totalTokens >= 25000;

    final lastSuggestions = _messages.isNotEmpty && !_messages.last.isUser
        ? _messages.last.suggestions
        : [
            if (selectedChar != null) l10n.bromAdvisorStarterTactics,
            if (selectedChar != null) l10n.bromAdvisorStarterProgression,
            if (selectedCamp != null) l10n.bromAdvisorStarterParty,
            l10n.bromAdvisorStarterSrd,
          ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _title.isEmpty ? l10n.bromAdvisorNewTitle : _title,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Chip(
              backgroundColor: highTokens ? colors.errorContainer : null,
              label: Text(
                l10n.bromAdvisorTokensLabel(totalTokens),
                style: Theme.of(context).textTheme.labelSmall,
              ),
              visualDensity: VisualDensity.compact,
            ),
          ),
          IconButton(
            tooltip: l10n.bromConfigureAiAction,
            onPressed: () => context.push('/settings/ai'),
            icon: const Icon(Icons.vpn_key_outlined),
          ),
        ],
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Material(
                  color: colors.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            ActionChip(
                              avatar: const Icon(
                                Icons.person_outline,
                                size: 16,
                              ),
                              label: Text(
                                '${l10n.bromAdvisorCharacterLabel}: '
                                '${selectedChar?.name ?? l10n.bromAdvisorNoneSelected}',
                              ),
                              onPressed: _sending ? null : _pickCharacter,
                            ),
                            ActionChip(
                              avatar: const Icon(Icons.map_outlined, size: 16),
                              label: Text(
                                '${l10n.bromAdvisorCampaignLabel}: '
                                '${selectedCamp?.name ?? l10n.bromAdvisorNoneSelected}',
                              ),
                              onPressed: _sending ? null : _pickCampaign,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          highTokens
                              ? l10n.bromAdvisorTokenLimitWarning
                              : l10n.bromAdvisorReadOnlyNotice,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: highTokens
                                    ? colors.error
                                    : colors.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.all(14),
                    children: [
                      if (_messages.isEmpty && !_sending)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Text(l10n.bromSetupHint),
                          ),
                        ),
                      for (final msg in _messages) _MessageBubble(msg: msg),
                      if (_sending)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (_activeToolName != null)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Chip(
                                      avatar: const SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ),
                                      label: Text(
                                        l10n.bromAdvisorConsultingTool(
                                          _activeToolName!,
                                        ),
                                      ),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  ),
                                if (_streamingText.isNotEmpty)
                                  SimpleMarkdownView(data: _streamingText)
                                else if (_activeToolName == null)
                                  const LinearProgressIndicator(),
                              ],
                            ),
                          ),
                        ),
                      if (_lastError != null)
                        Card(
                          color: colors.errorContainer,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _lastError!.message,
                                  style: TextStyle(
                                    color: colors.onErrorContainer,
                                  ),
                                ),
                                if (_lastError!.kind ==
                                    LlmFailureKind.invalidKey) ...[
                                  const SizedBox(height: 8),
                                  FilledButton.tonal(
                                    onPressed: () =>
                                        context.push('/settings/ai'),
                                    child: Text(
                                      l10n.bromAdvisorOpenSettingsAction,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (!_sending && lastSuggestions.isNotEmpty)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                    child: Row(
                      children: [
                        for (final suggestion in lastSuggestions) ...[
                          ActionChip(
                            label: Text(suggestion),
                            onPressed: () => _sendMessage(suggestion),
                          ),
                          const SizedBox(width: 6),
                        ],
                      ],
                    ),
                  ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _inputCtrl,
                            enabled: !_sending,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _sendMessage(),
                            decoration: InputDecoration(
                              hintText: l10n.bromAdvisorInputHint,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          onPressed: _sending ? null : _sendMessage,
                          icon: const Icon(Icons.send),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.msg});

  final AdvisorTurnRecord msg;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return Align(
      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Card(
          color: msg.isUser ? colors.primaryContainer : null,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (msg.isUser)
                  Text(
                    msg.content,
                    style: TextStyle(color: colors.onPrimaryContainer),
                  )
                else
                  SimpleMarkdownView(data: msg.content),
                if (!msg.isUser && msg.toolsUsed.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final tool in msg.toolsUsed)
                        Chip(
                          label: Text(
                            '${l10n.bromAdvisorToolsUsedPrefix}: $tool',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

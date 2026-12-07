import 'dart:convert';
import 'dart:math';

import 'package:brom_ai/src/adventure_models.dart';
import 'package:brom_ai/src/dual_protocol_parser.dart';
import 'package:brom_ai/src/llm_provider.dart';
import 'package:brom_ai/src/memory_models.dart';
import 'package:brom_ai/src/oneshot_context_builder.dart';
import 'package:brom_ai/src/oneshot_tools.dart';
import 'package:brom_ai/src/srd_monsters.dart';
import 'package:content_model/content_model.dart';
import 'package:dnd_rules/dnd_rules.dart';

/// Streaming events emitted by [BromOneShotOrchestrator].
sealed class OneShotStreamEvent {
  const OneShotStreamEvent();
}

class OneShotToolActivity extends OneShotStreamEvent {
  const OneShotToolActivity(this.toolName);
  final String toolName;
}

class OneShotTextDelta extends OneShotStreamEvent {
  const OneShotTextDelta(this.delta);
  final String delta;
}

class OneShotEventEmitted extends OneShotStreamEvent {
  const OneShotEventEmitted(this.event);
  final AdventureEventCard event;
}

class OneShotStateUpdated extends OneShotStreamEvent {
  const OneShotStateUpdated({required this.character, required this.adventure});

  final CharacterDocument character;
  final AdventureDocument adventure;
}

class OneShotRollRequested extends OneShotStreamEvent {
  const OneShotRollRequested({
    required this.request,
    required this.character,
    required this.adventure,
    required this.partialEvents,
    required this.partialNarration,
    required this.inputTokens,
    required this.outputTokens,
  });

  final PendingRollRequest request;
  final CharacterDocument character;
  final AdventureDocument adventure;
  final List<AdventureEventCard> partialEvents;
  final String partialNarration;
  final int inputTokens;
  final int outputTokens;
}

class OneShotTurnDone extends OneShotStreamEvent {
  const OneShotTurnDone({
    required this.narration,
    required this.events,
    required this.suggestions,
    required this.character,
    required this.adventure,
    required this.inputTokens,
    required this.outputTokens,
  });

  final String narration;
  final List<AdventureEventCard> events;
  final List<String> suggestions;
  final CharacterDocument character;
  final AdventureDocument adventure;
  final int inputTokens;
  final int outputTokens;
}

class OneShotError extends OneShotStreamEvent {
  const OneShotError(this.failure);
  final LlmFailure failure;
}

/// Output produced when ending a campaign session (`RF-BRM-021`, `RF-CAM-007`).
class SessionEndResult {
  const SessionEndResult({
    required this.adventure,
    required this.sessionNumber,
    required this.sessionTitle,
    required this.chronicleSummary,
    required this.extractedMemories,
    required this.inputTokens,
    required this.outputTokens,
  });

  final AdventureDocument adventure;
  final int sessionNumber;
  final String sessionTitle;
  final String chronicleSummary;
  final List<MemoryEntry> extractedMemories;
  final int inputTokens;
  final int outputTokens;
}

/// Coordinates Brom One-shot adventures (`RF-BRM-001`..`014`, `06-brom-mestre-ia.md`).
class BromOneShotOrchestrator {
  BromOneShotOrchestrator({
    required this.provider,
    DiceRoller? diceRoller,
    this.maxToolRounds = 4,
    int maxInputTokens = 7000,
  }) : diceRoller = diceRoller ?? DiceRoller(),
       contextBuilder = OneShotContextBuilder(maxInputTokens: maxInputTokens);

  final LlmProvider provider;
  final DiceRoller diceRoller;
  final int maxToolRounds;
  final OneShotContextBuilder contextBuilder;

  /// Generates the hidden [AdventureBlueprint] before Scene 1 (`RF-BRM-003`).
  Future<({AdventureBlueprint blueprint, int inputTokens, int outputTokens})>
  generateBlueprint({
    required String apiKey,
    required String model,
    required CharacterDocument character,
    required ContentIndex content,
    required SessionZeroConfig sessionZero,
  }) async {
    final sheet = computeSheet(character, content);
    final suggestedMonsters = monstersForCharacterLevel(sheet.totalLevel);
    final monsterNames = suggestedMonsters
        .map((m) => '${m.namePt} (ND ${m.crLabel}, id: ${m.id})')
        .join('; ');
    final sceneCount = sessionZero.duration.targetSceneCount;

    final systemPrompt = [
      'Você é um designer de aventuras de D&D 5e SRD 5.1 em português do Brasil.',
      'Gere APENAS um objeto JSON válido para o roteiro oculto de uma one-shot.',
      'Regras:',
      '- ExactAMENTE $sceneCount cenas encadeadas (social, exploration, combat, climax).',
      '- Use exclusivamente monstros do SRD 5.1 sugeridos: $monsterNames.',
      '- Respeite o tom "${sessionZero.tone.ptBr}"${sessionZero.customTheme.trim().isNotEmpty ? ' e o tema "${sessionZero.customTheme.trim()}"' : ''}.',
      if (sessionZero.lines.isNotEmpty)
        '- PROIBIDO incluir (Linhas): ${sessionZero.lines.join(', ')}.',
      if (sessionZero.veils.isNotEmpty)
        '- Evite detalhes explícitos sobre (Véus): ${sessionZero.veils.join(', ')}.',
      '- Estrutura JSON: {"title":"...","premise":"...","openingHook":"...","scenes":[{"id":"scene_1","title":"...","kind":"social|exploration|combat|climax","summary":"...","clues":["..."],"encounterMonsters":["..."],"rewards":["..."]}],"npcs":[{"name":"...","role":"...","motivation":"...","secret":"..."}],"finalRewardSummary":"..."}.',
    ].join('\n');

    final userPrompt =
        'Personagem: ${character.name}, Nível ${sheet.totalLevel}, PV ${sheet.hpMax.total}, CA ${sheet.armorClass.total}. Gere o roteiro JSON agora.';

    var totalIn = 0;
    var totalOut = 0;
    try {
      final resp = await provider.generateJson(
        LlmRequest(
          apiKey: apiKey,
          model: model,
          messages: [
            LlmMessage(role: LlmRole.system, content: systemPrompt),
            LlmMessage(role: LlmRole.user, content: userPrompt),
          ],
          temperature: 0.7,
          maxOutputTokens: 1600,
        ),
      );
      totalIn += resp.estimatedInputTokens;
      totalOut += resp.estimatedOutputTokens;

      var parsed = _tryParseBlueprintJson(resp.text);
      if (parsed == null) {
        final repair = await provider.generateJson(
          LlmRequest(
            apiKey: apiKey,
            model: model,
            messages: [
              const LlmMessage(
                role: LlmRole.system,
                content:
                    'Corrija e retorne APENAS um JSON válido com title, premise, openingHook, scenes, npcs, finalRewardSummary.',
              ),
              LlmMessage(role: LlmRole.user, content: resp.text),
            ],
            temperature: 0.2,
            maxOutputTokens: 1400,
          ),
        );
        totalIn += repair.estimatedInputTokens;
        totalOut += repair.estimatedOutputTokens;
        parsed = _tryParseBlueprintJson(repair.text);
      }

      if (parsed != null && parsed.scenes.isNotEmpty) {
        return (
          blueprint: parsed,
          inputTokens: totalIn,
          outputTokens: totalOut,
        );
      }
    } on LlmFailure {
      rethrow;
    }

    return (
      blueprint: _fallbackBlueprint(character, sheet, sessionZero),
      inputTokens: totalIn,
      outputTokens: totalOut,
    );
  }

  /// Streams Brom's opening narration for Scene 1 (`RF-BRM-004`).
  Stream<OneShotStreamEvent> startAdventure({
    required String apiKey,
    required String model,
    required bool useNativeTools,
    required AdventureDocument adventure,
    required CharacterDocument character,
    required ContentIndex content,
    List<MemoryEntry> longTermMemories = const [],
    UnitSystem unitSystem = UnitSystem.metric,
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    return _runLoop(
      apiKey: apiKey,
      model: model,
      useNativeTools: useNativeTools,
      adventure: adventure,
      character: character,
      content: content,
      longTermMemories: longTermMemories,
      unitSystem: unitSystem,
      now: timestamp,
      extraDirective:
          'Apresente a abertura da aventura em 2 a 4 parágrafos curtos a partir do gancho inicial "${adventure.blueprint.openingHook}", apresentando o cenário, o conflito imediato e devolvendo o controle ao jogador ("O que você faz?"). Sugira de 2 a 3 ações iniciais.',
    );
  }

  /// Processes a player's chat message and drives deterministic tools + narration.
  Stream<OneShotStreamEvent> runPlayerTurn({
    required String apiKey,
    required String model,
    required bool useNativeTools,
    required AdventureDocument adventure,
    required CharacterDocument character,
    required ContentIndex content,
    required String playerMessage,
    List<MemoryEntry> longTermMemories = const [],
    UnitSystem unitSystem = UnitSystem.metric,
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    final trimmed = playerMessage.trim();
    final updatedTurns = [
      ...adventure.turns,
      AdventureTurn(
        id: 'turn_${adventure.turns.length}_${timestamp.microsecondsSinceEpoch}',
        index: adventure.turns.length,
        role: 'player',
        content: trimmed,
        createdAt: timestamp,
      ),
    ];
    final withPlayerTurn = _refreshRollingSummary(
      adventure.copyWith(turns: updatedTurns, updatedAt: timestamp),
    );
    return _runLoop(
      apiKey: apiKey,
      model: model,
      useNativeTools: useNativeTools,
      adventure: withPlayerTurn,
      character: character,
      content: content,
      longTermMemories: longTermMemories,
      latestQueryText: trimmed,
      unitSystem: unitSystem,
      now: timestamp,
    );
  }

  /// Evaluates a player's roll (app or physical die), records the verified card,
  /// and resumes Brom's turn so the model narrates the result (`RF-BRM-005`).
  Stream<OneShotStreamEvent> submitRollOutcome({
    required String apiKey,
    required String model,
    required bool useNativeTools,
    required AdventureDocument adventure,
    required CharacterDocument character,
    required ContentIndex content,
    required PendingRollRequest pendingRoll,
    required int naturalRoll,
    List<int>? allRolls,
    required int modifier,
    required bool isPhysicalDie,
    List<MemoryEntry> longTermMemories = const [],
    UnitSystem unitSystem = UnitSystem.metric,
    DateTime? now,
  }) async* {
    final timestamp = now ?? DateTime.now();
    final clampedNat = naturalRoll.clamp(1, 20);
    final total = clampedNat + modifier;
    final succeeded = total >= pendingRoll.dc;
    final outcome = PlayerRollOutcome(
      requestId: pendingRoll.id,
      naturalRoll: clampedNat,
      allRolls: allRolls ?? [clampedNat],
      modifier: modifier,
      total: total,
      isPhysicalDie: isPhysicalDie,
      succeeded: succeeded,
      isNatural20: clampedNat == 20,
      isNatural1: clampedNat == 1,
    );

    final checkLabel = pendingRoll.isSavingThrow
        ? 'Salvaguarda de ${pendingRoll.ability.ptBr}'
        : (pendingRoll.skill != null
              ? 'Teste de ${pendingRoll.skill!.ptBr}'
              : 'Teste de ${pendingRoll.ability.ptBr}');
    final modStr = modifier >= 0 ? '+$modifier' : '$modifier';
    final dieTag = outcome.isPhysicalDie ? 'Dado físico' : 'App';
    final dcPart = adventure.sessionZero.showDc
        ? ' vs CD ${pendingRoll.dc}'
        : '';
    final resultText = outcome.succeeded ? 'Sucesso' : 'Falha';
    final natTag = outcome.isNatural20
        ? ' (20 natural!)'
        : (outcome.isNatural1 ? ' (1 natural!)' : '');

    final rollCard = AdventureEventCard(
      id: 'ev_${timestamp.microsecondsSinceEpoch}_roll',
      kind: AdventureEventKind.roll,
      title: '$checkLabel · ${pendingRoll.reason}',
      detail:
          '$dieTag: d20 (${outcome.allRolls.join('/')}) $modStr = ${outcome.total}$dcPart · $resultText$natTag',
    );
    yield OneShotEventEmitted(rollCard);

    final clearedAdv = adventure.copyWith(
      worldState: adventure.worldState.copyWith(clearPendingRoll: true),
      turns: [
        ...adventure.turns,
        AdventureTurn(
          id: 'turn_${adventure.turns.length}_${timestamp.microsecondsSinceEpoch}',
          index: adventure.turns.length,
          role: 'system',
          content: '',
          events: [rollCard],
          createdAt: timestamp,
        ),
      ],
      updatedAt: timestamp,
    );
    yield OneShotStateUpdated(character: character, adventure: clearedAdv);

    final directive =
        'Resultado validado do jogador para "$checkLabel (${pendingRoll.reason})": dado $clampedNat $modStr = $total vs CD ${pendingRoll.dc} -> ${succeeded ? "SUCESSO" : "FALHA"}$natTag. Narre a consequência imediata em 2-4 parágrafos e aplique ferramentas se necessário.';

    yield* _runLoop(
      apiKey: apiKey,
      model: model,
      useNativeTools: useNativeTools,
      adventure: clearedAdv,
      character: character,
      content: content,
      longTermMemories: longTermMemories,
      latestQueryText: pendingRoll.reason,
      unitSystem: unitSystem,
      now: timestamp,
      extraDirective: directive,
    );
  }

  /// Triggers the **X-Card** (`RF-BRM-009`), halting the current narrative
  /// direction without questioning and redirecting to a safe branch.
  Stream<OneShotStreamEvent> triggerXCard({
    required String apiKey,
    required String model,
    required bool useNativeTools,
    required AdventureDocument adventure,
    required CharacterDocument character,
    required ContentIndex content,
    List<MemoryEntry> longTermMemories = const [],
    String topic = '',
    UnitSystem unitSystem = UnitSystem.metric,
    DateTime? now,
  }) async* {
    final timestamp = now ?? DateTime.now();
    final cleanTopic = topic.trim();
    final nextTopics = <String>{
      ...adventure.worldState.xCardTopics,
      if (cleanTopic.isNotEmpty) cleanTopic,
    }.toList();

    final card = AdventureEventCard(
      id: 'ev_${timestamp.microsecondsSinceEpoch}_xcard',
      kind: AdventureEventKind.xCard,
      title: 'Carta X acionada',
      detail: cleanTopic.isEmpty
          ? 'Cena interrompida e redirecionada com segurança.'
          : 'Tema evitado: "$cleanTopic". Cena redirecionada.',
    );
    yield OneShotEventEmitted(card);

    final updatedAdv = adventure.copyWith(
      worldState: adventure.worldState.copyWith(
        clearPendingRoll: true,
        xCardTopics: nextTopics,
      ),
      turns: [
        ...adventure.turns,
        AdventureTurn(
          id: 'turn_${adventure.turns.length}_${timestamp.microsecondsSinceEpoch}',
          index: adventure.turns.length,
          role: 'system',
          content: '',
          events: [card],
          createdAt: timestamp,
        ),
      ],
      updatedAt: timestamp,
    );
    yield OneShotStateUpdated(character: character, adventure: updatedAdv);

    final topicClause = cleanTopic.isEmpty
        ? ''
        : ' Evite completamente qualquer menção a "$cleanTopic".';
    final directive =
        'SEGURANÇA DE MESA: O jogador acionou a CARTA X. Interrompa imediatamente a linha narrativa anterior sem questionar, pedir desculpas longas ou exigir explicação.$topicClause Transite suavemente para uma situação segura e estimulante, e devolva a ação ao jogador.';

    yield* _runLoop(
      apiKey: apiKey,
      model: model,
      useNativeTools: useNativeTools,
      adventure: updatedAdv,
      character: character,
      content: content,
      longTermMemories: longTermMemories,
      unitSystem: unitSystem,
      now: timestamp,
      extraDirective: directive,
    );
  }

  /// Summarizes the current campaign session into a diary chronicle and structured
  /// [MemoryEntry] records (`RF-BRM-021`, `RF-CAM-007`), pausing the campaign between sessions.
  Future<SessionEndResult> endCampaignSession({
    required String apiKey,
    required String model,
    required AdventureDocument adventure,
    required CharacterDocument character,
    required ContentIndex content,
    List<MemoryEntry> longTermMemories = const [],
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();
    final scopeId = adventure.campaignId ?? adventure.id;
    final sessionNum = adventure.sessionNumber;
    final sheet = computeSheet(character, content);
    var inTok = 0;
    var outTok = 0;

    Map<String, Object?>? parsedMap;
    try {
      final msgs = contextBuilder.buildMessages(
        adventure: adventure,
        character: character,
        sheet: sheet,
        content: content,
        useNativeTools: false,
        longTermMemories: longTermMemories,
        extraDirective:
            'A Sessão $sessionNum da campanha chegou ao fim. Retorne APENAS um único objeto JSON válido com: '
            '{"sessionTitle":"título curto da sessão","chronicle":"resumo em 2 parágrafos Markdown em pt-BR","memories":[{"kind":"npc|location|faction|quest|fact","title":"nome","body":"fato consolidado","keywords":["palavra1","palavra2"]}]}.',
      );
      final resp = await provider.generateJson(
        LlmRequest(
          apiKey: apiKey,
          model: model,
          messages: msgs,
          temperature: 0.4,
          maxOutputTokens: 1000,
        ),
      );
      inTok += resp.estimatedInputTokens;
      outTok += resp.estimatedOutputTokens;
      parsedMap = _tryParseJsonMap(resp.text);
      if (parsedMap == null) {
        final repair = await provider.generateJson(
          LlmRequest(
            apiKey: apiKey,
            model: model,
            messages: [
              const LlmMessage(
                role: LlmRole.system,
                content:
                    'Corrija e retorne APENAS JSON válido com sessionTitle, chronicle e memories.',
              ),
              LlmMessage(role: LlmRole.user, content: resp.text),
            ],
            temperature: 0.1,
            maxOutputTokens: 800,
          ),
        );
        inTok += repair.estimatedInputTokens;
        outTok += repair.estimatedOutputTokens;
        parsedMap = _tryParseJsonMap(repair.text);
      }
    } on LlmFailure {
      parsedMap = null;
    }

    final defaultTitle = 'Sessão $sessionNum · ${adventure.title}';
    final sessionTitle =
        (parsedMap?['sessionTitle'] as String?)?.trim().isNotEmpty == true
        ? (parsedMap!['sessionTitle']! as String).trim()
        : defaultTitle;
    final rawChronicle =
        (parsedMap?['chronicle'] as String?)?.trim().isNotEmpty == true
        ? (parsedMap!['chronicle']! as String).trim()
        : _buildDeterministicChronicle(adventure, character.name);

    final extracted = <MemoryEntry>[
      MemoryEntry(
        id: 'mem_${scopeId}_chronicle_$sessionNum',
        scopeId: scopeId,
        kind: MemoryEntryKind.chronicle,
        title: sessionTitle,
        body: rawChronicle,
        keywords: ['sessao $sessionNum', character.name],
        sessionIndex: sessionNum,
        updatedAt: timestamp,
      ),
    ];

    final rawMemories = parsedMap?['memories'];
    var memSeq = 0;
    if (rawMemories is List<Object?>) {
      for (final item in rawMemories) {
        if (item is! Map<String, Object?>) continue;
        final title = (item['title'] as String?)?.trim() ?? '';
        final body = (item['body'] as String?)?.trim() ?? '';
        if (title.isEmpty || body.isEmpty) continue;
        memSeq++;
        final kws = [
          if (item['keywords'] is List<Object?>)
            for (final k in item['keywords']! as List<Object?>)
              if (k is String && k.trim().isNotEmpty) k.trim(),
        ];
        extracted.add(
          MemoryEntry(
            id: 'mem_${scopeId}_s${sessionNum}_${memSeq}_${timestamp.microsecondsSinceEpoch}',
            scopeId: scopeId,
            kind: MemoryEntryKind.parse(item['kind'] as String?),
            title: title,
            body: body,
            keywords: kws.isEmpty ? [title] : kws,
            sessionIndex: sessionNum,
            updatedAt: timestamp,
          ),
        );
      }
    } else {
      for (final m in adventure.worldState.memories) {
        final title = (m['title'] as String?)?.trim() ?? '';
        final body = (m['body'] as String?)?.trim() ?? '';
        if (title.isEmpty) continue;
        memSeq++;
        final kws = (m['keywords'] as List<Object?>? ?? const [])
            .whereType<String>()
            .toList();
        extracted.add(
          MemoryEntry(
            id: 'mem_${scopeId}_s${sessionNum}_w$memSeq',
            scopeId: scopeId,
            kind: MemoryEntryKind.parse(m['kind'] as String?),
            title: title,
            body: body,
            keywords: kws.isEmpty ? [title] : kws,
            sessionIndex: sessionNum,
            updatedAt: timestamp,
          ),
        );
      }
    }

    final updatedAdv = adventure.copyWith(
      sessionActive: false,
      rollingSummary: rawChronicle,
      worldState: adventure.worldState.copyWith(
        clearPendingRoll: true,
        clearCombat: true,
        memories: const [],
      ),
      totalInputTokens: adventure.totalInputTokens + inTok,
      totalOutputTokens: adventure.totalOutputTokens + outTok,
      updatedAt: timestamp,
    );

    return SessionEndResult(
      adventure: updatedAdv,
      sessionNumber: sessionNum,
      sessionTitle: sessionTitle,
      chronicleSummary: rawChronicle,
      extractedMemories: extracted,
      inputTokens: inTok,
      outputTokens: outTok,
    );
  }

  /// Starts the next campaign session (`sessionNumber + 1`) with long-term memory recap (`RF-BRM-020`, `RF-BRM-021`).
  Stream<OneShotStreamEvent> startNextCampaignSession({
    required String apiKey,
    required String model,
    required bool useNativeTools,
    required AdventureDocument adventure,
    required CharacterDocument character,
    required ContentIndex content,
    required List<MemoryEntry> longTermMemories,
    UnitSystem unitSystem = UnitSystem.metric,
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    final nextSession = adventure.sessionNumber + 1;
    final prepared = adventure.copyWith(
      sessionNumber: nextSession,
      sessionActive: true,
      turns: const [],
      worldState: adventure.worldState.copyWith(
        clearPendingRoll: true,
        clearCombat: true,
      ),
      updatedAt: timestamp,
    );
    return _runLoop(
      apiKey: apiKey,
      model: model,
      useNativeTools: useNativeTools,
      adventure: prepared,
      character: character,
      content: content,
      longTermMemories: longTermMemories,
      latestQueryText: prepared.rollingSummary,
      unitSystem: unitSystem,
      now: timestamp,
      extraDirective:
          'Inicie a Sessão $nextSession da campanha com um breve "Anteriormente..." baseado na memória e no resumo acumulado, apresente a nova cena inicial em 2 a 4 parágrafos curtos e devolva o controle ao jogador ("O que você faz?").',
    );
  }

  /// Generates a closing summary and marks the adventure completed (`RF-BRM-011`).
  Future<({AdventureDocument adventure, int inputTokens, int outputTokens})>
  finishAdventure({
    required String apiKey,
    required String model,
    required AdventureDocument adventure,
    required CharacterDocument character,
    required ContentIndex content,
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();
    final sheet = computeSheet(character, content);
    var inTok = 0;
    var outTok = 0;
    var summaryText = '';

    try {
      final msgs = contextBuilder.buildMessages(
        adventure: adventure,
        character: character,
        sheet: sheet,
        content: content,
        useNativeTools: false,
        extraDirective:
            'A one-shot chegou ao fim. Escreva uma crônica concisa (2 parágrafos em pt-BR, texto puro em Markdown) resumindo os feitos de ${character.name} e o desfecho.',
      );
      final resp = await provider.generateJson(
        LlmRequest(
          apiKey: apiKey,
          model: model,
          messages: msgs,
          temperature: 0.5,
          maxOutputTokens: 500,
        ),
      );
      inTok += resp.estimatedInputTokens;
      outTok += resp.estimatedOutputTokens;
      final parsed = DualProtocolParser.parse(resp.text);
      summaryText = parsed.replyText.trim().isNotEmpty
          ? parsed.replyText.trim()
          : resp.text.trim();
    } on LlmFailure {
      summaryText = '';
    }

    if (summaryText.isEmpty) {
      summaryText =
          'Aventura "${adventure.title}" concluída por ${character.name} (Nível ${sheet.totalLevel}) após ${adventure.turns.length} turnos.';
    }

    final completed = adventure.copyWith(
      status: AdventureStatus.completed,
      closingSummary: summaryText,
      worldState: adventure.worldState.copyWith(clearPendingRoll: true),
      totalInputTokens: adventure.totalInputTokens + inTok,
      totalOutputTokens: adventure.totalOutputTokens + outTok,
      updatedAt: timestamp,
    );
    return (adventure: completed, inputTokens: inTok, outputTokens: outTok);
  }

  Stream<OneShotStreamEvent> _runLoop({
    required String apiKey,
    required String model,
    required bool useNativeTools,
    required AdventureDocument adventure,
    required CharacterDocument character,
    required ContentIndex content,
    List<MemoryEntry> longTermMemories = const [],
    String latestQueryText = '',
    required UnitSystem unitSystem,
    required DateTime now,
    String? extraDirective,
  }) async* {
    var currentChar = character;
    var currentAdv = adventure;
    var sheet = computeSheet(currentChar, content);

    final workingMessages = contextBuilder.buildMessages(
      adventure: currentAdv,
      character: currentChar,
      sheet: sheet,
      content: content,
      useNativeTools: useNativeTools,
      longTermMemories: longTermMemories,
      latestQueryText: latestQueryText,
      extraDirective: extraDirective,
    );

    final collectedEvents = <AdventureEventCard>[];
    var collectedSuggestions = <String>[];
    var totalIn = 0;
    var totalOut = 0;
    var repairedMalformedOnce = false;

    for (var round = 0; round <= maxToolRounds; round++) {
      final request = LlmRequest(
        apiKey: apiKey,
        model: model,
        messages: workingMessages,
        temperature: 0.7,
        maxOutputTokens: 1200,
        tools: useNativeTools ? oneshotToolDefinitions : const [],
        useNativeTools: useNativeTools,
      );

      final streamBuffer = StringBuffer();
      LlmTurnCompleted? completed;
      LlmFailure? streamFailure;

      await for (final ev in provider.streamTurn(request)) {
        switch (ev) {
          case LlmTextDelta(:final delta):
            streamBuffer.write(delta);
            if (useNativeTools) {
              yield OneShotTextDelta(delta);
            }
          case LlmTurnCompleted():
            completed = ev;
          case LlmStreamError(:final failure):
            streamFailure = failure;
        }
      }

      if (streamFailure != null) {
        yield OneShotError(streamFailure);
        return;
      }
      if (completed == null) {
        yield const OneShotError(
          LlmFailure(
            LlmFailureKind.malformedResponse,
            'Resposta incompleta do provedor de IA.',
          ),
        );
        return;
      }

      totalIn += completed.estimatedInputTokens;
      totalOut += completed.estimatedOutputTokens;

      final String turnText;
      final List<LlmToolCall> callsToRun;
      var parsedFromFallback = false;

      if (useNativeTools) {
        turnText = completed.fullText.trim().isNotEmpty
            ? completed.fullText.trim()
            : streamBuffer.toString().trim();
        callsToRun = completed.toolCalls;
      } else {
        parsedFromFallback = true;
        var raw = completed.fullText.trim().isNotEmpty
            ? completed.fullText.trim()
            : streamBuffer.toString().trim();
        var parsed = DualProtocolParser.parse(raw);

        if (parsed.isMalformedJson && !repairedMalformedOnce) {
          repairedMalformedOnce = true;
          try {
            final repairResp = await provider.generateJson(
              LlmRequest(
                apiKey: apiKey,
                model: model,
                messages: [
                  const LlmMessage(
                    role: LlmRole.system,
                    content:
                        'Converta o texto abaixo para UM único objeto JSON válido com "narration", "actions" (array) e "suggestions" (array). Não inclua texto fora do JSON.',
                  ),
                  LlmMessage(role: LlmRole.user, content: raw),
                ],
                temperature: 0.1,
                maxOutputTokens: 900,
              ),
            );
            totalIn += repairResp.estimatedInputTokens;
            totalOut += repairResp.estimatedOutputTokens;
            final repaired = DualProtocolParser.parse(repairResp.text);
            if (!repaired.isMalformedJson) {
              parsed = repaired;
            } else {
              parsed = DualProtocolTurn(replyText: _stripJsonNoise(raw));
            }
          } on LlmFailure {
            parsed = DualProtocolTurn(replyText: _stripJsonNoise(raw));
          }
        } else if (parsed.isMalformedJson) {
          parsed = DualProtocolTurn(replyText: _stripJsonNoise(raw));
        }

        turnText = parsed.replyText;
        if (parsed.suggestions.isNotEmpty) {
          collectedSuggestions = parsed.suggestions.take(4).toList();
        }
        if (turnText.isNotEmpty) {
          yield OneShotTextDelta(turnText);
        }
        callsToRun = parsed.toolCalls;
      }

      if (callsToRun.isEmpty || round == maxToolRounds) {
        final finalAdv = _appendBromTurn(
          currentAdv,
          narration: turnText,
          events: collectedEvents,
          suggestions: collectedSuggestions,
          inputTokens: totalIn,
          outputTokens: totalOut,
          now: now,
        );
        yield OneShotTurnDone(
          narration: turnText,
          events: collectedEvents,
          suggestions: collectedSuggestions,
          character: currentChar,
          adventure: finalAdv,
          inputTokens: totalIn,
          outputTokens: totalOut,
        );
        return;
      }

      // Execute non-pausing tools first so damage/XP/combat setup land even if a roll is requested.
      final nonPausing = callsToRun
          .where(
            (c) =>
                c.name != 'request_player_check' &&
                c.name != 'request_saving_throw',
          )
          .toList();
      final pausing = callsToRun
          .where(
            (c) =>
                c.name == 'request_player_check' ||
                c.name == 'request_saving_throw',
          )
          .toList();

      if (useNativeTools) {
        workingMessages.add(
          LlmMessage(
            role: LlmRole.assistant,
            content: turnText,
            toolCalls: callsToRun,
          ),
        );
      } else {
        workingMessages.add(
          LlmMessage(
            role: LlmRole.assistant,
            content: turnText.isNotEmpty ? turnText : completed.fullText,
          ),
        );
      }

      final toolSummaries = <String>[];
      var requiresFollowupNarration = false;

      for (final call in nonPausing) {
        yield OneShotToolActivity(call.name);
        final res = executeOneShotTool(
          call,
          character: currentChar,
          content: content,
          adventure: currentAdv,
          roller: diceRoller,
          now: now,
          unitSystem: unitSystem,
        );
        currentChar = res.character;
        currentAdv = res.adventure;
        if (res.eventCard != null) {
          collectedEvents.add(res.eventCard!);
          yield OneShotEventEmitted(res.eventCard!);
        }
        if (res.suggestions != null && res.suggestions!.isNotEmpty) {
          collectedSuggestions = res.suggestions!;
        }
        yield OneShotStateUpdated(
          character: currentChar,
          adventure: currentAdv,
        );

        if (_needsFollowupNarration(call.name)) {
          requiresFollowupNarration = true;
        }

        if (useNativeTools) {
          workingMessages.add(
            LlmMessage(
              role: LlmRole.tool,
              toolCallId: call.id,
              toolName: call.name,
              content: res.toolResponseJson,
            ),
          );
        } else {
          toolSummaries.add('[${call.name}] -> ${res.toolResponseJson}');
        }
      }

      if (pausing.isNotEmpty) {
        final pauseCall = pausing.first;
        yield OneShotToolActivity(pauseCall.name);
        final pauseRes = executeOneShotTool(
          pauseCall,
          character: currentChar,
          content: content,
          adventure: currentAdv,
          roller: diceRoller,
          now: now,
          unitSystem: unitSystem,
        );
        currentChar = pauseRes.character;
        currentAdv = pauseRes.adventure;
        final pending = pauseRes.pendingRoll;
        if (pending != null) {
          final savedAdv = _appendBromTurn(
            currentAdv,
            narration: turnText,
            events: collectedEvents,
            suggestions: collectedSuggestions,
            inputTokens: totalIn,
            outputTokens: totalOut,
            now: now,
          );
          yield OneShotRollRequested(
            request: pending,
            character: currentChar,
            adventure: savedAdv,
            partialEvents: collectedEvents,
            partialNarration: turnText,
            inputTokens: totalIn,
            outputTokens: totalOut,
          );
          return;
        }
      }

      // In fallback mode, if the model already narrated and only fired side-effect
      // tools (apply_damage, suggest_actions, etc.), end the turn without another round.
      if (parsedFromFallback &&
          turnText.isNotEmpty &&
          !requiresFollowupNarration) {
        final finalAdv = _appendBromTurn(
          currentAdv,
          narration: turnText,
          events: collectedEvents,
          suggestions: collectedSuggestions,
          inputTokens: totalIn,
          outputTokens: totalOut,
          now: now,
        );
        yield OneShotTurnDone(
          narration: turnText,
          events: collectedEvents,
          suggestions: collectedSuggestions,
          character: currentChar,
          adventure: finalAdv,
          inputTokens: totalIn,
          outputTokens: totalOut,
        );
        return;
      }

      if (!useNativeTools && toolSummaries.isNotEmpty) {
        workingMessages.add(
          LlmMessage(
            role: LlmRole.user,
            content:
                'Resultados das ferramentas executadas:\n${toolSummaries.join('\n')}\nContinue a narração para o jogador.',
          ),
        );
      }
    }
  }

  bool _needsFollowupNarration(String toolName) => const {
    'lookup_srd',
    'inspect_character',
    'roll_npc',
    'combat_start',
    'combat_next_turn',
    'combat_damage_enemy',
  }.contains(toolName);

  AdventureDocument _appendBromTurn(
    AdventureDocument adv, {
    required String narration,
    required List<AdventureEventCard> events,
    required List<String> suggestions,
    required int inputTokens,
    required int outputTokens,
    required DateTime now,
  }) {
    if (narration.trim().isEmpty && events.isEmpty) {
      return adv.copyWith(
        totalInputTokens: adv.totalInputTokens + inputTokens,
        totalOutputTokens: adv.totalOutputTokens + outputTokens,
        updatedAt: now,
      );
    }
    final nextTurns = [
      ...adv.turns,
      AdventureTurn(
        id: 'turn_${adv.turns.length}_${now.microsecondsSinceEpoch}',
        index: adv.turns.length,
        role: 'brom',
        content: narration,
        events: events,
        suggestions: suggestions,
        createdAt: now,
      ),
    ];
    return _refreshRollingSummary(
      adv.copyWith(
        turns: nextTurns,
        totalInputTokens: adv.totalInputTokens + inputTokens,
        totalOutputTokens: adv.totalOutputTokens + outputTokens,
        updatedAt: now,
      ),
    );
  }

  AdventureDocument _refreshRollingSummary(AdventureDocument adv) {
    if (adv.turns.length <= contextBuilder.maxRecentTurns) {
      return adv;
    }
    final archivedCount = adv.turns.length - contextBuilder.maxRecentTurns;
    final archived = adv.turns.take(archivedCount);
    final highlights = <String>[];
    for (final t in archived) {
      final firstLine = t.content.split('\n').first.trim();
      if (firstLine.isNotEmpty) {
        highlights.add(
          '${t.role == 'player' ? 'Jogador' : 'Brom'}: ${firstLine.length > 90 ? '${firstLine.substring(0, 87)}...' : firstLine}',
        );
      }
      for (final ev in t.events) {
        highlights.add('[${ev.title}]');
      }
    }
    final compact = highlights.reversed.take(10).toList().reversed.join(' · ');
    return adv.copyWith(rollingSummary: compact);
  }

  Map<String, Object?>? _tryParseJsonMap(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final fenced = RegExp(
      r'```(?:json)?\s*([\s\S]*?)\s*```',
      caseSensitive: false,
    ).firstMatch(trimmed);
    var candidate = fenced?.group(1)?.trim() ?? trimmed;
    final first = candidate.indexOf('{');
    final last = candidate.lastIndexOf('}');
    if (first >= 0 && last > first) {
      candidate = candidate.substring(first, last + 1);
    }
    try {
      final decoded = jsonDecode(candidate);
      if (decoded is Map<String, Object?>) {
        return decoded;
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  AdventureBlueprint? _tryParseBlueprintJson(String raw) {
    final map = _tryParseJsonMap(raw);
    if (map == null) return null;
    return AdventureBlueprint.fromJson(Map<String, dynamic>.from(map));
  }

  String _buildDeterministicChronicle(
    AdventureDocument adv,
    String characterName,
  ) {
    final highlights = <String>[
      for (final t in adv.turns)
        if (t.content.trim().isNotEmpty)
          '- **${t.role == 'player' ? characterName : 'Brom'}:** '
              '${t.content.trim().split('\n').first.trim()}',
    ];
    if (highlights.isEmpty) {
      return 'Sessão ${adv.sessionNumber} da campanha "${adv.title}" concluída por $characterName.';
    }
    return highlights.take(6).join('\n');
  }

  AdventureBlueprint _fallbackBlueprint(
    CharacterDocument character,
    ComputedSheet sheet,
    SessionZeroConfig sessionZero,
  ) {
    final monsters = monstersForCharacterLevel(sheet.totalLevel);
    final leadMonster = monsters.first;
    final bossMonster = monsters[min(monsters.length - 1, 2)];
    final count = sessionZero.duration.targetSceneCount;
    final scenes = <BlueprintScene>[
      const BlueprintScene(
        id: 'scene_1',
        title: 'O Chamado na Encruzilhada',
        kind: 'social',
        summary:
            'Um mensageiro ferido pede ajuda antes que a neblina feche a velha torre.',
        clues: ['Pegadas recentes levam à cripta norte'],
      ),
      BlueprintScene(
        id: 'scene_2',
        title: 'A Trilha Vigiada',
        kind: 'exploration',
        summary:
            'Obstáculos antigos e sentinelas guardam a entrada oculta das ruínas.',
        encounterMonsters: ['${leadMonster.namePt} (${leadMonster.id})'],
        clues: ['Um brasão partido indica quem abriu o selo'],
      ),
      if (count >= 4)
        const BlueprintScene(
          id: 'scene_3',
          title: 'O Salão dos Ecos',
          kind: 'exploration',
          summary:
              'Inscrições antigas revelam um enigma e a chance de recuperar forças.',
          clues: ['A chave rúnica enfraquece a barreira final'],
          rewards: ['Poção de Cura'],
        ),
      if (count >= 5)
        BlueprintScene(
          id: 'scene_4',
          title: 'Emboscada na Antecâmara',
          kind: 'combat',
          summary: 'Os guardiões internos tentam impedir a passagem.',
          encounterMonsters: ['${leadMonster.namePt} (${leadMonster.id})'],
        ),
      BlueprintScene(
        id: 'scene_$count',
        title: 'O Coração da Ruína',
        kind: 'climax',
        summary:
            'O confronto decisivo para selar a ameaça e resgatar a relíquia.',
        encounterMonsters: ['${bossMonster.namePt} (${bossMonster.id})'],
        rewards: ['150 XP', '25 po', 'Medalhão da Vigília'],
      ),
    ];

    return AdventureBlueprint(
      title: sessionZero.customTheme.trim().isNotEmpty
          ? sessionZero.customTheme.trim()
          : 'A Vigília da Torre Cinzenta',
      premise:
          '${character.name} investiga sinais estranhos vindos de uma antiga torre de vigia nos arredores.',
      openingHook:
          'A chuva tamborila no telhado da estalagem quando a porta se abre de golpe e um mensageiro desaba com um mapa ensanguentado.',
      scenes: scenes,
      npcs: const [
        BlueprintNpc(
          name: 'Mestre Corvin',
          role: 'Estalajadeiro e informante',
          motivation: 'Proteger o vilarejo dos ataques noturnos',
        ),
      ],
      finalRewardSummary: 'Reconhecimento local, ouro e tesouro antigo.',
    );
  }

  String _stripJsonNoise(String text) {
    return text
        .replaceAll(RegExp(r'```(?:json)?', caseSensitive: false), '')
        .replaceAll('```', '')
        .trim();
  }
}

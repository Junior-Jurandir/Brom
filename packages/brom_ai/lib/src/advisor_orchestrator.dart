import 'dart:math';

import 'package:brom_ai/src/advisor_tools.dart';
import 'package:brom_ai/src/dual_protocol_parser.dart';
import 'package:brom_ai/src/llm_provider.dart';

/// Incremental events emitted by [BromAdvisorOrchestrator].
sealed class AdvisorStreamEvent {
  const AdvisorStreamEvent();
}

class AdvisorToolActivity extends AdvisorStreamEvent {
  const AdvisorToolActivity(this.toolName);
  final String toolName;
}

class AdvisorTextDelta extends AdvisorStreamEvent {
  const AdvisorTextDelta(this.delta);
  final String delta;
}

class AdvisorTurnDone extends AdvisorStreamEvent {
  const AdvisorTurnDone({
    required this.replyText,
    required this.toolsUsed,
    required this.suggestions,
    required this.inputTokens,
    required this.outputTokens,
  });

  final String replyText;
  final List<String> toolsUsed;
  final List<String> suggestions;
  final int inputTokens;
  final int outputTokens;
}

class AdvisorError extends AdvisorStreamEvent {
  const AdvisorError(this.failure);
  final LlmFailure failure;
}

/// Orchestrates Brom's read-only Advisor/Mentor turns (`RF-BRM-015`..`017`) within a 6–8k token budget.
class BromAdvisorOrchestrator {
  BromAdvisorOrchestrator({
    required this.provider,
    this.maxToolRounds = 4,
    this.maxContextChars = 22000,
  });

  final LlmProvider provider;
  final int maxToolRounds;
  final int maxContextChars;

  Stream<AdvisorStreamEvent> ask({
    required String apiKey,
    required String model,
    required bool useNativeTools,
    required List<LlmMessage> history,
    required String userMessage,
    required AdvisorContextData contextData,
  }) async* {
    final systemPrompt = _buildSystemPrompt(
      contextData: contextData,
      useNativeTools: useNativeTools,
    );

    final workingMessages = <LlmMessage>[
      LlmMessage(role: LlmRole.system, content: systemPrompt),
      ..._trimHistory(
        history,
        remainingChars: max(
          2000,
          maxContextChars - systemPrompt.length - userMessage.length,
        ),
      ),
      LlmMessage(role: LlmRole.user, content: userMessage),
    ];

    final toolsUsed = <String>[];
    var totalIn = 0;
    var totalOut = 0;
    var repairedMalformedOnce = false;

    for (var round = 0; round <= maxToolRounds; round++) {
      final request = LlmRequest(
        apiKey: apiKey,
        model: model,
        messages: workingMessages,
        temperature: 0.6,
        maxOutputTokens: 1200,
        tools: useNativeTools ? advisorToolDefinitions : const [],
        useNativeTools: useNativeTools,
      );

      if (useNativeTools) {
        final streamedBuffer = StringBuffer();
        LlmTurnCompleted? completed;
        LlmFailure? streamFailure;

        await for (final ev in provider.streamTurn(request)) {
          switch (ev) {
            case LlmTextDelta(:final delta):
              streamedBuffer.write(delta);
              yield AdvisorTextDelta(delta);
            case LlmTurnCompleted():
              completed = ev;
            case LlmStreamError(:final failure):
              streamFailure = failure;
          }
        }

        if (streamFailure != null) {
          yield AdvisorError(streamFailure);
          return;
        }
        if (completed == null) {
          yield const AdvisorError(
            LlmFailure(
              LlmFailureKind.malformedResponse,
              'Resposta incompleta do provedor de IA.',
            ),
          );
          return;
        }

        totalIn += completed.estimatedInputTokens;
        totalOut += completed.estimatedOutputTokens;

        if (completed.toolCalls.isEmpty || round == maxToolRounds) {
          final finalReply = completed.fullText.trim().isNotEmpty
              ? completed.fullText.trim()
              : streamedBuffer.toString().trim();
          yield AdvisorTurnDone(
            replyText: finalReply,
            toolsUsed: toolsUsed.toSet().toList(),
            suggestions: _defaultFollowUpSuggestions(contextData),
            inputTokens: totalIn,
            outputTokens: totalOut,
          );
          return;
        }

        workingMessages.add(
          LlmMessage(
            role: LlmRole.assistant,
            content: completed.fullText,
            toolCalls: completed.toolCalls,
          ),
        );
        for (final call in completed.toolCalls) {
          toolsUsed.add(call.name);
          yield AdvisorToolActivity(call.name);
          final toolOutput = executeAdvisorTool(call, contextData);
          workingMessages.add(
            LlmMessage(
              role: LlmRole.tool,
              content: toolOutput,
              toolCallId: call.id,
              toolName: call.name,
            ),
          );
        }
      } else {
        // Fallback structured JSON / plain-text loop.
        final LlmResponse response;
        try {
          response = await provider.generateJson(request);
        } on LlmFailure catch (f) {
          yield AdvisorError(f);
          return;
        }

        totalIn += response.estimatedInputTokens;
        totalOut += response.estimatedOutputTokens;

        final parsed = DualProtocolParser.parse(response.text);
        if (parsed.isMalformedJson && !repairedMalformedOnce) {
          repairedMalformedOnce = true;
          workingMessages.add(
            LlmMessage(role: LlmRole.assistant, content: response.text),
          );
          workingMessages.add(
            const LlmMessage(
              role: LlmRole.user,
              content:
                  'Sua resposta anterior trouxe JSON malformado. Responda usando JSON válido com {"reply": "...", "tool_calls": [], "suggestions": []} ou texto simples em português.',
            ),
          );
          continue;
        }

        if (parsed.toolCalls.isEmpty || round == maxToolRounds) {
          final reply = parsed.replyText.isNotEmpty
              ? parsed.replyText
              : response.text.trim();
          yield AdvisorTextDelta(reply);
          yield AdvisorTurnDone(
            replyText: reply,
            toolsUsed: toolsUsed.toSet().toList(),
            suggestions: parsed.suggestions.isNotEmpty
                ? parsed.suggestions
                : _defaultFollowUpSuggestions(contextData),
            inputTokens: totalIn,
            outputTokens: totalOut,
          );
          return;
        }

        workingMessages.add(
          LlmMessage(role: LlmRole.assistant, content: response.text),
        );
        final toolSummaries = <String>[];
        for (final call in parsed.toolCalls) {
          toolsUsed.add(call.name);
          yield AdvisorToolActivity(call.name);
          final out = executeAdvisorTool(call, contextData);
          toolSummaries.add('${call.name} => $out');
        }
        workingMessages.add(
          LlmMessage(
            role: LlmRole.user,
            content:
                'Resultados das consultas offline:\n${toolSummaries.join('\n')}\nAgora responda em português com base nesses dados.',
          ),
        );
      }
    }
  }

  String _buildSystemPrompt({
    required AdvisorContextData contextData,
    required bool useNativeTools,
  }) {
    final buf = StringBuffer()
      ..writeln(
        'Você é Brom Cinzamanto, um velho mentor de taverna sábio e paciente, atuando como Conselheiro de D&D 5e (exclusivamente regras do SRD 5.1 em português do Brasil).',
      )
      ..writeln(
        'Use rigorosamente os termos em pt-BR do glossário: Salvaguarda, Classe de Armadura (CA), Pontos de Vida (PV), Bônus de Proficiência (BP), Círculo de magia, Sintonização.',
      )
      ..writeln(
        'MODO SOMENTE LEITURA: você NÃO altera a ficha nem rola dados no lugar do jogador; apenas consulta os dados reais via ferramentas e dá conselhos táticos práticos, sinergias de grupo e simulações de avanço.',
      )
      ..writeln(
        'NUNCA invente magias, talentos ou habilidades de livros protegidos fora do SRD 5.1/pacotes ativos. Sempre consulte `lookup_srd` ou `preview_progression` antes de afirmar valores ou regras específicas.',
      );

    if (contextData.character != null && contextData.computedSheet != null) {
      final doc = contextData.character!;
      final sheet = contextData.computedSheet!;
      final levelsByClass = <String, int>{};
      for (final l in doc.levels) {
        levelsByClass[l.classRef] = (levelsByClass[l.classRef] ?? 0) + 1;
      }
      final classesLabel = levelsByClass.entries
          .map(
            (e) =>
                '${contextData.content.classById(e.key)?.name.resolve().text ?? e.key} ${e.value}',
          )
          .join(' / ');
      buf.writeln(
        'Personagem em foco: ${doc.name} ($classesLabel, Nível ${sheet.totalLevel}, CA ${sheet.armorClass.total}, PV ${doc.state.hpCurrent}/${sheet.hpMax.total}). Use `inspect_character` e `preview_progression` para detalhes.',
      );
    }
    if (contextData.campaign != null) {
      final camp = contextData.campaign!;
      buf.writeln(
        'Campanha em foco: ${camp.name} (${camp.status.ptBr}, ${camp.characterIds.length} jogáveis, ${camp.referenceCharacters.length} referências). Use `inspect_campaign` para grupo, diário e notas.',
      );
    }

    if (!useNativeTools) {
      buf.writeln(
        'Para consultar ferramentas antes de responder, responda APENAS um JSON válido: {"reply": "", "tool_calls": [{"tool": "nome", "args": {...}}], "suggestions": []}. Quando já tiver todos os dados, responda com {"reply": "sua resposta em pt-BR", "tool_calls": [], "suggestions": ["pergunta curta 1", "pergunta curta 2"]}.',
      );
    }

    return buf.toString().trim();
  }

  List<LlmMessage> _trimHistory(
    List<LlmMessage> history, {
    required int remainingChars,
  }) {
    final kept = <LlmMessage>[];
    var used = 0;
    for (var i = history.length - 1; i >= 0; i--) {
      final msg = history[i];
      if (used + msg.content.length > remainingChars && kept.isNotEmpty) {
        break;
      }
      kept.add(msg);
      used += msg.content.length;
    }
    return kept.reversed.toList();
  }

  List<String> _defaultFollowUpSuggestions(AdvisorContextData ctx) {
    if (ctx.character != null && ctx.campaign != null) {
      return const [
        'Como melhorar minha sinergia com o grupo?',
        'Quais opções fazem sentido no próximo nível?',
      ];
    }
    if (ctx.character != null) {
      return const [
        'Qual é a melhor tática para este personagem em combate?',
        'Quais caminhos de avanço ou multiclasse combinam comigo?',
      ];
    }
    if (ctx.campaign != null) {
      return const [
        'Quais lacunas ou sinergias o grupo da campanha tem hoje?',
        'O que vale destacar das últimas sessões e missões?',
      ];
    }
    return const [
      'Quais magias de 1º círculo do SRD são mais versáteis?',
      'Explique como funciona concentração em D&D 5e.',
    ];
  }
}

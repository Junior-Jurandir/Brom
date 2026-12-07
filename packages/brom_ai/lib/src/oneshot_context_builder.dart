import 'dart:convert';
import 'dart:math';

import 'package:brom_ai/src/adventure_models.dart';
import 'package:brom_ai/src/llm_provider.dart';
import 'package:brom_ai/src/memory_manager.dart';
import 'package:brom_ai/src/memory_models.dart';
import 'package:content_model/content_model.dart';
import 'package:dnd_rules/dnd_rules.dart';

/// Builds a prioritized context window for Brom One-shot (`06-brom-mestre-ia.md` §6.2),
/// strictly staying within [maxInputTokens] (6.000–8.000 tokens target).
class OneShotContextBuilder {
  const OneShotContextBuilder({
    this.maxInputTokens = 7000,
    this.maxRecentTurns = 12,
  });

  final int maxInputTokens;
  final int maxRecentTurns;

  List<LlmMessage> buildMessages({
    required AdventureDocument adventure,
    required CharacterDocument character,
    required ComputedSheet sheet,
    required ContentIndex content,
    required bool useNativeTools,
    List<MemoryEntry> longTermMemories = const [],
    String latestQueryText = '',
    String? extraDirective,
  }) {
    final resolvedQuery = latestQueryText.trim().isNotEmpty
        ? latestQueryText.trim()
        : (adventure.turns.lastOrNull?.content ?? '');
    final systemPrompt = _buildSystemPrompt(
      adventure: adventure,
      character: character,
      sheet: sheet,
      content: content,
      useNativeTools: useNativeTools,
      longTermMemories: longTermMemories,
      latestQueryText: resolvedQuery,
    );

    final systemMsg = LlmMessage(role: LlmRole.system, content: systemPrompt);
    final systemTokens = estimateTokenCount(systemPrompt);
    final remainingForTurns = max(600, maxInputTokens - systemTokens - 250);

    final turnMessages = <LlmMessage>[];
    final candidateTurns = adventure.turns.length > maxRecentTurns
        ? adventure.turns.sublist(adventure.turns.length - maxRecentTurns)
        : adventure.turns;

    // Collect from newest to oldest so we keep the freshest turns within budget.
    var usedTokens = 0;
    final reversedKept = <LlmMessage>[];
    for (var i = candidateTurns.length - 1; i >= 0; i--) {
      final t = candidateTurns[i];
      final role = t.role == 'player' ? LlmRole.user : LlmRole.assistant;
      final eventsSuffix = t.events.isEmpty
          ? ''
          : '\n[Eventos: ${t.events.map((e) => '${e.title}: ${e.detail}').join(' | ')}]';
      final contentText = '${t.content}$eventsSuffix'.trim();
      if (contentText.isEmpty) continue;
      final cost = estimateTokenCount(contentText);
      if (reversedKept.isNotEmpty && usedTokens + cost > remainingForTurns) {
        break;
      }
      reversedKept.add(LlmMessage(role: role, content: contentText));
      usedTokens += cost;
    }

    turnMessages.addAll(reversedKept.reversed);

    if (extraDirective != null && extraDirective.trim().isNotEmpty) {
      turnMessages.add(
        LlmMessage(role: LlmRole.user, content: extraDirective.trim()),
      );
    }

    return [systemMsg, ...turnMessages];
  }

  String _buildSystemPrompt({
    required AdventureDocument adventure,
    required CharacterDocument character,
    required ComputedSheet sheet,
    required ContentIndex content,
    required bool useNativeTools,
    List<MemoryEntry> longTermMemories = const [],
    String latestQueryText = '',
  }) {
    final buf = StringBuffer()
      ..writeln(
        'Você é **Brom Cinzamanto**, o Guardião das Histórias — Mestre de D&D 5e usando exclusivamente o **SRD 5.1**.',
      )
      ..writeln()
      ..writeln('### Bloco 1 · Diretrizes de Narração')
      ..writeln(
        '- Escreva em português do Brasil seguindo o glossário oficial: Salvaguarda, Círculo de magia, Classe de Armadura (CA), Pontos de Vida (PV), Iniciativa.',
      )
      ..writeln(
        '- Voz em 2ª pessoa do singular, sensorial à luz de taverna, em **2 a 4 parágrafos curtos por turno**.',
      )
      ..writeln(
        '- NUNCA decida ações ou falas pelo jogador. Sempre devolva o controle ("O que você faz?").',
      )
      ..writeln(
        '- NUNCA invente resultados de dados, dano, cura, espaços de magia ou itens só na narração: sempre invoque as ferramentas determinísticas.',
      )
      ..writeln(
        '- Sessão Zero -> Tom: ${adventure.sessionZero.tone.ptBr} (${adventure.sessionZero.tone.promptDescription})',
      );

    if (adventure.sessionZero.lines.isNotEmpty) {
      buf.writeln(
        '- LINHAS (proibições absolutas, NUNCA inclua): ${adventure.sessionZero.lines.join(', ')}.',
      );
    }
    if (adventure.sessionZero.veils.isNotEmpty) {
      buf.writeln(
        '- VÉUS (trate apenas fora de cena / fade-to-black): ${adventure.sessionZero.veils.join(', ')}.',
      );
    }
    if (adventure.worldState.xCardTopics.isNotEmpty) {
      buf.writeln(
        '- CARTA X acionada anteriormente (EVITE completamente): ${adventure.worldState.xCardTopics.join(', ')}.',
      );
    }

    buf
      ..writeln()
      ..writeln('### Bloco 2 · Ficha do Jogador (${character.name})')
      ..writeln(_compactCharacterBlock(character, sheet, content))
      ..writeln()
      ..writeln('### Bloco 3 · Roteiro Oculto (Cena Atual e Próxima)')
      ..writeln(_compactBlueprintSlice(adventure));

    final combat = adventure.worldState.combat;
    if (combat != null && combat.active) {
      buf
        ..writeln()
        ..writeln('### Bloco 4 · Combate Ativo')
        ..writeln(
          'Rodada ${combat.round} · Turno atual: ${combat.currentCombatant?.name ?? '-'}',
        );
      for (final c in combat.combatants) {
        buf.writeln(
          '- ${c.name}: Init ${c.initiative}, CA ${c.ac}, PV ${c.hpCurrent}/${c.hpMax}${c.attackSummary.isNotEmpty ? ' · ${c.attackSummary}' : ''}',
        );
      }
    }

    if (longTermMemories.isNotEmpty) {
      final sceneText = adventure.blueprint.scenes
          .where((s) => s.id == adventure.worldState.currentSceneId)
          .map((s) => '${s.title} ${s.summary}')
          .join(' ');
      final selected = MemoryManager.selectRelevant(
        longTermMemories,
        queryText: latestQueryText,
        sceneText: sceneText,
        currentSessionIndex: adventure.sessionNumber,
        maxTokens: 800,
      );
      if (selected.isNotEmpty) {
        buf
          ..writeln()
          ..writeln('### Bloco 5 · Memória Relevante da Campanha')
          ..writeln(MemoryManager.formatMemoryBlock(selected));
      }
    } else if (adventure.worldState.memories.isNotEmpty) {
      buf
        ..writeln()
        ..writeln('### Bloco 5 · Memória da Aventura');
      for (final m in adventure.worldState.memories.reversed.take(6)) {
        buf.writeln('- [${m['kind']}] ${m['title']}: ${m['body']}');
      }
    }

    if (adventure.rollingSummary.trim().isNotEmpty) {
      buf
        ..writeln()
        ..writeln('### Bloco 6 · Resumo Acumulado')
        ..writeln(_clip(adventure.rollingSummary.trim(), 1800));
    }

    buf.writeln();
    if (useNativeTools) {
      buf
        ..writeln('### Ferramentas Nativas')
        ..writeln(
          'Use as ferramentas declaradas para rolagens (`request_player_check`, `request_saving_throw`, `roll_npc`), dano/cura/espaços/itens/condições/descanso/XP, combate e `suggest_actions`.',
        );
    } else {
      buf
        ..writeln('### Formato JSON Obrigatório (Modo Fallback)')
        ..writeln(
          'Responda APENAS com um único objeto JSON válido neste formato:',
        )
        ..writeln(
          jsonEncode({
            'narration': 'Texto narrativo em pt-BR (2 a 4 parágrafos curtos).',
            'actions': [
              {
                'tool': 'request_player_check',
                'args': {
                  'ability': 'dex',
                  'skill': 'stealth',
                  'dc': 12,
                  'reason': 'Passar sem ser notado',
                },
              },
            ],
            'suggestions': ['Ação rápida 1', 'Ação rápida 2'],
          }),
        );
    }

    return buf.toString();
  }

  String _compactCharacterBlock(
    CharacterDocument doc,
    ComputedSheet sheet,
    ContentIndex content,
  ) {
    final raceName =
        content.races[doc.raceRef]?.name.resolve().text ?? doc.raceRef;
    final classMap = <String, int>{};
    for (final l in doc.levels) {
      final clsName =
          content.classes[l.classRef]?.name.resolve().text ?? l.classRef;
      classMap[clsName] = (classMap[clsName] ?? 0) + 1;
    }
    final classesLabel = classMap.entries
        .map((e) => '${e.key} ${e.value}')
        .join(' / ');
    final topSkills = sheet.skills.values
        .where((s) => s.level != SkillProficiencyLevel.none)
        .map((s) => '${s.skill.ptBr} ${_signed(s.bonus)}')
        .take(6)
        .join(', ');
    final attacks = sheet.attacks
        .take(4)
        .map(
          (a) =>
              '${a.name} (${_signed(a.toHit)}, ${a.damageDice}${_signedZeroEmpty(a.damageBonus)})',
        )
        .join(', ');
    final slots = [
      for (final e in sheet.spellSlots.entries)
        '${e.key}º: ${max(0, e.value - (doc.state.slotsSpent[e.key] ?? 0))}/${e.value}',
    ].join(' · ');

    return [
      '$raceName · $classesLabel (Nível ${sheet.totalLevel}) · CA ${sheet.armorClass.total} · PV ${doc.state.hpCurrent}/${sheet.hpMax.total} · BP +${sheet.proficiencyBonus}',
      'Atributos: ${Ability.values.map((a) => '${a.shortPtBr} ${sheet.abilities[a] ?? 10} (${_signed(sheet.abilityModifiers[a] ?? 0)})').join(' | ')}',
      if (topSkills.isNotEmpty) 'Perícias proficientes: $topSkills',
      if (attacks.isNotEmpty) 'Ataques: $attacks',
      if (slots.isNotEmpty) 'Espaços de Magia: $slots',
      if (doc.state.conditions.isNotEmpty)
        'Condições: ${doc.state.conditions.map((c) => c.ptBr).join(', ')}',
    ].join('\n');
  }

  String _compactBlueprintSlice(AdventureDocument adv) {
    final buf = StringBuffer()
      ..writeln('Título: ${adv.blueprint.title}')
      ..writeln('Premissa: ${_clip(adv.blueprint.premise, 300)}');

    final scenes = adv.blueprint.scenes;
    if (scenes.isNotEmpty) {
      var idx = scenes.indexWhere((s) => s.id == adv.worldState.currentSceneId);
      if (idx < 0) idx = 0;
      final current = scenes[idx];
      buf.writeln(
        'Cena atual [${current.id} | ${current.kind}]: ${current.title} — ${_clip(current.summary, 400)}',
      );
      if (current.clues.isNotEmpty) {
        buf.writeln('Pistas: ${current.clues.join('; ')}');
      }
      if (current.encounterMonsters.isNotEmpty) {
        buf.writeln(
          'Encontros previstos: ${current.encounterMonsters.join(', ')}',
        );
      }
      if (idx + 1 < scenes.length) {
        final next = scenes[idx + 1];
        buf.writeln(
          'Próxima cena [${next.id} | ${next.kind}]: ${next.title} — ${_clip(next.summary, 250)}',
        );
      }
    }

    if (adv.blueprint.npcs.isNotEmpty) {
      buf.writeln(
        'PNJs: ${adv.blueprint.npcs.take(4).map((n) => '${n.name} (${n.role}: ${n.motivation})').join('; ')}',
      );
    }

    final comp = adv.worldState.companion;
    if (comp != null) {
      buf.writeln(
        'Companheiro PNJ: ${comp.name} (${comp.role}, CA ${comp.ac}, PV ${comp.hpCurrent}/${comp.hpMax}, +${comp.attackBonus} ${comp.damageDice})',
      );
    }
    return buf.toString();
  }
}

String _signed(int n) => n >= 0 ? '+$n' : '$n';
String _signedZeroEmpty(int n) => n == 0 ? '' : (n > 0 ? '+$n' : '$n');
String _clip(String s, int maxLen) =>
    s.length <= maxLen ? s : '${s.substring(0, maxLen - 3)}...';

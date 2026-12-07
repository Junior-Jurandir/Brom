import 'dart:convert';
import 'dart:math';

import 'package:brom_ai/src/adventure_models.dart';
import 'package:brom_ai/src/advisor_tools.dart';
import 'package:brom_ai/src/llm_provider.dart';
import 'package:brom_ai/src/srd_monsters.dart';
import 'package:content_model/content_model.dart';
import 'package:dnd_rules/dnd_rules.dart';

/// Full deterministic tool catalog for M6B Brom One-shot (`06-brom-mestre-ia.md` §3).
const List<LlmToolDefinition> oneshotToolDefinitions = [
  LlmToolDefinition(
    name: 'request_player_check',
    description:
        'Pausa o turno para o jogador realizar um teste de atributo ou perícia (app ou dado físico).',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'ability': {
          'type': 'string',
          'enum': ['str', 'dex', 'con', 'int', 'wis', 'cha'],
        },
        'skill': {'type': 'string'},
        'dc': {'type': 'integer'},
        'reason': {'type': 'string'},
        'advantage': {'type': 'boolean'},
        'disadvantage': {'type': 'boolean'},
      },
      'required': ['ability', 'dc', 'reason'],
    },
  ),
  LlmToolDefinition(
    name: 'request_saving_throw',
    description: 'Pausa o turno para o jogador realizar uma Salvaguarda.',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'ability': {
          'type': 'string',
          'enum': ['str', 'dex', 'con', 'int', 'wis', 'cha'],
        },
        'dc': {'type': 'integer'},
        'reason': {'type': 'string'},
        'onFailSummary': {'type': 'string'},
        'advantage': {'type': 'boolean'},
        'disadvantage': {'type': 'boolean'},
      },
      'required': ['ability', 'dc', 'reason'],
    },
  ),
  LlmToolDefinition(
    name: 'roll_npc',
    description:
        'Rola dados determinísticos para ataque, dano ou teste de PNJ/monstro.',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'formula': {'type': 'string'},
        'label': {'type': 'string'},
        'modifier': {'type': 'integer'},
        'targetAc': {'type': 'integer'},
      },
      'required': ['formula', 'label'],
    },
  ),
  LlmToolDefinition(
    name: 'apply_damage',
    description:
        'Aplica dano ao personagem do jogador na ficha real (absorve PV temporários e respeita resistências).',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'amount': {'type': 'integer'},
        'damageType': {'type': 'string'},
        'source': {'type': 'string'},
      },
      'required': ['amount', 'source'],
    },
  ),
  LlmToolDefinition(
    name: 'apply_healing',
    description: 'Cura Pontos de Vida do personagem na ficha real.',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'amount': {'type': 'integer'},
        'source': {'type': 'string'},
      },
      'required': ['amount', 'source'],
    },
  ),
  LlmToolDefinition(
    name: 'spend_spell_slot',
    description:
        'Gasta um espaço de magia do círculo indicado na ficha real (falha se não houver espaço livre).',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'level': {'type': 'integer'},
        'isPact': {'type': 'boolean'},
        'spellName': {'type': 'string'},
      },
      'required': ['level'],
    },
  ),
  LlmToolDefinition(
    name: 'use_resource',
    description:
        'Gasta usos de um recurso de classe ou raça (ex.: Fúria, Retomar Fôlego, Inspiração de Bardo).',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'resourceId': {'type': 'string'},
        'amount': {'type': 'integer'},
      },
      'required': ['resourceId'],
    },
  ),
  LlmToolDefinition(
    name: 'give_item',
    description:
        'Adiciona item do SRD ou item narrativo personalizado ao inventário da ficha.',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'itemRef': {'type': 'string'},
        'customName': {'type': 'string'},
        'qty': {'type': 'integer'},
        'notes': {'type': 'string'},
      },
    },
  ),
  LlmToolDefinition(
    name: 'remove_item',
    description: 'Remove ou reduz quantidade de um item no inventário.',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'inventoryEntryId': {'type': 'string'},
        'qty': {'type': 'integer'},
      },
      'required': ['inventoryEntryId'],
    },
  ),
  LlmToolDefinition(
    name: 'modify_currency',
    description: 'Adiciona ou subtrai moedas (pc, pp, pe, po, pl) da ficha.',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'cp': {'type': 'integer'},
        'sp': {'type': 'integer'},
        'ep': {'type': 'integer'},
        'gp': {'type': 'integer'},
        'pp': {'type': 'integer'},
      },
    },
  ),
  LlmToolDefinition(
    name: 'apply_condition',
    description: 'Aplica uma condição do SRD 5.1 à ficha.',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'condition': {'type': 'string'},
        'duration': {'type': 'string'},
      },
      'required': ['condition'],
    },
  ),
  LlmToolDefinition(
    name: 'remove_condition',
    description: 'Remove uma condição ativa da ficha.',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'condition': {'type': 'string'},
      },
      'required': ['condition'],
    },
  ),
  LlmToolDefinition(
    name: 'take_rest',
    description: 'Executa um Descanso Curto ou Descanso Longo na ficha real.',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'type': {
          'type': 'string',
          'enum': ['short', 'long'],
        },
      },
      'required': ['type'],
    },
  ),
  LlmToolDefinition(
    name: 'award_xp',
    description: 'Concede XP ao personagem e verifica se alcançou novo nível.',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'amount': {'type': 'integer'},
        'reason': {'type': 'string'},
      },
      'required': ['amount', 'reason'],
    },
  ),
  LlmToolDefinition(
    name: 'combat_start',
    description:
        'Inicia combate simplificado em teatro da mente, rolando iniciativa para jogador, companheiro e inimigos do SRD.',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'enemies': {
          'type': 'array',
          'items': {
            'type': 'object',
            'properties': {
              'monsterRef': {'type': 'string'},
              'name': {'type': 'string'},
              'count': {'type': 'integer'},
            },
          },
        },
      },
      'required': ['enemies'],
    },
  ),
  LlmToolDefinition(
    name: 'combat_next_turn',
    description: 'Avança para o próximo combatente na ordem de iniciativa.',
    parametersSchema: {'type': 'object', 'properties': {}},
  ),
  LlmToolDefinition(
    name: 'combat_damage_enemy',
    description: 'Aplica dano a um inimigo ativo no combate.',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'enemyId': {'type': 'string'},
        'amount': {'type': 'integer'},
      },
      'required': ['enemyId', 'amount'],
    },
  ),
  LlmToolDefinition(
    name: 'combat_end',
    description: 'Encerra o combate ativo.',
    parametersSchema: {'type': 'object', 'properties': {}},
  ),
  LlmToolDefinition(
    name: 'advance_scene',
    description: 'Atualiza a cena atual no roteiro oculto da aventura.',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'sceneId': {'type': 'string'},
        'summary': {'type': 'string'},
      },
      'required': ['sceneId'],
    },
  ),
  LlmToolDefinition(
    name: 'record_memory',
    description:
        'Registra fato relevante (PNJ, local, pista, missão) na memória da aventura.',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'kind': {'type': 'string'},
        'title': {'type': 'string'},
        'body': {'type': 'string'},
        'keywords': {
          'type': 'array',
          'items': {'type': 'string'},
        },
      },
      'required': ['kind', 'title', 'body'],
    },
  ),
  LlmToolDefinition(
    name: 'suggest_actions',
    description: 'Define de 2 a 4 ações rápidas sugeridas para o jogador.',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'options': {
          'type': 'array',
          'items': {'type': 'string'},
        },
      },
      'required': ['options'],
    },
  ),
  LlmToolDefinition(
    name: 'lookup_srd',
    description:
        'Consulta offline no SRD 5.1 e pacotes ativos por magias, itens, classes ou monstros.',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'type': {
          'type': 'string',
          'enum': [
            'spell',
            'item',
            'class',
            'subclass',
            'race',
            'background',
            'all',
          ],
        },
        'query': {'type': 'string'},
      },
      'required': ['type', 'query'],
    },
  ),
  LlmToolDefinition(
    name: 'inspect_character',
    description: 'Lê valores calculados em dnd_rules da ficha atual.',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'section': {
          'type': 'string',
          'enum': ['overview', 'combat', 'spells', 'inventory', 'progression'],
        },
      },
      'required': ['section'],
    },
  ),
];

/// Parsed and rolled dice expression result.
class DiceFormulaRoll {
  const DiceFormulaRoll({
    required this.formula,
    required this.rolls,
    required this.bonus,
    required this.total,
  });

  final String formula;
  final List<int> rolls;
  final int bonus;
  final int total;
}

/// Evaluates `NdM`, `NdM+K`, `NdM-K` deterministically via [DiceRoller].
DiceFormulaRoll rollDiceFormula(
  String formula,
  DiceRoller roller, {
  int extraModifier = 0,
}) {
  final cleaned = formula.replaceAll(' ', '').toLowerCase();
  final match = RegExp(r'^(\d*)d(\d+)([+-]\d+)?$').firstMatch(cleaned);
  final int count;
  final int sides;
  final int inlineMod;
  if (match != null) {
    count = (int.tryParse(match.group(1) ?? '') ?? 1).clamp(1, 30);
    sides = (int.tryParse(match.group(2) ?? '') ?? 20).clamp(2, 100);
    inlineMod = int.tryParse(match.group(3) ?? '') ?? 0;
  } else {
    count = 1;
    sides = 20;
    inlineMod = 0;
  }
  final rolls = roller.roll(count, sides);
  final bonus = inlineMod + extraModifier;
  final sum = rolls.fold<int>(0, (a, b) => a + b) + bonus;
  return DiceFormulaRoll(
    formula:
        '${count}d$sides${bonus == 0 ? '' : (bonus > 0 ? '+$bonus' : '$bonus')}',
    rolls: rolls,
    bonus: bonus,
    total: max(0, sum),
  );
}

/// Result returned by executing one deterministic one-shot tool call.
class OneShotToolExecutionResult {
  const OneShotToolExecutionResult({
    required this.character,
    required this.adventure,
    required this.toolResponseJson,
    this.eventCard,
    this.pendingRoll,
    this.suggestions,
  });

  final CharacterDocument character;
  final AdventureDocument adventure;
  final String toolResponseJson;
  final AdventureEventCard? eventCard;
  final PendingRollRequest? pendingRoll;
  final List<String>? suggestions;
}

int _idCounter = 0;
String _nextId(String prefix) {
  _idCounter++;
  return '${prefix}_${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
}

Map<String, dynamic> _deepJsonSnapshot(CharacterDocument doc) =>
    Map<String, dynamic>.from(
      jsonDecode(jsonEncode(doc.toJson())) as Map<String, Object?>,
    );

/// Executes one deterministic tool call against [character], [content], and [adventure].
OneShotToolExecutionResult executeOneShotTool(
  LlmToolCall call, {
  required CharacterDocument character,
  required ContentIndex content,
  required AdventureDocument adventure,
  required DiceRoller roller,
  required DateTime now,
  UnitSystem unitSystem = UnitSystem.metric,
}) {
  final sheet = computeSheet(character, content);

  switch (call.name) {
    case 'request_player_check':
      final ability = _parseAbility(call.arguments['ability'] as String?);
      final skill = _parseSkill(call.arguments['skill'] as String?);
      final dc = ((call.arguments['dc'] as num?)?.toInt() ?? 12).clamp(1, 35);
      final reason =
          (call.arguments['reason'] as String?)?.trim().isNotEmpty == true
          ? (call.arguments['reason'] as String).trim()
          : (skill?.ptBr ?? ability.ptBr);
      final adv = (call.arguments['advantage'] as bool?) ?? false;
      final disadv = (call.arguments['disadvantage'] as bool?) ?? false;
      final req = PendingRollRequest(
        id: _nextId('roll'),
        toolCallId: call.id,
        isSavingThrow: false,
        ability: skill?.defaultAbility ?? ability,
        skill: skill,
        dc: dc,
        reason: reason,
        advantage: adv,
        disadvantage: disadv,
      );
      final updatedAdv = adventure.copyWith(
        worldState: adventure.worldState.copyWith(pendingRoll: req),
        updatedAt: now,
      );
      return OneShotToolExecutionResult(
        character: character,
        adventure: updatedAdv,
        pendingRoll: req,
        toolResponseJson: jsonEncode({
          'status': 'awaiting_player_roll',
          'ability': req.ability.code,
          'skill': req.skill?.name,
          'dc': req.dc,
          'reason': req.reason,
        }),
      );

    case 'request_saving_throw':
      final ability = _parseAbility(call.arguments['ability'] as String?);
      final dc = ((call.arguments['dc'] as num?)?.toInt() ?? 12).clamp(1, 35);
      final reason =
          (call.arguments['reason'] as String?)?.trim().isNotEmpty == true
          ? (call.arguments['reason'] as String).trim()
          : 'Salvaguarda de ${ability.ptBr}';
      final onFail = call.arguments['onFailSummary'] as String?;
      final adv = (call.arguments['advantage'] as bool?) ?? false;
      final disadv = (call.arguments['disadvantage'] as bool?) ?? false;
      final req = PendingRollRequest(
        id: _nextId('save'),
        toolCallId: call.id,
        isSavingThrow: true,
        ability: ability,
        dc: dc,
        reason: reason,
        advantage: adv,
        disadvantage: disadv,
        onFailSummary: onFail,
      );
      final updatedAdv = adventure.copyWith(
        worldState: adventure.worldState.copyWith(pendingRoll: req),
        updatedAt: now,
      );
      return OneShotToolExecutionResult(
        character: character,
        adventure: updatedAdv,
        pendingRoll: req,
        toolResponseJson: jsonEncode({
          'status': 'awaiting_player_roll',
          'isSavingThrow': true,
          'ability': req.ability.code,
          'dc': req.dc,
          'reason': req.reason,
        }),
      );

    case 'roll_npc':
      final formula = (call.arguments['formula'] as String?) ?? '1d20';
      final label =
          (call.arguments['label'] as String?)?.trim().isNotEmpty == true
          ? (call.arguments['label'] as String).trim()
          : 'Rolagem de PNJ';
      final mod = (call.arguments['modifier'] as num?)?.toInt() ?? 0;
      final targetAc = (call.arguments['targetAc'] as num?)?.toInt();
      final res = rollDiceFormula(formula, roller, extraModifier: mod);
      final hitText = targetAc == null
          ? ''
          : (res.total >= targetAc
                ? ' · Acertou CA $targetAc!'
                : ' · Errou CA $targetAc');
      final card = AdventureEventCard(
        id: _nextId('ev'),
        kind: AdventureEventKind.npcRoll,
        title: label,
        detail:
            '${res.formula}: [${res.rolls.join(' + ')}] = ${res.total}$hitText',
      );
      return OneShotToolExecutionResult(
        character: character,
        adventure: adventure,
        eventCard: card,
        toolResponseJson: jsonEncode({
          'label': label,
          'formula': res.formula,
          'rolls': res.rolls,
          'total': res.total,
          if (targetAc != null) 'hit': res.total >= targetAc,
        }),
      );

    case 'apply_damage':
      final amount = (call.arguments['amount'] as num?)?.toInt() ?? 0;
      final source = (call.arguments['source'] as String?) ?? 'Ataque';
      if (amount <= 0) {
        return OneShotToolExecutionResult(
          character: character,
          adventure: adventure,
          toolResponseJson: jsonEncode({
            'ok': false,
            'error': 'Valor de dano deve ser positivo.',
          }),
        );
      }
      final damageType = _parseDamageType(
        call.arguments['damageType'] as String?,
      );
      final snapshot = _deepJsonSnapshot(character);
      final outcome = applyDamage(
        character,
        amount,
        sheet,
        damageType: damageType,
        now: now,
      );
      final sanityAlert =
          amount > 2 * sheet.hpMax.total &&
          adventure.worldState.combat?.active != true;
      final typeLabel = damageType != null
          ? ' (${damageType.ptBr.toLowerCase()})'
          : '';
      final alertLabel = sanityAlert
          ? ' [Alerta de sanidade — revise ou clique em Desfazer]'
          : '';
      final card = AdventureEventCard(
        id: _nextId('ev'),
        kind: sanityAlert
            ? AdventureEventKind.warning
            : AdventureEventKind.damage,
        title: 'Dano recebido: $source',
        detail:
            '−${outcome.effectiveDamage} PV$typeLabel · ${outcome.document.state.hpCurrent}/${sheet.hpMax.total} PV$alertLabel',
        undoable: true,
        characterSnapshotBeforeJson: snapshot,
      );
      return OneShotToolExecutionResult(
        character: outcome.document,
        adventure: adventure,
        eventCard: card,
        toolResponseJson: jsonEncode({
          'ok': true,
          'effectiveDamage': outcome.effectiveDamage,
          'absorbedByTempHp': outcome.absorbedByTempHp,
          'hpCurrent': outcome.document.state.hpCurrent,
          'hpMax': sheet.hpMax.total,
          'instantDeath': outcome.instantDeath,
          'sanityAlert': sanityAlert,
        }),
      );

    case 'apply_healing':
      final amount = (call.arguments['amount'] as num?)?.toInt() ?? 0;
      final source = (call.arguments['source'] as String?) ?? 'Cura';
      if (amount <= 0) {
        return OneShotToolExecutionResult(
          character: character,
          adventure: adventure,
          toolResponseJson: jsonEncode({
            'ok': false,
            'error': 'Valor de cura deve ser positivo.',
          }),
        );
      }
      final snapshot = _deepJsonSnapshot(character);
      final updated = applyHealing(character, amount, sheet, now: now);
      final healed = updated.state.hpCurrent - character.state.hpCurrent;
      final card = AdventureEventCard(
        id: _nextId('ev'),
        kind: AdventureEventKind.healing,
        title: 'Cura: $source',
        detail:
            '+$healed PV · ${updated.state.hpCurrent}/${sheet.hpMax.total} PV',
        undoable: true,
        characterSnapshotBeforeJson: snapshot,
      );
      return OneShotToolExecutionResult(
        character: updated,
        adventure: adventure,
        eventCard: card,
        toolResponseJson: jsonEncode({
          'ok': true,
          'healed': healed,
          'hpCurrent': updated.state.hpCurrent,
          'hpMax': sheet.hpMax.total,
        }),
      );

    case 'spend_spell_slot':
      final circle = ((call.arguments['level'] as num?)?.toInt() ?? 1).clamp(
        1,
        9,
      );
      final isPact = (call.arguments['isPact'] as bool?) ?? false;
      final spellName = (call.arguments['spellName'] as String?) ?? '';
      final snapshot = _deepJsonSnapshot(character);
      final updated = spendSpellSlot(
        character,
        sheet,
        circle,
        preferPact: isPact,
        now: now,
      );
      if (updated == null) {
        return OneShotToolExecutionResult(
          character: character,
          adventure: adventure,
          toolResponseJson: jsonEncode({
            'ok': false,
            'error': 'Sem espaços disponíveis no $circleº círculo.',
          }),
        );
      }
      final spellSuffix = spellName.trim().isEmpty ? '' : ' ($spellName)';
      final card = AdventureEventCard(
        id: _nextId('ev'),
        kind: AdventureEventKind.spellSlot,
        title: 'Espaço de magia gasto',
        detail: '$circleº círculo$spellSuffix',
        undoable: true,
        characterSnapshotBeforeJson: snapshot,
      );
      return OneShotToolExecutionResult(
        character: updated,
        adventure: adventure,
        eventCard: card,
        toolResponseJson: jsonEncode({'ok': true, 'circle': circle}),
      );

    case 'use_resource':
      final resQuery = (call.arguments['resourceId'] as String?) ?? '';
      final amount = ((call.arguments['amount'] as num?)?.toInt() ?? 1).clamp(
        1,
        10,
      );
      final norm = normalizeForSearch(resQuery);
      final resource = sheet.resources.where((r) {
        return normalizeForSearch(r.id) == norm ||
            normalizeForSearch(r.namePtBr).contains(norm) ||
            norm.contains(normalizeForSearch(r.namePtBr));
      }).firstOrNull;
      if (resource == null) {
        return OneShotToolExecutionResult(
          character: character,
          adventure: adventure,
          toolResponseJson: jsonEncode({
            'ok': false,
            'error': 'Recurso "$resQuery" não encontrado na ficha.',
          }),
        );
      }
      final spent = character.state.resourcesSpent[resource.id] ?? 0;
      if (spent + amount > resource.maxUses) {
        return OneShotToolExecutionResult(
          character: character,
          adventure: adventure,
          toolResponseJson: jsonEncode({
            'ok': false,
            'error':
                'Usos insuficientes de ${resource.namePtBr} (${resource.maxUses - spent}/${resource.maxUses} restantes).',
          }),
        );
      }
      final snapshot = _deepJsonSnapshot(character);
      final updated = spendResource(
        character,
        resource.id,
        resource.maxUses,
        amount: amount,
        now: now,
      );
      final remaining =
          resource.maxUses - (updated.state.resourcesSpent[resource.id] ?? 0);
      final card = AdventureEventCard(
        id: _nextId('ev'),
        kind: AdventureEventKind.resource,
        title: resource.namePtBr,
        detail: '−$amount uso(s) · $remaining/${resource.maxUses} restante(s)',
        undoable: true,
        characterSnapshotBeforeJson: snapshot,
      );
      return OneShotToolExecutionResult(
        character: updated,
        adventure: adventure,
        eventCard: card,
        toolResponseJson: jsonEncode({
          'ok': true,
          'resource': resource.namePtBr,
          'remaining': remaining,
        }),
      );

    case 'give_item':
      final itemRefArg = (call.arguments['itemRef'] as String?)?.trim() ?? '';
      final customNameArg =
          (call.arguments['customName'] as String?)?.trim() ?? '';
      final qty = ((call.arguments['qty'] as num?)?.toInt() ?? 1).clamp(1, 99);
      final notesArg = (call.arguments['notes'] as String?)?.trim() ?? '';

      ItemEntry? matched = itemRefArg.isNotEmpty
          ? content.items[itemRefArg]
          : null;
      if (matched == null) {
        final q = normalizeForSearch(
          customNameArg.isNotEmpty ? customNameArg : itemRefArg,
        );
        if (q.isNotEmpty) {
          for (final item in content.items.values) {
            final pt = normalizeForSearch(item.name.ptBr ?? '');
            final en = normalizeForSearch(item.name.en ?? '');
            if (pt == q || en == q || pt.contains(q) || en.contains(q)) {
              matched = item;
              break;
            }
          }
        }
      }

      final displayName = matched != null
          ? matched.name.resolve().text
          : (customNameArg.isNotEmpty
                ? customNameArg
                : (itemRefArg.isNotEmpty ? itemRefArg : 'Item narrativo'));
      final resolvedRef =
          matched?.id ??
          'custom:item:${normalizeForSearch(displayName).replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '')}';
      final entryNotes = matched != null
          ? notesArg
          : '[Item narrativo] $displayName${notesArg.isEmpty ? '' : ' · $notesArg'}';

      final snapshot = _deepJsonSnapshot(character);
      final updated = addItemToInventory(
        character,
        resolvedRef,
        entryId: _nextId('inv'),
        qty: qty,
        notes: entryNotes,
        now: now,
      );
      final card = AdventureEventCard(
        id: _nextId('ev'),
        kind: AdventureEventKind.itemGiven,
        title: 'Item recebido',
        detail: '$qty× $displayName',
        undoable: true,
        characterSnapshotBeforeJson: snapshot,
      );
      return OneShotToolExecutionResult(
        character: updated,
        adventure: adventure,
        eventCard: card,
        toolResponseJson: jsonEncode({
          'ok': true,
          'itemRef': resolvedRef,
          'name': displayName,
          'qty': qty,
        }),
      );

    case 'remove_item':
      final entryArg =
          (call.arguments['inventoryEntryId'] as String?)?.trim() ?? '';
      final qty = ((call.arguments['qty'] as num?)?.toInt() ?? 1).clamp(1, 99);
      InventoryItemEntry? target;
      for (final entry in character.inventory) {
        if (entry.id == entryArg || entry.itemRef == entryArg) {
          target = entry;
          break;
        }
        final item = content.items[entry.itemRef];
        final normEntry = normalizeForSearch(entryArg);
        if (normEntry.isNotEmpty &&
            ((item != null &&
                    normalizeForSearch(
                      item.name.resolve().text,
                    ).contains(normEntry)) ||
                normalizeForSearch(entry.notes).contains(normEntry))) {
          target = entry;
          break;
        }
      }
      if (target == null) {
        return OneShotToolExecutionResult(
          character: character,
          adventure: adventure,
          toolResponseJson: jsonEncode({
            'ok': false,
            'error': 'Item "$entryArg" não encontrado no inventário.',
          }),
        );
      }
      final snapshot = _deepJsonSnapshot(character);
      final itemName =
          content.items[target.itemRef]?.name.resolve().text ??
          (target.notes.isNotEmpty ? target.notes : target.itemRef);
      final updated = qty >= target.qty
          ? removeInventoryEntry(character, target.id, now: now)
          : updateInventoryEntry(
              character,
              target.id,
              qty: target.qty - qty,
              now: now,
            );
      final card = AdventureEventCard(
        id: _nextId('ev'),
        kind: AdventureEventKind.itemRemoved,
        title: 'Item removido',
        detail: '${min(qty, target.qty)}× $itemName',
        undoable: true,
        characterSnapshotBeforeJson: snapshot,
      );
      return OneShotToolExecutionResult(
        character: updated,
        adventure: adventure,
        eventCard: card,
        toolResponseJson: jsonEncode({'ok': true, 'removed': itemName}),
      );

    case 'modify_currency':
      final cpD = (call.arguments['cp'] as num?)?.toInt() ?? 0;
      final spD = (call.arguments['sp'] as num?)?.toInt() ?? 0;
      final epD = (call.arguments['ep'] as num?)?.toInt() ?? 0;
      final gpD = (call.arguments['gp'] as num?)?.toInt() ?? 0;
      final ppD = (call.arguments['pp'] as num?)?.toInt() ?? 0;
      final deltaCp =
          cpD + (spD * 10) + (epD * 50) + (gpD * 100) + (ppD * 1000);
      final newTotal = character.currency.totalCp + deltaCp;
      if (newTotal < 0) {
        return OneShotToolExecutionResult(
          character: character,
          adventure: adventure,
          toolResponseJson: jsonEncode({
            'ok': false,
            'error': 'Saldo de moedas insuficiente.',
          }),
        );
      }
      final rawNext = Currency(
        cp: character.currency.cp + cpD,
        sp: character.currency.sp + spD,
        ep: character.currency.ep + epD,
        gp: character.currency.gp + gpD,
        pp: character.currency.pp + ppD,
      );
      final nextCurrency =
          (rawNext.cp < 0 ||
              rawNext.sp < 0 ||
              rawNext.ep < 0 ||
              rawNext.gp < 0 ||
              rawNext.pp < 0)
          ? consolidateCurrency(Currency(cp: newTotal))
          : rawNext;
      final snapshot = _deepJsonSnapshot(character);
      final updated = character.copyWith(
        currency: nextCurrency,
        updatedAt: now,
      );
      final parts = <String>[
        if (ppD != 0) '${ppD > 0 ? '+' : ''}$ppD PL',
        if (gpD != 0) '${gpD > 0 ? '+' : ''}$gpD PO',
        if (epD != 0) '${epD > 0 ? '+' : ''}$epD PE',
        if (spD != 0) '${spD > 0 ? '+' : ''}$spD PP',
        if (cpD != 0) '${cpD > 0 ? '+' : ''}$cpD PC',
      ];
      final card = AdventureEventCard(
        id: _nextId('ev'),
        kind: AdventureEventKind.currency,
        title: 'Moedas atualizadas',
        detail: parts.isEmpty ? 'Sem alteração' : parts.join(' · '),
        undoable: true,
        characterSnapshotBeforeJson: snapshot,
      );
      return OneShotToolExecutionResult(
        character: updated,
        adventure: adventure,
        eventCard: card,
        toolResponseJson: jsonEncode({
          'ok': true,
          'currency': nextCurrency.toJson(),
        }),
      );

    case 'apply_condition':
      final cond = _parseCondition(call.arguments['condition'] as String?);
      if (cond == null) {
        return OneShotToolExecutionResult(
          character: character,
          adventure: adventure,
          toolResponseJson: jsonEncode({
            'ok': false,
            'error': 'Condição desconhecida.',
          }),
        );
      }
      if (character.state.conditions.contains(cond)) {
        return OneShotToolExecutionResult(
          character: character,
          adventure: adventure,
          toolResponseJson: jsonEncode({
            'ok': true,
            'condition': cond.ptBr,
            'alreadyActive': true,
          }),
        );
      }
      final snapshot = _deepJsonSnapshot(character);
      final updated = character.copyWith(
        state: character.state.copyWith(
          conditions: [...character.state.conditions, cond],
        ),
        updatedAt: now,
      );
      final duration = (call.arguments['duration'] as String?)?.trim() ?? '';
      final card = AdventureEventCard(
        id: _nextId('ev'),
        kind: AdventureEventKind.condition,
        title: 'Condição aplicada: ${cond.ptBr}',
        detail: duration.isEmpty ? cond.ptBr : '${cond.ptBr} ($duration)',
        undoable: true,
        characterSnapshotBeforeJson: snapshot,
      );
      return OneShotToolExecutionResult(
        character: updated,
        adventure: adventure,
        eventCard: card,
        toolResponseJson: jsonEncode({'ok': true, 'condition': cond.ptBr}),
      );

    case 'remove_condition':
      final cond = _parseCondition(call.arguments['condition'] as String?);
      if (cond == null || !character.state.conditions.contains(cond)) {
        return OneShotToolExecutionResult(
          character: character,
          adventure: adventure,
          toolResponseJson: jsonEncode({'ok': true, 'removed': false}),
        );
      }
      final snapshot = _deepJsonSnapshot(character);
      final updated = character.copyWith(
        state: character.state.copyWith(
          conditions: character.state.conditions
              .where((c) => c != cond)
              .toList(),
        ),
        updatedAt: now,
      );
      final card = AdventureEventCard(
        id: _nextId('ev'),
        kind: AdventureEventKind.condition,
        title: 'Condição removida: ${cond.ptBr}',
        detail: '${cond.ptBr} encerrada.',
        undoable: true,
        characterSnapshotBeforeJson: snapshot,
      );
      return OneShotToolExecutionResult(
        character: updated,
        adventure: adventure,
        eventCard: card,
        toolResponseJson: jsonEncode({'ok': true, 'removed': cond.ptBr}),
      );

    case 'take_rest':
      final restType = (call.arguments['type'] as String? ?? 'short')
          .toLowerCase();
      final snapshot = _deepJsonSnapshot(character);
      final CharacterDocument updated;
      final String label;
      if (restType == 'long') {
        updated = longRest(character, sheet, now: now);
        label = 'Descanso Longo';
      } else {
        // Spend up to 1 available hit die if wounded so short rests feel helpful.
        final spendMap = <int, int>{};
        if (character.state.hpCurrent < sheet.hpMax.total &&
            sheet.hitDiceByDie.isNotEmpty) {
          for (final e in sheet.hitDiceByDie.entries) {
            final spent = character.state.hitDiceSpent['d${e.key}'] ?? 0;
            if (e.value > spent) {
              spendMap[e.key] = 1;
              break;
            }
          }
        }
        updated = shortRest(
          character,
          sheet,
          content,
          hitDiceToSpendByDie: spendMap,
          roller: roller,
          now: now,
        );
        label = 'Descanso Curto';
      }
      final card = AdventureEventCard(
        id: _nextId('ev'),
        kind: AdventureEventKind.rest,
        title: label,
        detail:
            'PV após descanso: ${updated.state.hpCurrent}/${sheet.hpMax.total}',
        undoable: true,
        characterSnapshotBeforeJson: snapshot,
      );
      return OneShotToolExecutionResult(
        character: updated,
        adventure: adventure,
        eventCard: card,
        toolResponseJson: jsonEncode({
          'ok': true,
          'type': restType,
          'hpCurrent': updated.state.hpCurrent,
          'hpMax': sheet.hpMax.total,
        }),
      );

    case 'award_xp':
      final amount = (call.arguments['amount'] as num?)?.toInt() ?? 0;
      final reason = (call.arguments['reason'] as String?) ?? 'Feito heroico';
      if (amount <= 0) {
        return OneShotToolExecutionResult(
          character: character,
          adventure: adventure,
          toolResponseJson: jsonEncode({
            'ok': false,
            'error': 'XP deve ser positivo.',
          }),
        );
      }
      final snapshot = _deepJsonSnapshot(character);
      final newXp = character.xp + amount;
      final updated = character.copyWith(xp: newXp, updatedAt: now);
      final nextThreshold = xpForNextLevel(sheet.totalLevel);
      final leveledUp = nextThreshold != null && newXp >= nextThreshold;
      final card = AdventureEventCard(
        id: _nextId('ev'),
        kind: AdventureEventKind.xp,
        title: 'XP recebido',
        detail:
            '+$amount XP ($reason) · Total: $newXp XP${leveledUp ? ' · Nível disponível!' : ''}',
        undoable: true,
        characterSnapshotBeforeJson: snapshot,
      );
      return OneShotToolExecutionResult(
        character: updated,
        adventure: adventure,
        eventCard: card,
        toolResponseJson: jsonEncode({
          'ok': true,
          'xpAdded': amount,
          'totalXp': newXp,
          'readyForLevelUp': leveledUp,
        }),
      );

    case 'combat_start':
      final rawEnemies = call.arguments['enemies'];
      final combatants = <CombatantState>[];

      final playerInit = roller.rollDie(20) + sheet.initiative.total;
      combatants.add(
        CombatantState(
          id: 'player',
          name: character.name,
          isPlayer: true,
          initiative: playerInit,
          ac: sheet.armorClass.total,
          hpMax: sheet.hpMax.total,
          hpCurrent: character.state.hpCurrent,
        ),
      );

      final comp = adventure.worldState.companion;
      if (comp != null && comp.hpCurrent > 0) {
        combatants.add(
          CombatantState(
            id: 'companion',
            name: comp.name,
            isPlayer: false,
            isCompanion: true,
            initiative: roller.rollDie(20) + 2,
            ac: comp.ac,
            hpMax: comp.hpMax,
            hpCurrent: comp.hpCurrent,
            attackSummary: '+${comp.attackBonus} (${comp.damageDice})',
          ),
        );
      }

      var enemyIdx = 0;
      if (rawEnemies is List<Object?>) {
        for (final item in rawEnemies) {
          if (item is! Map<String, Object?>) continue;
          final ref = (item['monsterRef'] as String?) ?? '';
          final customName = (item['name'] as String?) ?? '';
          final count = ((item['count'] as num?)?.toInt() ?? 1).clamp(1, 8);
          final srd = findSrdMonster(ref.isNotEmpty ? ref : customName);
          final baseName = customName.isNotEmpty
              ? customName
              : (srd?.namePt ?? (ref.isNotEmpty ? ref : 'Inimigo'));
          final ac = srd?.ac ?? (11 + (sheet.totalLevel ~/ 3)).clamp(10, 17);
          final hp = srd?.hp ?? (8 + sheet.totalLevel * 5);
          final dex = srd?.dexMod ?? 1;
          final atkSummary =
              srd?.attackSummary ??
              'Ataque +${2 + sheet.proficiencyBonus} (1d6+2)';

          for (var c = 0; c < count; c++) {
            enemyIdx++;
            final label = count > 1 ? '$baseName ${c + 1}' : baseName;
            combatants.add(
              CombatantState(
                id: 'enemy_$enemyIdx',
                name: label,
                isPlayer: false,
                monsterRef: srd?.id,
                initiative: roller.rollDie(20) + dex,
                ac: ac,
                hpMax: hp,
                hpCurrent: hp,
                attackSummary: atkSummary,
              ),
            );
          }
        }
      }

      combatants.sort((a, b) => b.initiative.compareTo(a.initiative));
      final combat = CombatState(
        round: 1,
        turnIndex: 0,
        combatants: combatants,
      );
      final updatedAdv = adventure.copyWith(
        worldState: adventure.worldState.copyWith(combat: combat),
        updatedAt: now,
      );
      final orderDesc = combatants
          .map((c) => '${c.name} (${c.initiative})')
          .join(', ');
      final card = AdventureEventCard(
        id: _nextId('ev'),
        kind: AdventureEventKind.combat,
        title: 'Combate iniciado (Rodada 1)',
        detail: 'Iniciativa: $orderDesc',
      );
      return OneShotToolExecutionResult(
        character: character,
        adventure: updatedAdv,
        eventCard: card,
        toolResponseJson: jsonEncode({'ok': true, 'combat': combat.toJson()}),
      );

    case 'combat_next_turn':
      final combat = adventure.worldState.combat;
      if (combat == null || !combat.active || combat.combatants.isEmpty) {
        return OneShotToolExecutionResult(
          character: character,
          adventure: adventure,
          toolResponseJson: jsonEncode({
            'ok': false,
            'error': 'Não há combate ativo.',
          }),
        );
      }
      var nextIdx = combat.turnIndex;
      var nextRound = combat.round;
      for (var step = 0; step < combat.combatants.length; step++) {
        nextIdx++;
        if (nextIdx >= combat.combatants.length) {
          nextIdx = 0;
          nextRound++;
        }
        final candidate = combat.combatants[nextIdx];
        if (!candidate.isDefeated) break;
      }
      final updatedCombat = combat.copyWith(
        round: nextRound,
        turnIndex: nextIdx,
      );
      final updatedAdv = adventure.copyWith(
        worldState: adventure.worldState.copyWith(combat: updatedCombat),
        updatedAt: now,
      );
      final current = updatedCombat.currentCombatant;
      final card = AdventureEventCard(
        id: _nextId('ev'),
        kind: AdventureEventKind.combat,
        title: 'Turno de combate (Rodada $nextRound)',
        detail: 'Agora age: ${current?.name ?? '-'}',
      );
      return OneShotToolExecutionResult(
        character: character,
        adventure: updatedAdv,
        eventCard: card,
        toolResponseJson: jsonEncode({
          'ok': true,
          'round': nextRound,
          'currentCombatant': current?.toJson(),
        }),
      );

    case 'combat_damage_enemy':
      final combat = adventure.worldState.combat;
      if (combat == null || !combat.active) {
        return OneShotToolExecutionResult(
          character: character,
          adventure: adventure,
          toolResponseJson: jsonEncode({
            'ok': false,
            'error': 'Não há combate ativo.',
          }),
        );
      }
      final enemyArg = (call.arguments['enemyId'] as String?) ?? '';
      final amount = (call.arguments['amount'] as num?)?.toInt() ?? 0;
      final norm = normalizeForSearch(enemyArg);
      final idx = combat.combatants.indexWhere(
        (c) =>
            !c.isPlayer &&
            (c.id == enemyArg || normalizeForSearch(c.name).contains(norm)),
      );
      if (idx < 0 || amount <= 0) {
        return OneShotToolExecutionResult(
          character: character,
          adventure: adventure,
          toolResponseJson: jsonEncode({
            'ok': false,
            'error': 'Inimigo "$enemyArg" não encontrado ou dano inválido.',
          }),
        );
      }
      final target = combat.combatants[idx];
      final nextHp = max(0, target.hpCurrent - amount);
      final list = List<CombatantState>.from(combat.combatants);
      list[idx] = target.copyWith(hpCurrent: nextHp);
      final updatedCombat = combat.copyWith(combatants: list);
      final updatedAdv = adventure.copyWith(
        worldState: adventure.worldState.copyWith(combat: updatedCombat),
        updatedAt: now,
      );
      final card = AdventureEventCard(
        id: _nextId('ev'),
        kind: AdventureEventKind.combat,
        title: 'Dano em ${target.name}',
        detail:
            '−$amount PV · $nextHp/${target.hpMax} PV${nextHp == 0 ? ' (Derrotado!)' : ''}',
      );
      return OneShotToolExecutionResult(
        character: character,
        adventure: updatedAdv,
        eventCard: card,
        toolResponseJson: jsonEncode({
          'ok': true,
          'enemy': target.name,
          'hpCurrent': nextHp,
          'defeated': nextHp == 0,
          'allEnemiesDefeated': updatedCombat.allEnemiesDefeated,
        }),
      );

    case 'combat_end':
      final updatedAdv = adventure.copyWith(
        worldState: adventure.worldState.copyWith(clearCombat: true),
        updatedAt: now,
      );
      final card = AdventureEventCard(
        id: _nextId('ev'),
        kind: AdventureEventKind.combat,
        title: 'Combate encerrado',
        detail: 'A tensão cede por ora.',
      );
      return OneShotToolExecutionResult(
        character: character,
        adventure: updatedAdv,
        eventCard: card,
        toolResponseJson: jsonEncode({'ok': true}),
      );

    case 'advance_scene':
      final sceneId = (call.arguments['sceneId'] as String?) ?? '';
      final summary = (call.arguments['summary'] as String?) ?? '';
      final visited = <String>{
        ...adventure.worldState.visitedSceneIds,
        adventure.worldState.currentSceneId,
        if (sceneId.isNotEmpty) sceneId,
      }.toList();
      final updatedAdv = adventure.copyWith(
        worldState: adventure.worldState.copyWith(
          currentSceneId: sceneId.isNotEmpty
              ? sceneId
              : adventure.worldState.currentSceneId,
          visitedSceneIds: visited,
        ),
        updatedAt: now,
      );
      final card = AdventureEventCard(
        id: _nextId('ev'),
        kind: AdventureEventKind.scene,
        title: 'Nova cena',
        detail: summary.isNotEmpty ? summary : 'Cena atual: $sceneId',
      );
      return OneShotToolExecutionResult(
        character: character,
        adventure: updatedAdv,
        eventCard: card,
        toolResponseJson: jsonEncode({'ok': true, 'currentSceneId': sceneId}),
      );

    case 'record_memory':
      final kind = (call.arguments['kind'] as String?) ?? 'fact';
      final title = (call.arguments['title'] as String?) ?? 'Registro';
      final body = (call.arguments['body'] as String?) ?? '';
      final keywords =
          (call.arguments['keywords'] as List<Object?>? ?? const [])
              .whereType<String>()
              .toList();
      final mems = [
        ...adventure.worldState.memories,
        {'kind': kind, 'title': title, 'body': body, 'keywords': keywords},
      ];
      final updatedAdv = adventure.copyWith(
        worldState: adventure.worldState.copyWith(memories: mems),
        updatedAt: now,
      );
      return OneShotToolExecutionResult(
        character: character,
        adventure: updatedAdv,
        toolResponseJson: jsonEncode({'ok': true, 'recorded': title}),
      );

    case 'suggest_actions':
      final options = (call.arguments['options'] as List<Object?>? ?? const [])
          .whereType<String>()
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .take(4)
          .toList();
      return OneShotToolExecutionResult(
        character: character,
        adventure: adventure,
        suggestions: options,
        toolResponseJson: jsonEncode({'ok': true, 'count': options.length}),
      );

    case 'lookup_srd':
    case 'inspect_character':
      final jsonText = executeAdvisorTool(
        call,
        AdvisorContextData(
          content: content,
          character: character,
          computedSheet: sheet,
          unitSystem: unitSystem,
        ),
      );
      return OneShotToolExecutionResult(
        character: character,
        adventure: adventure,
        toolResponseJson: jsonText,
      );

    default:
      return OneShotToolExecutionResult(
        character: character,
        adventure: adventure,
        toolResponseJson: jsonEncode({
          'ok': false,
          'error': 'Ferramenta desconhecida: ${call.name}',
        }),
      );
  }
}

Ability _parseAbility(String? raw) {
  final norm = normalizeForSearch(raw ?? '');
  return switch (norm) {
    'str' || 'for' || 'forca' || 'strength' => Ability.str,
    'dex' || 'des' || 'destreza' || 'dexterity' => Ability.dex,
    'con' || 'constituicao' || 'constitution' => Ability.con,
    'int' || 'inteligencia' || 'intelligence' => Ability.intel,
    'wis' || 'sab' || 'sabedoria' || 'wisdom' => Ability.wis,
    'cha' || 'car' || 'carisma' || 'charisma' => Ability.cha,
    _ => Ability.dex,
  };
}

Skill? _parseSkill(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  final norm = normalizeForSearch(raw);
  for (final s in Skill.values) {
    if (normalizeForSearch(s.name) == norm ||
        normalizeForSearch(s.ptBr) == norm ||
        normalizeForSearch(s.en) == norm) {
      return s;
    }
  }
  return null;
}

DamageType? _parseDamageType(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  final norm = normalizeForSearch(raw);
  for (final d in DamageType.values) {
    if (normalizeForSearch(d.name) == norm ||
        normalizeForSearch(d.ptBr) == norm ||
        normalizeForSearch(d.en) == norm) {
      return d;
    }
  }
  return null;
}

Condition? _parseCondition(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  final norm = normalizeForSearch(raw);
  for (final c in Condition.values) {
    if (normalizeForSearch(c.name) == norm ||
        normalizeForSearch(c.ptBr) == norm ||
        normalizeForSearch(c.en) == norm) {
      return c;
    }
  }
  return null;
}

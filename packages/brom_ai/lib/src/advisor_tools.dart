import 'dart:convert';
import 'dart:math';

import 'package:brom_ai/src/llm_provider.dart';
import 'package:content_model/content_model.dart';
import 'package:dnd_rules/dnd_rules.dart';

/// Read-only snapshot of active content, character, and campaign data exposed to Brom's Advisor tools (`RF-BRM-015`..`017`).
class AdvisorContextData {
  const AdvisorContextData({
    required this.content,
    this.character,
    this.computedSheet,
    this.campaign,
    this.partyCharacters = const [],
    this.recentSessions = const [],
    this.campaignNotes = const [],
    this.unitSystem = UnitSystem.metric,
  });

  final ContentIndex content;
  final CharacterDocument? character;
  final ComputedSheet? computedSheet;
  final CampaignDocument? campaign;
  final List<CharacterDocument> partyCharacters;
  final List<SessionLogDocument> recentSessions;
  final List<CampaignNoteDocument> campaignNotes;
  final UnitSystem unitSystem;
}

/// Read-only deterministic tool definitions for M6A Brom Conselheiro.
const List<LlmToolDefinition> advisorToolDefinitions = [
  LlmToolDefinition(
    name: 'lookup_srd',
    description:
        'Busca offline no SRD 5.1 e pacotes ativos por magias, itens, classes, subclasses, raças ou antecedentes.',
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
          'description': 'Tipo de entrada a buscar.',
        },
        'query': {
          'type': 'string',
          'description':
              'Termo de busca em pt-BR ou inglês (ex.: Bola de Fogo, Mago, Adaga).',
        },
      },
      'required': ['type', 'query'],
    },
  ),
  LlmToolDefinition(
    name: 'inspect_character',
    description:
        'Consulta dados calculados da ficha do personagem ativo (atributos, combate, magias, inventário, progressão).',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'section': {
          'type': 'string',
          'enum': ['overview', 'combat', 'spells', 'inventory', 'progression'],
          'description': 'Seção da ficha a inspecionar.',
        },
      },
      'required': ['section'],
    },
  ),
  LlmToolDefinition(
    name: 'inspect_campaign',
    description:
        'Consulta sinopse da campanha, composição do grupo (incluindo fichas de referência), sessões recentes e registros (PNJs, locais, missões).',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'section': {
          'type': 'string',
          'enum': ['overview', 'party', 'sessions', 'notes'],
          'description': 'Seção da campanha a inspecionar.',
        },
        'query': {
          'type': 'string',
          'description': 'Filtro opcional para notas ou sessões.',
        },
      },
      'required': ['section'],
    },
  ),
  LlmToolDefinition(
    name: 'preview_progression',
    description:
        'Simula sem alterar a ficha uma rota de avanço (1 a 3 níveis) em uma classe: valida pré-requisitos de multiclasse, próximas características, ASI e magias elegíveis.',
    parametersSchema: {
      'type': 'object',
      'properties': {
        'targetClassId': {
          'type': 'string',
          'description':
              'ID ou nome da classe alvo (ex.: srd-5.1:class:wizard ou Mago).',
        },
        'levelsAhead': {
          'type': 'integer',
          'description': 'Quantos níveis simular (1 a 3). Padrão: 1.',
        },
      },
      'required': ['targetClassId'],
    },
  ),
];

/// Executes one read-only tool deterministically and returns compact JSON for the model.
String executeAdvisorTool(LlmToolCall call, AdvisorContextData ctx) {
  final result = switch (call.name) {
    'lookup_srd' => _execLookupSrd(call.arguments, ctx),
    'inspect_character' => _execInspectCharacter(call.arguments, ctx),
    'inspect_campaign' => _execInspectCampaign(call.arguments, ctx),
    'preview_progression' => _execPreviewProgression(call.arguments, ctx),
    _ => <String, Object?>{
      'error':
          'Ferramenta desconhecida ou indisponível no modo Conselheiro: ${call.name}.',
    },
  };
  return jsonEncode(result);
}

Map<String, Object?> _execLookupSrd(
  Map<String, Object?> args,
  AdvisorContextData ctx,
) {
  final type = (args['type'] as String? ?? 'all').toLowerCase();
  final query = normalizeForSearch((args['query'] as String?) ?? '');
  final results = <Map<String, Object?>>[];

  bool matches(LocalizedText name, String id) {
    if (query.isEmpty) return true;
    final pt = normalizeForSearch(name.ptBr ?? '');
    final en = normalizeForSearch(name.en ?? '');
    final normId = normalizeForSearch(id);
    return pt.contains(query) || en.contains(query) || normId.contains(query);
  }

  if (type == 'spell' || type == 'all') {
    for (final s in ctx.content.spells.values) {
      if (!matches(s.name, s.id)) continue;
      results.add({
        'type': 'spell',
        'id': s.id,
        'name': s.name.resolve().text,
        'circle': s.level,
        'school': s.school.ptBr,
        'castingTime': s.castingTime.formatPtBr(),
        'concentration': s.duration.concentration,
        'ritual': s.ritual,
        'classes': s.classes,
        'summary': _clipText(s.description.resolve().text, 240),
      });
      if (results.length >= 8) break;
    }
  }

  if ((type == 'item' || type == 'all') && results.length < 8) {
    for (final item in ctx.content.items.values) {
      if (!matches(item.name, item.id)) continue;
      results.add({
        'type': 'item',
        'id': item.id,
        'name': item.name.resolve().text,
        'category': item.category.ptBr,
        'rarity': item.rarity?.ptBr,
        'requiresAttunement': item.requiresAttunement,
        if (item.weapon != null)
          'weapon':
              '${item.weapon!.damageDice} ${item.weapon!.damageType.ptBr}',
        if (item.armor != null) 'armorBaseAc': item.armor!.baseAc,
        'summary': _clipText(item.description.resolve().text, 200),
      });
      if (results.length >= 8) break;
    }
  }

  if ((type == 'class' || type == 'all') && results.length < 8) {
    for (final cls in ctx.content.classes.values) {
      if (!matches(cls.name, cls.id)) continue;
      results.add({
        'type': 'class',
        'id': cls.id,
        'name': cls.name.resolve().text,
        'hitDie': 'd${cls.hitDie}',
        'primaryAbilities': cls.primaryAbilities
            .map((a) => a.shortPtBr)
            .toList(),
        'subclassLevel': cls.subclassLevel,
        'subclasses': cls.subclasses.map((s) => s.name.resolve().text).toList(),
        'spellcastingAbility': cls.spellcasting?.ability.shortPtBr,
      });
      if (results.length >= 8) break;
    }
  }

  if ((type == 'subclass' || type == 'all') && results.length < 8) {
    for (final sub in ctx.content.subclasses.values) {
      if (!matches(sub.name, sub.id)) continue;
      final parent = ctx.content.classById(sub.classId);
      results.add({
        'type': 'subclass',
        'id': sub.id,
        'name': sub.name.resolve().text,
        'class': parent?.name.resolve().text ?? sub.classId,
        'summary': _clipText(sub.description.resolve().text, 220),
      });
      if (results.length >= 8) break;
    }
  }

  if ((type == 'race' || type == 'all') && results.length < 8) {
    for (final race in ctx.content.races.values) {
      if (!matches(race.name, race.id)) continue;
      results.add({
        'type': 'race',
        'id': race.id,
        'name': race.name.resolve().text,
        'speed': formatDistanceFt(race.speedFt, ctx.unitSystem),
        'bonuses': {
          for (final e in race.abilityBonuses.entries) e.key.shortPtBr: e.value,
        },
        'subraces': race.subraces.map((s) => s.name.resolve().text).toList(),
      });
      if (results.length >= 8) break;
    }
  }

  if ((type == 'background' || type == 'all') && results.length < 8) {
    for (final bg in ctx.content.backgrounds.values) {
      if (!matches(bg.name, bg.id)) continue;
      results.add({
        'type': 'background',
        'id': bg.id,
        'name': bg.name.resolve().text,
        'skills': bg.skillProficiencies.map((s) => s.ptBr).toList(),
        'feature': bg.featureName.resolve().text,
      });
      if (results.length >= 8) break;
    }
  }

  return {
    'query': args['query'] ?? '',
    'count': results.length,
    'results': results,
  };
}

Map<String, Object?> _execInspectCharacter(
  Map<String, Object?> args,
  AdvisorContextData ctx,
) {
  final doc = ctx.character;
  final sheet = ctx.computedSheet;
  if (doc == null || sheet == null) {
    return const {'error': 'Nenhum personagem selecionado nesta consulta.'};
  }
  final section = (args['section'] as String? ?? 'overview').toLowerCase();

  final levelsByClass = <String, int>{};
  for (final l in doc.levels) {
    levelsByClass[l.classRef] = (levelsByClass[l.classRef] ?? 0) + 1;
  }

  switch (section) {
    case 'combat':
      return {
        'name': doc.name,
        'hp':
            '${doc.state.hpCurrent}/${sheet.hpMax.total} (temp ${doc.state.hpTemp})',
        'ac': sheet.armorClass.total,
        'initiative': sheet.initiative.total,
        'speed': formatDistanceFt(sheet.speedFt.total, ctx.unitSystem),
        'attacks': [
          for (final a in sheet.attacks)
            {
              'name': a.name,
              'toHit': a.toHit,
              'damage':
                  '${a.damageDice}${a.damageBonus >= 0 ? '+${a.damageBonus}' : a.damageBonus} ${a.damageType.ptBr}',
            },
        ],
        'resources': [
          for (final r in sheet.resources)
            {
              'name': r.namePtBr,
              'remaining': (r.maxUses - (doc.state.resourcesSpent[r.id] ?? 0))
                  .clamp(0, r.maxUses),
              'max': r.maxUses,
              'shortRest': r.recoverOnShortRest,
            },
        ],
        'conditions': doc.state.conditions.map((c) => c.ptBr).toList(),
        'exhaustion': doc.state.exhaustion,
      };
    case 'spells':
      return {
        'casters': [
          for (final sc in sheet.spellcastingByClass.values)
            {
              'class': sc.classNamePtBr,
              'ability': sc.ability.shortPtBr,
              'dc': sc.spellSaveDc,
              'attackBonus': sc.spellAttackBonus,
              'preparedLimit': sc.preparedLimit,
            },
        ],
        'slotsRemaining': {
          for (final e in sheet.spellSlots.entries)
            '${e.key}o': e.value - (doc.state.slotsSpent[e.key] ?? 0),
        },
        if (sheet.pactSlots > 0)
          'pactSlots':
              '${sheet.pactSlots - doc.state.pactSlotsSpent}/${sheet.pactSlots} (${sheet.pactSlotLevel}o círculo)',
        'knownOrPreparedSpells': [
          for (final s in doc.spells.take(25))
            {
              'name':
                  ctx.content.spellById(s.spellRef)?.name.resolve().text ??
                  s.spellRef,
              'circle': ctx.content.spellById(s.spellRef)?.level,
              'prepared': s.prepared || s.alwaysPrepared,
            },
        ],
      };
    case 'inventory':
      return {
        'carry':
            '${formatWeightLb(sheet.carriedWeightLb, ctx.unitSystem)} / ${formatWeightLb(sheet.carryingCapacityLb, ctx.unitSystem)}',
        'attunement': '${sheet.attunedCount}/${sheet.attunedLimit}',
        'currency':
            '${doc.currency.pp} PL, ${doc.currency.gp} PO, ${doc.currency.ep} PE, ${doc.currency.sp} PP, ${doc.currency.cp} PC',
        'items': [
          for (final item in doc.inventory.take(25))
            {
              'name':
                  ctx.content.itemById(item.itemRef)?.name.resolve().text ??
                  item.itemRef,
              'qty': item.qty,
              'equipped': item.equipped,
              'attuned': item.attuned,
            },
        ],
      };
    case 'progression':
      return {
        'totalLevel': sheet.totalLevel,
        'xp': doc.xp,
        'progressionMode': doc.progressionMode.name,
        'classes': [
          for (final e in levelsByClass.entries)
            {
              'classId': e.key,
              'name':
                  ctx.content.classById(e.key)?.name.resolve().text ?? e.key,
              'level': e.value,
              'subclass': doc.subclasses[e.key] != null
                  ? ctx.content
                        .subclassById(doc.subclasses[e.key]!)
                        ?.name
                        .resolve()
                        .text
                  : null,
            },
        ],
        'activeFeatures': sheet.activeFeatures
            .map((f) => f.name.resolve().text)
            .toList(),
        'pendingIssues': sheet.issues.map((i) => i.messagePtBr).toList(),
      };
    default:
      return {
        'name': doc.name,
        'race':
            ctx.content.raceById(doc.raceRef)?.name.resolve().text ??
            doc.raceRef,
        'totalLevel': sheet.totalLevel,
        'classes': [
          for (final e in levelsByClass.entries)
            '${ctx.content.classById(e.key)?.name.resolve().text ?? e.key} ${e.value}',
        ],
        'abilities': {
          for (final ab in Ability.values)
            ab.shortPtBr:
                '${sheet.abilities[ab]} (${(sheet.abilityModifiers[ab] ?? 0) >= 0 ? '+${sheet.abilityModifiers[ab]}' : sheet.abilityModifiers[ab]})',
        },
        'proficientSkills': [
          for (final sk in Skill.values)
            if (sheet.skills[sk] != null &&
                sheet.skills[sk]!.level != SkillProficiencyLevel.none)
              '${sk.ptBr} +${sheet.skills[sk]!.bonus}',
        ],
        'pendingIssues': sheet.issues.map((i) => i.messagePtBr).toList(),
      };
  }
}

Map<String, Object?> _execInspectCampaign(
  Map<String, Object?> args,
  AdvisorContextData ctx,
) {
  final campaign = ctx.campaign;
  if (campaign == null) {
    return const {'error': 'Nenhuma campanha selecionada nesta consulta.'};
  }
  final section = (args['section'] as String? ?? 'overview').toLowerCase();
  final query = normalizeForSearch((args['query'] as String?) ?? '');

  switch (section) {
    case 'party':
      final partyRows = <Map<String, Object?>>[];
      for (final member in [
        ...ctx.partyCharacters,
        ...campaign.referenceCharacters,
      ]) {
        final memberSheet = computeSheet(member, ctx.content);
        final classCounts = <String, int>{};
        for (final l in member.levels) {
          classCounts[l.classRef] = (classCounts[l.classRef] ?? 0) + 1;
        }
        partyRows.add({
          'name': member.name,
          'isReferenceOnly': campaign.referenceCharacters.any(
            (r) => r.id == member.id,
          ),
          'race':
              ctx.content.raceById(member.raceRef)?.name.resolve().text ??
              member.raceRef,
          'classes': [
            for (final e in classCounts.entries)
              '${ctx.content.classById(e.key)?.name.resolve().text ?? e.key} ${e.value}',
          ],
          'ac': memberSheet.armorClass.total,
          'hp': '${member.state.hpCurrent}/${memberSheet.hpMax.total}',
          'topAbilities': [
            for (final ab in Ability.values)
              if ((memberSheet.abilities[ab] ?? 10) >= 14)
                '${ab.shortPtBr} ${memberSheet.abilities[ab]}',
          ],
        });
      }
      return {'campaign': campaign.name, 'party': partyRows};
    case 'sessions':
      return {
        'campaign': campaign.name,
        'sessions': [
          for (final s in ctx.recentSessions.take(8))
            if (query.isEmpty ||
                normalizeForSearch(s.title).contains(query) ||
                normalizeForSearch(s.summary).contains(query))
              {
                'number': s.number,
                'title': s.title,
                'summary': _clipText(s.summary, 280),
                'xpAwarded': s.xpAwarded,
              },
        ],
      };
    case 'notes':
      return {
        'campaign': campaign.name,
        'notes': [
          for (final n in ctx.campaignNotes.take(15))
            if (query.isEmpty ||
                normalizeForSearch(n.title).contains(query) ||
                normalizeForSearch(n.body).contains(query))
              {
                'kind': n.kind.ptBr,
                'title': n.title,
                if (n.questStatus != null) 'questStatus': n.questStatus!.ptBr,
                'body': _clipText(n.body, 220),
              },
        ],
      };
    default:
      return {
        'name': campaign.name,
        'status': campaign.status.ptBr,
        'gm': campaign.gmIsBrom ? 'Brom' : campaign.gmName,
        'synopsis': campaign.synopsis,
        'sources': campaign.sources,
        'localCharactersCount': campaign.characterIds.length,
        'referenceCharactersCount': campaign.referenceCharacters.length,
        'sessionsCount': ctx.recentSessions.length,
        'notesCount': ctx.campaignNotes.length,
      };
  }
}

Map<String, Object?> _execPreviewProgression(
  Map<String, Object?> args,
  AdvisorContextData ctx,
) {
  final doc = ctx.character;
  final sheet = ctx.computedSheet;
  if (doc == null || sheet == null) {
    return const {
      'error': 'Selecione um personagem para simular rotas de avanço.',
    };
  }

  final rawTarget = (args['targetClassId'] as String? ?? '').trim();
  final targetClass = _resolveClass(rawTarget, ctx.content);
  if (targetClass == null) {
    return {'error': 'Classe "$rawTarget" não encontrada nas fontes ativas.'};
  }

  final currentTotal = sheet.totalLevel;
  final requestedAhead = (args['levelsAhead'] as int?) ?? 1;
  final levelsAhead = min(max(1, requestedAhead), max(1, 20 - currentTotal));
  if (currentTotal >= 20) {
    return {'error': '${doc.name} já está no nível máximo (20).'};
  }

  final currentInTarget = doc.levels
      .where((l) => l.classRef == targetClass.id)
      .length;
  final isMulticlass = currentInTarget == 0 && doc.levels.isNotEmpty;
  final prereqIssues = isMulticlass
      ? canMulticlass(
          doc,
          targetClass,
          ctx.content,
          finalAbilities: sheet.abilities,
        )
      : const <RuleIssue>[];

  final simulatedLevels = [
    ...doc.levels,
    for (var i = 0; i < levelsAhead; i++)
      ClassLevelEntry(classRef: targetClass.id),
  ];
  final simulatedDoc = doc.copyWith(levels: simulatedLevels);
  final simulatedSheet = computeSheet(simulatedDoc, ctx.content);

  final newTargetLevel = currentInTarget + levelsAhead;
  final gainedFeatures = <Map<String, Object?>>[];
  final asiReached = <int>[];
  for (var lvl = currentInTarget + 1; lvl <= newTargetLevel; lvl++) {
    for (final f
        in targetClass.featuresByLevel[lvl] ?? const <FeatureEntry>[]) {
      gainedFeatures.add({
        'classLevel': lvl,
        'name': f.name.resolve().text,
        'summary': _clipText(f.description.resolve().text, 180),
      });
    }
    if (targetClass.asiLevels.contains(lvl)) {
      asiReached.add(lvl);
    }
  }

  final eligibleSpells = targetClass.spellcasting != null
      ? eligibleSpellsForClass(
          doc: simulatedDoc,
          forClass: targetClass,
          content: ctx.content,
        )
      : const <SpellEntry>[];

  final existingRefs = doc.spells.map((s) => s.spellRef).toSet();
  final sampleNewSpells = eligibleSpells
      .where((s) => !existingRefs.contains(s.id))
      .take(10)
      .map((s) => '${s.name.resolve().text} (${s.level}º)')
      .toList();

  return {
    'character': doc.name,
    'targetClass': targetClass.name.resolve().text,
    'targetClassId': targetClass.id,
    'isNewMulticlass': isMulticlass,
    'multiclassEligible': prereqIssues.isEmpty,
    'multiclassIssues': prereqIssues.map((i) => i.messagePtBr).toList(),
    'currentClassLevel': currentInTarget,
    'projectedClassLevel': newTargetLevel,
    'projectedTotalLevel': simulatedSheet.totalLevel,
    'projectedProficiencyBonus': '+${simulatedSheet.proficiencyBonus}',
    'projectedHpMax': simulatedSheet.hpMax.total,
    'unlocksSubclassAtClassLevel': targetClass.subclassLevel,
    'asiLevelsReached': asiReached,
    'gainedFeatures': gainedFeatures,
    'projectedSpellSlots': {
      for (final e in simulatedSheet.spellSlots.entries) '${e.key}o': e.value,
    },
    if (simulatedSheet.pactSlots > 0)
      'projectedPactSlots':
          '${simulatedSheet.pactSlots}x (${simulatedSheet.pactSlotLevel}o)',
    if (sampleNewSpells.isNotEmpty)
      'sampleNewlyEligibleSpells': sampleNewSpells,
  };
}

ClassEntry? _resolveClass(String raw, ContentIndex content) {
  final exact = content.classById(raw);
  if (exact != null) return exact;
  final norm = normalizeForSearch(raw);
  for (final cls in content.classes.values) {
    if (normalizeForSearch(cls.id) == norm ||
        normalizeForSearch(cls.name.resolve().text) == norm ||
        normalizeForSearch(cls.name.en ?? '') == norm) {
      return cls;
    }
  }
  for (final cls in content.classes.values) {
    if (normalizeForSearch(cls.name.resolve().text).contains(norm) ||
        normalizeForSearch(cls.name.en ?? '').contains(norm)) {
      return cls;
    }
  }
  return null;
}

String _clipText(String text, int maxLen) {
  final clean = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (clean.length <= maxLen) return clean;
  return '${clean.substring(0, maxLen - 1)}…';
}

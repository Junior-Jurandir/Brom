import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:brom_ai/brom_ai.dart';
import 'package:content_model/content_model.dart';
import 'package:dnd_rules/dnd_rules.dart';
import 'package:test/test.dart';

ContentIndex _loadSrdIndex() {
  final root = Directory.current.path.endsWith('brom_ai')
      ? Directory.current.parent.parent.path
      : Directory.current.path;
  final dir =
      '$root${Platform.pathSeparator}assets${Platform.pathSeparator}content${Platform.pathSeparator}srd-5.1';

  List<Map<String, dynamic>> readList(String file) =>
      (jsonDecode(File('$dir${Platform.pathSeparator}$file').readAsStringSync())
              as List<Object?>)
          .cast<Map<String, dynamic>>();

  return ContentIndex(
    races: readList('races.json').map(RaceEntry.fromJson),
    classes: readList('classes.json').map(ClassEntry.fromJson),
    backgrounds: readList('backgrounds.json').map(BackgroundEntry.fromJson),
    spells: readList('spells.json').map(SpellEntry.fromJson),
    items: readList('items.json').map(ItemEntry.fromJson),
  );
}

CharacterDocument _sampleWizard({int hpCurrent = 8, int slotsSpent1 = 0}) {
  final now = DateTime.utc(2026, 12, 6, 22);
  return CharacterDocument(
    id: 'elara-oneshot',
    name: 'Elara',
    raceRef: 'srd-5.1:race:elf',
    subraceRef: 'srd-5.1:subrace:high-elf',
    backgroundRef: 'srd-5.1:background:acolyte',
    baseAbilities: const {
      Ability.str: 8,
      Ability.dex: 14,
      Ability.con: 14, // 6 + 2 = 8 HP max at lvl 1
      Ability.intel: 15,
      Ability.wis: 12,
      Ability.cha: 10,
    },
    levels: const [ClassLevelEntry(classRef: 'srd-5.1:class:wizard')],
    state: CharacterState(
      hpCurrent: hpCurrent,
      slotsSpent: {if (slotsSpent1 > 0) 1: slotsSpent1},
    ),
    createdAt: now,
    updatedAt: now,
  );
}

AdventureDocument _sampleAdventure({bool showDc = true}) {
  final now = DateTime.utc(2026, 12, 6, 22);
  return AdventureDocument(
    id: 'adv-test-1',
    title: 'A Cripta do Lamento',
    characterId: 'elara-oneshot',
    sessionZero: SessionZeroConfig(
      tone: AdventureTone.heroic,
      duration: AdventureDuration.short,
      lines: const ['tortura'],
      veils: const ['sangue explícito'],
      showDc: showDc,
      includeCompanion: true,
    ),
    blueprint: const AdventureBlueprint(
      title: 'A Cripta do Lamento',
      premise: 'Sinos antigos dobram sob o cemitério.',
      openingHook: 'A porta da cripta está entreaberta sob a chuva.',
      scenes: [
        BlueprintScene(
          id: 'scene_1',
          title: 'Adro da Cripta',
          kind: 'exploration',
          summary: 'Escadaria úmida com armadilha de dardos.',
        ),
        BlueprintScene(
          id: 'scene_2',
          title: 'Câmara dos Ossos',
          kind: 'combat',
          summary: 'Dois esqueletos guardam o altar.',
          encounterMonsters: ['Esqueleto'],
        ),
      ],
    ),
    worldState: AdventureWorldState(
      currentSceneId: 'scene_1',
      visitedSceneIds: const ['scene_1'],
      companion: buildCompanionPreset(1),
    ),
    providerId: LlmProviderId.groq,
    modelId: 'fake-model-v1',
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  late ContentIndex srd;

  setUpAll(() {
    srd = _loadSrdIndex();
  });

  group('BromOneShotOrchestrator & Tools (M6B)', () {
    test(
      'full loop: request_player_check -> submitRollOutcome -> apply_damage -> undo restores HP',
      () async {
        final provider = FakeLlmProvider(
          supportsNativeTools: true,
          scriptedToolCalls: const [
            [
              LlmToolCall(
                id: 'call_check',
                name: 'request_player_check',
                arguments: {
                  'ability': 'dex',
                  'skill': 'acrobatics',
                  'dc': 15,
                  'reason': 'Desviar da armadilha de dardos',
                },
              ),
            ],
            [
              LlmToolCall(
                id: 'call_dmg',
                name: 'apply_damage',
                arguments: {
                  'amount': 4,
                  'damageType': 'piercing',
                  'source': 'Armadilha de dardos',
                },
              ),
            ],
            [],
          ],
          scriptedResponses: const [
            'Um estalo seco ecoa sob seus pés...',
            'Aplicando consequência...',
            'Um dardo raspa seu ombro (−4 PV). O que você faz?',
          ],
        );

        final orchestrator = BromOneShotOrchestrator(
          provider: provider,
          diceRoller: DiceRoller(Random(42)),
        );

        var character = _sampleWizard();
        var adventure = _sampleAdventure();

        final turnEvents = await orchestrator
            .runPlayerTurn(
              apiKey: 'gsk-fake',
              model: 'fake-model-v1',
              useNativeTools: true,
              adventure: adventure,
              character: character,
              content: srd,
              playerMessage: 'Avanço pelo corredor.',
            )
            .toList();

        final rollReqEvent = turnEvents
            .whereType<OneShotRollRequested>()
            .single;
        expect(rollReqEvent.request.dc, 15);
        expect(rollReqEvent.request.skill, Skill.acrobatics);
        adventure = rollReqEvent.adventure;
        expect(adventure.worldState.pendingRoll, isNotNull);

        // Submit physical die 8 + 3 = 11 -> failure vs CD 15
        final outcomeEvents = await orchestrator
            .submitRollOutcome(
              apiKey: 'gsk-fake',
              model: 'fake-model-v1',
              useNativeTools: true,
              adventure: adventure,
              character: character,
              content: srd,
              pendingRoll: rollReqEvent.request,
              naturalRoll: 8,
              modifier: 3,
              isPhysicalDie: true,
            )
            .toList();

        final done = outcomeEvents.whereType<OneShotTurnDone>().single;
        character = done.character;
        adventure = done.adventure;
        expect(character.state.hpCurrent, 4);
        expect(adventure.worldState.pendingRoll, isNull);

        final rollCard = outcomeEvents
            .whereType<OneShotEventEmitted>()
            .map((e) => e.event)
            .firstWhere((e) => e.kind == AdventureEventKind.roll);
        expect(rollCard.detail, contains('Dado físico'));
        expect(rollCard.detail, contains('CD 15'));
        expect(rollCard.detail, contains('Falha'));

        final damageCard = done.events.firstWhere(
          (e) => e.kind == AdventureEventKind.damage,
        );
        expect(damageCard.undoable, isTrue);
        expect(damageCard.characterSnapshotBeforeJson, isNotNull);

        // Undo restores exact character HP (8/8).
        final restored = CharacterDocument.fromJson(
          damageCard.characterSnapshotBeforeJson!,
        );
        expect(restored.state.hpCurrent, 8);
      },
    );

    test(
      'guardrails: spend_spell_slot rejects when empty & apply_damage flags sanity warning (> 2x hpMax)',
      () {
        final now = DateTime.utc(2026, 12, 6);
        final wizardNoSlots = _sampleWizard(slotsSpent1: 2);
        final adv = _sampleAdventure();

        final slotRes = executeOneShotTool(
          const LlmToolCall(
            id: 'c1',
            name: 'spend_spell_slot',
            arguments: {'level': 1, 'spellName': 'Mísseis Mágicos'},
          ),
          character: wizardNoSlots,
          content: srd,
          adventure: adv,
          roller: DiceRoller(Random(1)),
          now: now,
        );
        expect(slotRes.eventCard, isNull);
        expect(slotRes.toolResponseJson, contains('Sem espaços disponíveis'));

        final bigDmg = executeOneShotTool(
          const LlmToolCall(
            id: 'c2',
            name: 'apply_damage',
            arguments: {'amount': 20, 'source': 'Desabamento'},
          ),
          character: wizardNoSlots,
          content: srd,
          adventure: adv,
          roller: DiceRoller(Random(1)),
          now: now,
        );
        expect(bigDmg.character.state.hpCurrent, 0);
        expect(bigDmg.eventCard?.kind, AdventureEventKind.warning);
        expect(bigDmg.eventCard?.detail, contains('Alerta de sanidade'));
      },
    );

    test(
      'combat lifecycle: combat_start -> combat_damage_enemy -> combat_next_turn -> combat_end',
      () {
        final now = DateTime.utc(2026, 12, 6);
        var charDoc = _sampleWizard();
        var adv = _sampleAdventure();
        final roller = DiceRoller(Random(7));

        final started = executeOneShotTool(
          const LlmToolCall(
            id: 'cb1',
            name: 'combat_start',
            arguments: {
              'enemies': [
                {'monsterRef': 'srd-5.1:monster:goblin', 'count': 2},
              ],
            },
          ),
          character: charDoc,
          content: srd,
          adventure: adv,
          roller: roller,
          now: now,
        );
        adv = started.adventure;
        final combat = adv.worldState.combat!;
        expect(combat.active, isTrue);
        // Player + Companion + 2 Goblins = 4 combatants
        expect(combat.combatants.length, 4);

        final goblin1 = combat.combatants.firstWhere(
          (c) => !c.isPlayer && !c.isCompanion,
        );
        final damaged = executeOneShotTool(
          LlmToolCall(
            id: 'cb2',
            name: 'combat_damage_enemy',
            arguments: {'enemyId': goblin1.id, 'amount': 20},
          ),
          character: charDoc,
          content: srd,
          adventure: adv,
          roller: roller,
          now: now,
        );
        adv = damaged.adventure;
        final defeatedGoblin = adv.worldState.combat!.combatants.firstWhere(
          (c) => c.id == goblin1.id,
        );
        expect(defeatedGoblin.hpCurrent, 0);
        expect(defeatedGoblin.isDefeated, isTrue);

        final nextTurn = executeOneShotTool(
          const LlmToolCall(id: 'cb3', name: 'combat_next_turn', arguments: {}),
          character: charDoc,
          content: srd,
          adventure: adv,
          roller: roller,
          now: now,
        );
        adv = nextTurn.adventure;
        expect(adv.worldState.combat?.currentCombatant?.id, isNot(goblin1.id));

        final ended = executeOneShotTool(
          const LlmToolCall(id: 'cb4', name: 'combat_end', arguments: {}),
          character: charDoc,
          content: srd,
          adventure: adv,
          roller: roller,
          now: now,
        );
        expect(ended.adventure.worldState.combat, isNull);
      },
    );

    test(
      'X-Card records avoided topic, emits event, and redirects scene cleanly',
      () async {
        final provider = FakeLlmProvider(
          supportsNativeTools: false,
          scriptedResponses: const [
            '{"narration":"Mudamos imediatamente de rumo: a luz da manhã banha uma clareira tranquila. O que você faz?","actions":[],"suggestions":["Explorar a clareira"]}',
          ],
        );
        final orchestrator = BromOneShotOrchestrator(provider: provider);
        final events = await orchestrator
            .triggerXCard(
              apiKey: 'gsk-fake',
              model: 'fake-model-v1',
              useNativeTools: false,
              adventure: _sampleAdventure(),
              character: _sampleWizard(),
              content: srd,
              topic: 'aranhas',
            )
            .toList();

        final done = events.whereType<OneShotTurnDone>().single;
        expect(done.adventure.worldState.xCardTopics, contains('aranhas'));
        expect(
          events.whereType<OneShotEventEmitted>().any(
            (e) => e.event.kind == AdventureEventKind.xCard,
          ),
          isTrue,
        );
        expect(done.narration, contains('clareira'));
      },
    );

    test(
      'Dual JSON fallback repairs malformed JSON in 1 attempt and falls back cleanly on double failure',
      () async {
        final repairProvider = FakeLlmProvider(
          supportsNativeTools: false,
          scriptedResponses: const ['{ "narration": quebrado'],
          scriptedJsonResponses: const [
            '{"narration":"Texto reparado com sucesso.","actions":[{"tool":"award_xp","args":{"amount":50,"reason":"Enigma"}}],"suggestions":["Seguir adiante"]}',
          ],
        );

        final orch1 = BromOneShotOrchestrator(provider: repairProvider);
        final res1 = await orch1
            .runPlayerTurn(
              apiKey: 'gsk-fake',
              model: 'fake-model-v1',
              useNativeTools: false,
              adventure: _sampleAdventure(),
              character: _sampleWizard(),
              content: srd,
              playerMessage: 'Decifro o enigma.',
            )
            .toList();

        final done1 = res1.whereType<OneShotTurnDone>().single;
        expect(done1.narration, 'Texto reparado com sucesso.');
        expect(done1.character.xp, 50);

        final brokenProvider = FakeLlmProvider(
          supportsNativeTools: false,
          scriptedResponses: const ['```json\n{"narration": INVALID\n```'],
          scriptedJsonResponses: const ['{"narration": ALSO_BROKEN'],
        );
        final orch2 = BromOneShotOrchestrator(provider: brokenProvider);
        final res2 = await orch2
            .runPlayerTurn(
              apiKey: 'gsk-fake',
              model: 'fake-model-v1',
              useNativeTools: false,
              adventure: _sampleAdventure(),
              character: _sampleWizard(),
              content: srd,
              playerMessage: 'Olho ao redor.',
            )
            .toList();

        final done2 = res2.whereType<OneShotTurnDone>().single;
        expect(done2.narration, contains('INVALID'));
        expect(done2.events, isEmpty);
      },
    );

    test(
      'ContextBuilder respects maxInputTokens budget even with 40 long turns',
      () {
        final now = DateTime.utc(2026, 12, 6);
        final longTurns = List<AdventureTurn>.generate(40, (i) {
          return AdventureTurn(
            id: 't_$i',
            index: i,
            role: i.isEven ? 'player' : 'brom',
            content:
                'Turno $i: ${'Texto longo de exploração na masmorra. ' * 25}',
            createdAt: now,
          );
        });
        final adv = _sampleAdventure().copyWith(turns: longTurns);
        final charDoc = _sampleWizard();
        final sheet = computeSheet(charDoc, srd);
        const builder = OneShotContextBuilder(maxInputTokens: 7000);

        final messages = builder.buildMessages(
          adventure: adv,
          character: charDoc,
          sheet: sheet,
          content: srd,
          useNativeTools: true,
        );
        final totalTokens = messages.fold<int>(
          0,
          (sum, m) => sum + estimateTokenCount(m.content),
        );
        expect(totalTokens, lessThanOrEqualTo(7000));
        expect(messages.length, lessThan(42));
      },
    );

    test(
      'generateBlueprint parses valid JSON and falls back cleanly when invalid, plus Markdown export',
      () async {
        final goodProvider = FakeLlmProvider(
          scriptedJsonResponses: const [
            '''```json
            {
              "title": "Sombras na Ponte de Pedra",
              "premise": "Goblins cobram pedágio à noite.",
              "openingHook": "Tochas tremeluzem sob a ponte.",
              "scenes": [
                {"id": "scene_1", "title": "A Ponte", "kind": "social", "summary": "Negociar ou investigar.", "clues": ["Rastros"], "encounterMonsters": ["Goblin"], "rewards": []}
              ],
              "npcs": [{"name": "Bram", "role": "Mercador", "motivation": "Passar em segurança"}],
              "finalRewardSummary": "20 po"
            }
            ```''',
          ],
        );
        final orch = BromOneShotOrchestrator(provider: goodProvider);
        final charDoc = _sampleWizard();
        final generated = await orch.generateBlueprint(
          apiKey: 'gsk-fake',
          model: 'fake-model-v1',
          character: charDoc,
          content: srd,
          sessionZero: _sampleAdventure().sessionZero,
        );
        expect(generated.blueprint.title, 'Sombras na Ponte de Pedra');
        expect(generated.blueprint.scenes.length, 1);

        final badProvider = FakeLlmProvider(
          scriptedJsonResponses: const ['não é json', 'ainda não'],
        );
        final fallback = await BromOneShotOrchestrator(provider: badProvider)
            .generateBlueprint(
              apiKey: 'gsk-fake',
              model: 'fake-model-v1',
              character: charDoc,
              content: srd,
              sessionZero: _sampleAdventure().sessionZero,
            );
        expect(fallback.blueprint.scenes.length, 3);

        final adv = _sampleAdventure(showDc: false).copyWith(
          status: AdventureStatus.completed,
          closingSummary: 'Vitória rápida na cripta.',
          turns: [
            AdventureTurn(
              id: 't1',
              index: 0,
              role: 'brom',
              content: 'Você entra na cripta.',
              createdAt: DateTime.utc(2026, 12, 6),
            ),
          ],
        );
        final md = exportAdventureToMarkdown(adv, characterName: 'Elara');
        expect(md, contains('# A Cripta do Lamento'));
        expect(md, contains('**Personagem:** Elara'));
        expect(md, contains('Vitória rápida na cripta.'));
        expect(md, contains('Você entra na cripta.'));
      },
    );
  });
}

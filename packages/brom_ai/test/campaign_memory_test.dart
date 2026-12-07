import 'dart:convert';
import 'dart:io';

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

CharacterDocument _sampleWizard() {
  final now = DateTime.utc(2026, 12, 6, 23);
  return CharacterDocument(
    id: 'elara-camp',
    name: 'Elara',
    raceRef: 'srd-5.1:race:elf',
    subraceRef: 'srd-5.1:subrace:high-elf',
    backgroundRef: 'srd-5.1:background:acolyte',
    baseAbilities: const {
      Ability.str: 8,
      Ability.dex: 14,
      Ability.con: 14,
      Ability.intel: 15,
      Ability.wis: 12,
      Ability.cha: 10,
    },
    levels: const [ClassLevelEntry(classRef: 'srd-5.1:class:wizard')],
    state: const CharacterState(hpCurrent: 8),
    createdAt: now,
    updatedAt: now,
  );
}

AdventureDocument _sampleCampaignAdventure() {
  final now = DateTime.utc(2026, 12, 6, 23);
  return AdventureDocument(
    id: 'adv-camp-1',
    mode: 'campaign',
    campaignId: 'camp-1',
    sessionNumber: 1,
    sessionActive: true,
    title: 'Crônicas do Vale Cinzento',
    characterId: 'elara-camp',
    sessionZero: const SessionZeroConfig(
      tone: AdventureTone.heroic,
      duration: AdventureDuration.medium,
    ),
    blueprint: const AdventureBlueprint(
      title: 'Crônicas do Vale Cinzento',
      premise: 'Um selo antigo está se abrindo nas colinas.',
      openingHook: 'A estalagem amanhece cercada de cinzas.',
      scenes: [
        BlueprintScene(
          id: 'scene_1',
          title: 'Estalagem da Ponte',
          kind: 'social',
          summary: 'Falar com Mestre Corvin sobre a torre.',
        ),
      ],
    ),
    worldState: const AdventureWorldState(
      currentSceneId: 'scene_1',
      visitedSceneIds: ['scene_1'],
    ),
    turns: [
      AdventureTurn(
        id: 't1',
        index: 0,
        role: 'brom',
        content: 'Mestre Corvin entrega uma chave enferrujada a você.',
        createdAt: now,
      ),
      AdventureTurn(
        id: 't2',
        index: 1,
        role: 'player',
        content: 'Pergunto sobre o brasão da torre norte.',
        createdAt: now,
      ),
    ],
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

  group('M7 Long-Term Memory & Campaign Lifecycle', () {
    test(
      'MemoryManager extracts normalized terms, ranks keywords + recency + user edits, and caps tokens',
      () {
        final terms = MemoryManager.extractQueryTerms(
          'Vou conversar com Corvin sobre a Torre Cinzenta e a chave!',
        );
        expect(terms, containsAll(['corvin', 'torre', 'cinzenta', 'chave']));
        expect(terms, isNot(contains('com')));
        expect(terms, isNot(contains('sobre')));

        final now = DateTime.utc(2026, 12, 6, 23);
        final entries = [
          MemoryEntry(
            id: 'm1',
            scopeId: 'camp-1',
            kind: MemoryEntryKind.location,
            title: 'Mercado da Costa',
            body: 'Barracas de peixe e especiarias.',
            keywords: const ['mercado', 'peixe'],
            sessionIndex: 1,
            updatedAt: now,
          ),
          MemoryEntry(
            id: 'm2',
            scopeId: 'camp-1',
            kind: MemoryEntryKind.npc,
            title: 'Mestre Corvin',
            body: 'Guardião aposentado que esconde a chave da torre norte.',
            keywords: const ['corvin', 'torre', 'chave'],
            sessionIndex: 2,
            editedByUser: true,
            updatedAt: now,
          ),
          MemoryEntry(
            id: 'm3',
            scopeId: 'camp-1',
            kind: MemoryEntryKind.fact,
            title: 'Boatos antigos',
            body: 'Alguém mencionou uma torre distante há anos.',
            keywords: const ['torre'],
            sessionIndex: 1,
            updatedAt: now,
          ),
        ];

        final selected = MemoryManager.selectRelevant(
          entries,
          queryText: 'Falo com Corvin sobre a chave da torre',
          currentSessionIndex: 2,
          topK: 2,
          maxTokens: 200,
        );
        expect(selected.first.id, 'm2');
        expect(selected.length, lessThanOrEqualTo(2));

        final formatted = MemoryManager.formatMemoryBlock(selected);
        expect(formatted, contains('Mestre Corvin'));
        expect(estimateTokenCount(formatted), lessThanOrEqualTo(200));
      },
    );

    test(
      'ContextBuilder injects top-K relevant long-term memories into Block 5 within token budget',
      () {
        final now = DateTime.utc(2026, 12, 6, 23);
        final charDoc = _sampleWizard();
        final sheet = computeSheet(charDoc, srd);
        final adv = _sampleCampaignAdventure();
        final memories = [
          MemoryEntry(
            id: 'm_key',
            scopeId: 'camp-1',
            kind: MemoryEntryKind.npc,
            title: 'Mestre Corvin',
            body: 'Entregou a chave rúnica para abrir o selo norte.',
            keywords: const ['corvin', 'chave', 'torre'],
            sessionIndex: 1,
            editedByUser: true,
            updatedAt: now,
          ),
          for (var i = 0; i < 15; i++)
            MemoryEntry(
              id: 'm_noise_$i',
              scopeId: 'camp-1',
              kind: MemoryEntryKind.fact,
              title: 'Detalhe menor $i',
              body:
                  'Texto genérico sem relação direta com a pergunta atual. ' *
                  8,
              keywords: const ['mercado'],
              sessionIndex: 1,
              updatedAt: now,
            ),
        ];

        const builder = OneShotContextBuilder(maxInputTokens: 7000);
        final msgs = builder.buildMessages(
          adventure: adv,
          character: charDoc,
          sheet: sheet,
          content: srd,
          useNativeTools: true,
          longTermMemories: memories,
          latestQueryText: 'Uso a chave de Corvin na torre',
        );

        expect(msgs.first.content, contains('Bloco 5 · Memória Relevante'));
        expect(msgs.first.content, contains('Mestre Corvin'));
        final totalTokens = msgs.fold<int>(
          0,
          (sum, m) => sum + estimateTokenCount(m.content),
        );
        expect(totalTokens, lessThanOrEqualTo(7000));
      },
    );

    test(
      'endCampaignSession extracts chronicle & memories (with fallback) and startNextCampaignSession increments sessionNumber',
      () async {
        final goodJson = jsonEncode({
          'sessionTitle': 'A Chave da Torre',
          'chronicle':
              'Elara recebeu uma chave enferrujada de Mestre Corvin e descobriu pistas sobre o selo norte.',
          'memories': [
            {
              'kind': 'npc',
              'title': 'Mestre Corvin',
              'body': 'Aliado na Estalagem da Ponte.',
              'keywords': ['corvin', 'estalagem'],
            },
            {
              'kind': 'quest',
              'title': 'Investigar a Torre Norte',
              'body': 'Usar a chave enferrujada no portal selado.',
              'keywords': ['torre', 'chave'],
            },
          ],
        });

        final provider = FakeLlmProvider(
          scriptedJsonResponses: [
            goodJson,
            'não é json válido',
            'ainda inválido',
          ],
          scriptedResponses: const [
            'Anteriormente na campanha, Corvin entregou a chave. A neblina envolve a Torre Norte. O que você faz?',
          ],
        );
        final orchestrator = BromOneShotOrchestrator(provider: provider);
        final charDoc = _sampleWizard();
        final adv = _sampleCampaignAdventure();

        final ended = await orchestrator.endCampaignSession(
          apiKey: 'gsk-fake',
          model: 'fake-model-v1',
          adventure: adv,
          character: charDoc,
          content: srd,
        );

        expect(ended.adventure.sessionActive, isFalse);
        expect(ended.sessionNumber, 1);
        expect(ended.sessionTitle, 'A Chave da Torre');
        expect(ended.chronicleSummary, contains('chave enferrujada'));
        expect(ended.extractedMemories.length, 3);
        expect(ended.extractedMemories.first.kind, MemoryEntryKind.chronicle);

        // Start Session 2 with user-edited memory injected
        final editedCorvin = ended.extractedMemories[1].copyWith(
          body: 'Mestre Corvin é na verdade irmão da baronesa.',
          editedByUser: true,
        );

        final nextEvents = await orchestrator
            .startNextCampaignSession(
              apiKey: 'gsk-fake',
              model: 'fake-model-v1',
              useNativeTools: false,
              adventure: ended.adventure,
              character: charDoc,
              content: srd,
              longTermMemories: [editedCorvin],
            )
            .toList();

        final done = nextEvents.whereType<OneShotTurnDone>().single;
        expect(done.adventure.sessionNumber, 2);
        expect(done.adventure.sessionActive, isTrue);
        expect(done.adventure.turns.length, 1);
        expect(
          provider.recordedRequests.last.messages.first.content,
          contains('irmão da baronesa'),
        );

        // Malformed JSON fallback produces deterministic chronicle
        final fallbackEnd = await orchestrator.endCampaignSession(
          apiKey: 'gsk-fake',
          model: 'fake-model-v1',
          adventure: adv,
          character: charDoc,
          content: srd,
        );
        expect(fallbackEnd.chronicleSummary, contains('Mestre Corvin'));
        expect(fallbackEnd.extractedMemories, isNotEmpty);
      },
    );
  });
}

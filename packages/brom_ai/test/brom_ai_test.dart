import 'dart:convert';
import 'dart:io';

import 'package:brom_ai/brom_ai.dart';
import 'package:content_model/content_model.dart';
import 'package:dnd_rules/dnd_rules.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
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

void main() {
  late ContentIndex srd;

  setUpAll(() {
    srd = _loadSrdIndex();
  });

  group('FakeLlmProvider', () {
    test('streams deltas deterministically and completes', () async {
      final provider = FakeLlmProvider(
        scriptedResponses: ['A porta range devagar. O que você faz?'],
        chunkSize: 10,
      );

      final events = await provider
          .streamTurn(
            const LlmRequest(
              apiKey: 'test-key',
              model: 'fake-model-v1',
              messages: [
                LlmMessage(role: LlmRole.user, content: 'Abro a porta.'),
              ],
            ),
          )
          .toList();

      final deltas = events
          .whereType<LlmTextDelta>()
          .map((e) => e.delta)
          .join();
      final completed = events.whereType<LlmTurnCompleted>().single;
      expect(deltas, 'A porta range devagar. O que você faz?');
      expect(completed.fullText, deltas);
    });

    test('emits invalidKey error when apiKey is empty', () async {
      final provider = FakeLlmProvider();
      final events = await provider
          .streamTurn(
            const LlmRequest(apiKey: '', model: 'fake-model-v1', messages: []),
          )
          .toList();

      expect(events.single, isA<LlmStreamError>());
      final error = events.single as LlmStreamError;
      expect(error.failure.kind, LlmFailureKind.invalidKey);
    });
  });

  group('HTTP SSE Providers (Groq / Hugging Face / Anthropic)', () {
    test(
      'OpenAiCompatibleProvider parses SSE text, tool_calls, and retries 429',
      () async {
        var attempts = 0;
        final client = MockClient.streaming((request, bodyStream) async {
          attempts++;
          expect(request.headers['Authorization'], 'Bearer gsk-test');
          if (attempts == 1) {
            return http.StreamedResponse(
              Stream.value(utf8.encode('{"error":"rate limit"}')),
              429,
            );
          }
          const sse = [
            'data: {"choices":[{"delta":{"content":"Olá "}}]}\n\n',
            'data: {"choices":[{"delta":{"content":"aventureiro!"}}]}\n\n',
            'data: {"choices":[{"delta":{"tool_calls":[{"index":0,"id":"call_1","function":{"name":"lookup_srd","arguments":"{\\"type\\":\\"spell\\","}}]}}]}\n\n',
            'data: {"choices":[{"delta":{"tool_calls":[{"index":0,"function":{"arguments":"\\"query\\":\\"Bola de Fogo\\"}"}}]}}]}\n\n',
            'data: {"usage":{"prompt_tokens":120,"completion_tokens":35}}\n\n',
            'data: [DONE]\n\n',
          ];
          return http.StreamedResponse(
            Stream.fromIterable(sse.map(utf8.encode)),
            200,
          );
        });

        final provider = OpenAiCompatibleProvider(
          id: LlmProviderId.groq,
          client: client,
          retryDelays: const [Duration.zero],
        );

        final events = await provider
            .streamTurn(
              const LlmRequest(
                apiKey: 'gsk-test',
                model: 'openai/gpt-oss-120b',
                messages: [LlmMessage(role: LlmRole.user, content: 'Oi')],
                tools: advisorToolDefinitions,
                useNativeTools: true,
              ),
            )
            .toList();

        expect(attempts, 2);
        final done = events.whereType<LlmTurnCompleted>().single;
        expect(done.fullText, 'Olá aventureiro!');
        expect(done.estimatedInputTokens, 120);
        expect(done.estimatedOutputTokens, 35);
        expect(done.toolCalls.single.name, 'lookup_srd');
        expect(done.toolCalls.single.arguments['query'], 'Bola de Fogo');
      },
    );

    test(
      'OpenAiCompatibleProvider maps 401 to invalidKey without leaking key',
      () async {
        final client = MockClient.streaming(
          (_, _) async => http.StreamedResponse(
            Stream.value(utf8.encode('Unauthorized')),
            401,
          ),
        );
        final provider = OpenAiCompatibleProvider(
          id: LlmProviderId.huggingface,
          client: client,
          retryDelays: const [],
        );
        final events = await provider
            .streamTurn(
              const LlmRequest(
                apiKey: 'hf-secret-12345',
                model: 'Qwen/Qwen2.5-72B-Instruct',
                messages: [LlmMessage(role: LlmRole.user, content: 'Oi')],
              ),
            )
            .toList();
        final err = events.whereType<LlmStreamError>().single;
        expect(err.failure.kind, LlmFailureKind.invalidKey);
        expect(err.failure.message, isNot(contains('hf-secret-12345')));
      },
    );

    test('AnthropicProvider sends CORS header and parses SSE text + tool_use', () async {
      final client = MockClient.streaming((request, _) async {
        expect(request.headers['x-api-key'], 'sk-ant-test');
        expect(
          request.headers['anthropic-dangerous-direct-browser-access'],
          'true',
        );
        const sse = [
          'event: message_start\ndata: {"type":"message_start","message":{"usage":{"input_tokens":88}}}\n\n',
          'event: content_block_start\ndata: {"type":"content_block_start","index":0,"content_block":{"type":"text","text":""}}\n\n',
          'event: content_block_delta\ndata: {"type":"content_block_delta","index":0,"delta":{"type":"text_delta","text":"Vejamos sua ficha."}}\n\n',
          'event: content_block_start\ndata: {"type":"content_block_start","index":1,"content_block":{"type":"tool_use","id":"toolu_1","name":"inspect_character","input":{}}}\n\n',
          'event: content_block_delta\ndata: {"type":"content_block_delta","index":1,"delta":{"type":"input_json_delta","partial_json":"{\\"section\\":\\"combat\\"}"}}\n\n',
          'event: message_delta\ndata: {"type":"message_delta","usage":{"output_tokens":22}}\n\n',
        ];
        return http.StreamedResponse(
          Stream.fromIterable(sse.map(utf8.encode)),
          200,
        );
      });

      final provider = AnthropicProvider(client: client, retryDelays: const []);
      final events = await provider
          .streamTurn(
            const LlmRequest(
              apiKey: 'sk-ant-test',
              model: 'claude-haiku-4-5-20251001',
              messages: [LlmMessage(role: LlmRole.user, content: 'Analise')],
              tools: advisorToolDefinitions,
              useNativeTools: true,
            ),
          )
          .toList();

      final done = events.whereType<LlmTurnCompleted>().single;
      expect(done.fullText, 'Vejamos sua ficha.');
      expect(done.estimatedInputTokens, 88);
      expect(done.estimatedOutputTokens, 22);
      expect(done.toolCalls.single.name, 'inspect_character');
      expect(done.toolCalls.single.arguments['section'], 'combat');
    });

    test('recommendedModelsFor Groq lists active production models', () {
      final ids = recommendedModelsFor(
        LlmProviderId.groq,
      ).map((m) => m.id).toList();
      expect(ids, [
        'openai/gpt-oss-120b',
        'openai/gpt-oss-20b',
        'qwen/qwen3.8-27b',
      ]);
    });

    test(
      'migrateRetiredModelId maps retired Groq IDs and preserves custom IDs',
      () {
        expect(
          migrateRetiredModelId(
            LlmProviderId.groq,
            ' llama-3.3-70b-versatile ',
          ),
          'openai/gpt-oss-120b',
        );
        expect(
          migrateRetiredModelId(LlmProviderId.groq, 'llama-3.1-8b-instant'),
          'openai/gpt-oss-20b',
        );
        expect(
          migrateRetiredModelId(LlmProviderId.groq, 'qwen/qwen3-32b'),
          'qwen/qwen3.8-27b',
        );
        expect(
          migrateRetiredModelId(LlmProviderId.groq, 'openai/gpt-oss-120b'),
          'openai/gpt-oss-120b',
        );
        expect(
          migrateRetiredModelId(LlmProviderId.groq, 'custom/model-x'),
          'custom/model-x',
        );
      },
    );

    test(
      'OpenAiCompatibleProvider maps 404 model_not_found with redacted detail',
      () async {
        final client = MockClient.streaming(
          (_, _) async => http.StreamedResponse(
            Stream.value(
              utf8.encode(
                '{"error":{"message":"The model does not exist for key gsk-secret-999","type":"invalid_request_error","code":"model_not_found"}}',
              ),
            ),
            404,
          ),
        );
        final provider = OpenAiCompatibleProvider(
          id: LlmProviderId.groq,
          client: client,
          retryDelays: const [],
        );

        final check = await provider.testConnection(
          'gsk-secret-999',
          'llama-3.3-70b-versatile',
        );
        expect(check.ok, isFalse);
        expect(check.message, contains('HTTP 404'));
        expect(check.message, contains('The model does not exist'));
        expect(check.message, contains('[REDACTED]'));
        expect(check.message, isNot(contains('gsk-secret-999')));
      },
    );

    test(
      'AnthropicProvider maps 404 not_found_error with redacted detail',
      () async {
        final client = MockClient.streaming(
          (_, _) async => http.StreamedResponse(
            Stream.value(
              utf8.encode(
                '{"type":"error","error":{"type":"not_found_error","message":"model: invalid-id with sk-ant-secret-1"}}',
              ),
            ),
            404,
          ),
        );
        final provider = AnthropicProvider(
          client: client,
          retryDelays: const [],
        );

        final check = await provider.testConnection(
          'sk-ant-secret-1',
          'invalid-id',
        );
        expect(check.ok, isFalse);
        expect(check.message, contains('HTTP 404'));
        expect(check.message, contains('model: invalid-id'));
        expect(check.message, contains('[REDACTED]'));
        expect(check.message, isNot(contains('sk-ant-secret-1')));
      },
    );
  });

  group('DualProtocolParser & Read-only Advisor Tools', () {
    test(
      'DualProtocolParser handles fenced JSON, malformed JSON, and plain text',
      () {
        final fenced = DualProtocolParser.parse('''
```json
{
  "reply": "Consultando o grimório...",
  "tool_calls": [{"tool": "lookup_srd", "args": {"type": "spell", "query": "Escudo"}}],
  "suggestions": ["Ver ataques"]
}
```
''');
        expect(fenced.isMalformedJson, isFalse);
        expect(fenced.replyText, 'Consultando o grimório...');
        expect(fenced.toolCalls.single.name, 'lookup_srd');
        expect(fenced.suggestions, ['Ver ataques']);

        final broken = DualProtocolParser.parse(
          '{"reply": "opa", "tool_calls": [',
        );
        expect(broken.isMalformedJson, isTrue);

        final plain = DualProtocolParser.parse(
          'Você pode usar Recuperação Arcana no descanso curto.',
        );
        expect(plain.isMalformedJson, isFalse);
        expect(plain.toolCalls, isEmpty);
        expect(plain.replyText, contains('Recuperação Arcana'));
      },
    );

    test(
      'Read-only tools query real SRD 5.1, Character, Campaign, and Progression',
      () {
        final now = DateTime.utc(2026, 7, 1);
        final elara = CharacterDocument(
          id: 'elara-adv',
          name: 'Elara',
          raceRef: 'srd-5.1:race:elf',
          subraceRef: 'srd-5.1:subrace:high-elf',
          backgroundRef: 'srd-5.1:background:acolyte',
          baseAbilities: const {
            Ability.str: 8,
            Ability.dex: 14,
            Ability.con: 13,
            Ability.intel: 15,
            Ability.wis: 12,
            Ability.cha: 10,
          },
          levels: const [ClassLevelEntry(classRef: 'srd-5.1:class:wizard')],
          spells: const [
            CharacterSpellEntry(
              spellRef: 'srd-5.1:spell:mage-armor',
              classRef: 'srd-5.1:class:wizard',
              prepared: true,
              inSpellbook: true,
            ),
          ],
          state: const CharacterState(hpCurrent: 7),
          createdAt: now,
          updatedAt: now,
        );
        final borinRef = elara.copyWith(
          id: 'borin-ref',
          name: 'Borin',
          levels: const [ClassLevelEntry(classRef: 'srd-5.1:class:fighter')],
        );
        final campaign = CampaignDocument(
          id: 'camp-adv',
          name: 'Forte da Fronteira',
          synopsis: 'Goblins rondam a estrada norte.',
          gmName: 'Ana',
          characterIds: [elara.id],
          referenceCharacters: [borinRef],
          createdAt: now,
          updatedAt: now,
        );
        final ctx = AdvisorContextData(
          content: srd,
          character: elara,
          computedSheet: computeSheet(elara, srd),
          campaign: campaign,
          partyCharacters: [elara],
          recentSessions: [
            SessionLogDocument(
              id: 's1',
              campaignId: campaign.id,
              number: 1,
              date: now,
              title: 'A Taverna',
              summary: 'O prefeito pediu ajuda.',
              createdAt: now,
              updatedAt: now,
            ),
          ],
          campaignNotes: [
            CampaignNoteDocument(
              id: 'n1',
              campaignId: campaign.id,
              kind: CampaignNoteKind.quest,
              title: 'Limpar a estrada',
              questStatus: QuestStatus.open,
              createdAt: now,
              updatedAt: now,
            ),
          ],
        );

        final spellLookup =
            jsonDecode(
                  executeAdvisorTool(
                    const LlmToolCall(
                      id: '1',
                      name: 'lookup_srd',
                      arguments: {'type': 'spell', 'query': 'Bola de Fogo'},
                    ),
                    ctx,
                  ),
                )
                as Map<String, Object?>;
        expect(spellLookup['count'], greaterThanOrEqualTo(1));

        final charInspect =
            jsonDecode(
                  executeAdvisorTool(
                    const LlmToolCall(
                      id: '2',
                      name: 'inspect_character',
                      arguments: {'section': 'spells'},
                    ),
                    ctx,
                  ),
                )
                as Map<String, Object?>;
        expect(charInspect['casters'], isNotEmpty);

        final campInspect =
            jsonDecode(
                  executeAdvisorTool(
                    const LlmToolCall(
                      id: '3',
                      name: 'inspect_campaign',
                      arguments: {'section': 'party'},
                    ),
                    ctx,
                  ),
                )
                as Map<String, Object?>;
        final party = campInspect['party'] as List<Object?>;
        expect(party.length, 2);

        // Multiclass into Cleric requires WIS 13; Elara has WIS 12 -> not eligible
        final clericPreview =
            jsonDecode(
                  executeAdvisorTool(
                    const LlmToolCall(
                      id: '4',
                      name: 'preview_progression',
                      arguments: {'targetClassId': 'Clérigo', 'levelsAhead': 1},
                    ),
                    ctx,
                  ),
                )
                as Map<String, Object?>;
        expect(clericPreview['isNewMulticlass'], isTrue);
        expect(clericPreview['multiclassEligible'], isFalse);

        // Continuing Wizard to level 2 grants Arcane Tradition + Arcane Recovery / 3 slots
        final wizardPreview =
            jsonDecode(
                  executeAdvisorTool(
                    const LlmToolCall(
                      id: '5',
                      name: 'preview_progression',
                      arguments: {
                        'targetClassId': 'srd-5.1:class:wizard',
                        'levelsAhead': 1,
                      },
                    ),
                    ctx,
                  ),
                )
                as Map<String, Object?>;
        expect(wizardPreview['projectedClassLevel'], 2);
        expect(wizardPreview['isNewMulticlass'], isFalse);
      },
    );

    test(
      'BromAdvisorOrchestrator executes multi-round tool calls and JSON repair',
      () async {
        final provider = FakeLlmProvider(
          supportsNativeTools: false,
          scriptedResponses: [
            '{"reply": "", "tool_calls": [{"tool": "lookup_srd",', // malformed JSON -> triggers 1 repair
            '{"reply": "", "tool_calls": [{"tool": "lookup_srd", "args": {"type": "spell", "query": "Mísseis Mágicos"}}]}',
            '{"reply": "Mísseis Mágicos acerta automaticamente.", "tool_calls": [], "suggestions": ["Ver slots"]}',
          ],
        );
        final orchestrator = BromAdvisorOrchestrator(provider: provider);
        final events = await orchestrator
            .ask(
              apiKey: 'k-test',
              model: 'fake-model-v1',
              useNativeTools: false,
              history: const [],
              userMessage: 'Vale a pena pegar Mísseis Mágicos?',
              contextData: AdvisorContextData(content: srd),
            )
            .toList();

        expect(
          events.whereType<AdvisorToolActivity>().map((e) => e.toolName),
          contains('lookup_srd'),
        );
        final done = events.whereType<AdvisorTurnDone>().single;
        expect(done.replyText, 'Mísseis Mágicos acerta automaticamente.');
        expect(done.toolsUsed, ['lookup_srd']);
        expect(done.suggestions, ['Ver slots']);
        expect(done.inputTokens, greaterThan(0));
      },
    );
  });
}

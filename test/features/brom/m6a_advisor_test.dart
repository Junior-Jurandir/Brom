import 'package:brom/app/providers.dart';
import 'package:brom/data/brom/advisor_repository.dart';
import 'package:brom/data/campaigns/campaign_repository.dart';
import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/data/content/content_repository.dart';
import 'package:brom/data/db/app_database.dart';
import 'package:brom/data/secure/secure_key_store.dart';
import 'package:brom/main.dart';
import 'package:brom_ai/brom_ai.dart';
import 'package:content_model/content_model.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _MemoryKeyStore implements SecureKeyStore {
  final Map<LlmProviderId, String> _keys = {};

  @override
  Future<void> saveApiKey(LlmProviderId provider, String apiKey) async {
    _keys[provider] = apiKey.trim();
  }

  @override
  Future<String?> readApiKey(LlmProviderId provider) async {
    final val = _keys[provider];
    return (val == null || val.trim().isEmpty) ? null : val;
  }

  @override
  Future<void> deleteApiKey(LlmProviderId provider) async {
    _keys.remove(provider);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'RF-BRM-018: AdvisorRepository CRUD persists consultation threads',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final repo = AdvisorRepository(db);
      final now = DateTime.utc(2026, 12, 6, 22);

      final doc = AdvisorThreadDocument(
        id: 'thread-1',
        title: 'Dicas para Elara',
        characterId: 'elara-1',
        messages: [
          AdvisorTurnRecord(
            isUser: true,
            content: 'Qual magia preparar?',
            createdAt: now,
          ),
          AdvisorTurnRecord(
            isUser: false,
            content: 'Armadura Arcana aumenta sua CA base para 13 + DES.',
            toolsUsed: const ['lookup_srd', 'inspect_character'],
            suggestions: const ['Ver mais magias'],
            createdAt: now,
          ),
        ],
        totalInputTokens: 210,
        totalOutputTokens: 45,
        updatedAt: now,
      );

      await repo.save(doc);
      final loaded = await repo.getById('thread-1');
      expect(loaded, isNotNull);
      expect(loaded!.title, 'Dicas para Elara');
      expect(loaded.messages.length, 2);
      expect(loaded.messages.last.toolsUsed, [
        'lookup_srd',
        'inspect_character',
      ]);
      expect(loaded.totalTokens, 255);

      final list = await repo.watchAll().first;
      expect(list.length, 1);

      await repo.delete('thread-1');
      expect(await repo.getById('thread-1'), isNull);
      await db.close();
    },
  );

  testWidgets(
    'RF-CFG-001..003 & RF-BRM-015..018: configures AI key, tests connection, and consults Brom Conselheiro with SRD/character tools',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final keyStore = _MemoryKeyStore();
      await tester.runAsync(() async {
        final contentRepo = ContentRepository(db);
        await contentRepo.ensureSeeded();
        await db.setSetting('onboarding_completed', 'true');
        final content = await contentRepo.watchActiveContentIndex().first;

        final now = DateTime.utc(2026, 12, 6);
        final elara = CharacterDocument(
          id: 'elara-ui',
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
          state: const CharacterState(hpCurrent: 7),
          createdAt: now,
          updatedAt: now,
        );
        await CharacterRepository(db)
            .save(elara, summary: buildCharacterSummary(elara, content));
        await CampaignRepository(db).save(
          CampaignDocument(
            id: 'camp-ui',
            name: 'Sombras da Costa',
            characterIds: const ['elara-ui'],
            createdAt: now,
            updatedAt: now,
          ),
        );
      });

      final fakeProvider = FakeLlmProvider(
        supportsNativeTools: true,
        scriptedToolCalls: const [
          [
            LlmToolCall(
              id: 'call_srd_1',
              name: 'lookup_srd',
              arguments: {'type': 'spell', 'query': 'Armadura Arcana'},
            ),
          ],
          [],
        ],
        scriptedResponses: const [
          '',
          'Com **Armadura Arcana**, sua CA sobe para **16**. No nível 2 de Mago você desbloqueia a Tradição Arcana.',
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            contentSeedProvider.overrideWith((ref) async {}),
            secureKeyStoreProvider.overrideWithValue(keyStore),
            llmProviderFactoryProvider.overrideWithValue((_) => fakeProvider),
          ],
          child: const BromApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Configure API key & test connection in Settings -> AI
      await tester.tap(find.text('Configurações'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chaves e modelos de IA (Brom)'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'gsk_test_123456');
      await tester.tap(find.text('Salvar chave'));
      await tester.pumpAndSettle();
      expect(find.textContaining('gsk_••••3456'), findsOneWidget);

      await tester.tap(find.text('Testar conexão'));
      await tester.pumpAndSettle();
      expect(find.textContaining('FakeLlmProvider'), findsOneWidget);

      // Navigate back to Home -> Brom tab
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.text('Brom'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Nova consulta').first);
      await tester.pumpAndSettle();

      // Attach Elara and send a question
      await tester.tap(find.textContaining('Personagem:'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Elara'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextField).last,
        'Como melhorar minha CA no nível 1?',
      );
      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('sua CA sobe para'), findsOneWidget);
      expect(
        find.textContaining('Fontes consultadas: lookup_srd'),
        findsOneWidget,
      );

      // Verify persisted thread appears in Brom Hub
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(find.text('Como melhorar minha CA no nível 1?'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    },
  );

  test('AiConfigState.fromJson migrates retired Groq model IDs and preserves custom ones', () {
    final migrated = AiConfigState.fromJson({
      'activeProvider': 'groq',
      'models': {
        'groq': 'llama-3.3-70b-versatile',
        'anthropic': 'claude-haiku-4-5-20251001',
      },
      'nativeTools': {'groq': true},
    });
    expect(migrated.modelFor(LlmProviderId.groq), 'openai/gpt-oss-120b');
    expect(
      migrated.modelFor(LlmProviderId.anthropic),
      'claude-haiku-4-5-20251001',
    );

    final custom = AiConfigState.fromJson({
      'activeProvider': 'groq',
      'models': {'groq': 'custom/my-groq-model'},
    });
    expect(custom.modelFor(LlmProviderId.groq), 'custom/my-groq-model');
  });
}

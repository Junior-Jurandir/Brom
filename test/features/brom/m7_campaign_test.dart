import 'dart:convert';

import 'package:brom/app/providers.dart';
import 'package:brom/data/brom/adventure_repository.dart';
import 'package:brom/data/brom/memory_repository.dart';
import 'package:brom/data/campaigns/campaign_repository.dart';
import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/data/content/content_repository.dart';
import 'package:brom/data/db/app_database.dart';
import 'package:brom/data/secure/secure_key_store.dart';
import 'package:brom/features/characters/presentation/level_up_screen.dart';
import 'package:brom/features/export/backup_service.dart';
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

  test('RF-BRM-021..022 & RF-EXP-006: MemoryRepository preserves user-edited entries and BackupService round-trips memories', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final contentRepo = ContentRepository(db);
    await contentRepo.ensureSeeded();
    final charRepo = CharacterRepository(db);
    final campRepo = CampaignRepository(db);
    final advRepo = AdventureRepository(db);
    final memRepo = MemoryRepository(db);
    final backup = BackupService(
      db,
      contentRepo,
      charRepo,
      campRepo,
      advRepo,
      memRepo,
    );
    final now = DateTime.utc(2026, 12, 7);

    final userEditedNpc = MemoryEntry(
      id: 'mem-npc-1',
      scopeId: 'camp-m7',
      kind: MemoryEntryKind.npc,
      title: 'Mestre Corvin',
      body: 'Fato corrigido pelo jogador: é irmão da prefeita.',
      keywords: const ['corvin', 'prefeita'],
      sessionIndex: 1,
      editedByUser: true,
      updatedAt: now,
    );
    await memRepo.save(userEditedNpc);

    // AI-generated update targeting same kind & title must NOT overwrite user-edited fact.
    await memRepo.upsertPreservingUserEdits([
      MemoryEntry(
        id: 'mem-npc-ai',
        scopeId: 'camp-m7',
        kind: MemoryEntryKind.npc,
        title: 'Mestre Corvin',
        body: 'Resumo automático da IA que não deve sobrescrever.',
        keywords: const ['corvin'],
        sessionIndex: 2,
        editedByUser: false,
        updatedAt: now.add(const Duration(hours: 1)),
      ),
      MemoryEntry(
        id: 'mem-loc-1',
        scopeId: 'camp-m7',
        kind: MemoryEntryKind.location,
        title: 'Torre Norte',
        body: 'Torre antiga tomada por neblina.',
        keywords: const ['torre'],
        sessionIndex: 2,
        updatedAt: now,
      ),
    ]);

    final list = await memRepo.getByScope('camp-m7');
    expect(list.length, 2);
    final corvin = list.firstWhere((e) => e.id == 'mem-npc-1');
    expect(corvin.body, contains('irmão da prefeita'));
    expect(corvin.editedByUser, isTrue);

    final jsonStr = await backup.exportBackupJson(now: now);
    expect(jsonStr.contains('gsk_'), isFalse);

    await memRepo.deleteByScope('camp-m7');
    expect(await memRepo.getByScope('camp-m7'), isEmpty);

    final parsed = BackupService.parseBackupJson(jsonStr);
    expect(parsed.isValid, isTrue);
    expect(parsed.document!.memories.length, 2);

    await backup.restoreBackup(
      parsed.document!,
      mode: BackupRestoreMode.mergeByUuid,
    );
    final restored = await memRepo.getByScope('camp-m7');
    expect(restored.length, 2);

    await db.close();
  });

  testWidgets(
    'RF-BRM-020..023 & RF-CAM-007: creates Brom campaign, ends Session 1 -> Diary + Memory, edits memory, visits Level-Up, and starts Session 2 with edited memory',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final keyStore = _MemoryKeyStore();
      await keyStore.saveApiKey(LlmProviderId.groq, 'gsk_test_campaign_key');

      await tester.runAsync(() async {
        final contentRepo = ContentRepository(db);
        await contentRepo.ensureSeeded();
        await db.setSetting('onboarding_completed', 'true');
        final content = await contentRepo.watchActiveContentIndex().first;

        final now = DateTime.utc(2026, 12, 7);
        final elara = CharacterDocument(
          id: 'elara-camp-ui',
          name: 'Elara',
          raceRef: 'srd-5.1:race:elf',
          subraceRef: 'srd-5.1:subrace:high-elf',
          backgroundRef: 'srd-5.1:background:acolyte',
          baseAbilities: const {
            Ability.str: 8,
            Ability.dex: 14,
            Ability.con: 12,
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
      });

      final fakeProvider = FakeLlmProvider(
        supportsNativeTools: true,
        scriptedJsonResponses: [
          // Blueprint JSON
          jsonEncode({
            'title': 'Segredos da Ponte Cinzenta',
            'premise': 'Estranhos sumiços assolam o vale.',
            'openingHook': 'A neblina cobre a estalagem da ponte.',
            'scenes': [
              {
                'id': 'scene_1',
                'title': 'Estalagem da Ponte',
                'kind': 'social',
                'summary': 'Conversar com Corvin sobre a passagem.',
                'clues': <String>['Arco rúnico'],
                'encounterMonsters': <String>['Goblin'],
                'rewards': <String>[],
              },
            ],
            'npcs': [
              {
                'name': 'Mestre Corvin',
                'role': 'Estalajadeiro',
                'motivation': 'Proteger a ponte',
              },
            ],
            'finalRewardSummary': '300 XP',
          }),
          // endCampaignSession JSON
          jsonEncode({
            'sessionTitle': 'Ecos na Estalagem',
            'chronicle': 'Elara investigou a ponte ao lado de Mestre Corvin e descobriu vestígios antigos.',
            'memories': [
              {
                'kind': 'npc',
                'title': 'Mestre Corvin',
                'body': 'Estalajadeiro discreto que sabe sobre a ponte.',
                'keywords': ['corvin', 'ponte'],
              },
              {
                'kind': 'quest',
                'title': 'Explorar a Ponte',
                'body': 'Verificar o arco submerso.',
                'keywords': ['ponte', 'arco'],
              },
            ],
          }),
        ],
        scriptedToolCalls: const [<LlmToolCall>[], <LlmToolCall>[]],
        scriptedResponses: const [
          'A lareira crepita na Estalagem da Ponte enquanto Corvin acena. O que você faz?',
          'Anteriormente, vocês desvendaram a pista da ponte. A Sessão 2 começa ao amanhecer.',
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

      // Open Brom tab -> Nova Campanha
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.text('Brom'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Nova Campanha'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Iniciar aventura'));
      await tester.tap(find.text('Iniciar aventura'));
      await tester.pumpAndSettle();

      // Verify Session 1 opening & persisted Campaign
      expect(find.text('Segredos da Ponte Cinzenta'), findsOneWidget);
      expect(find.text('Sessão 1'), findsOneWidget);
      expect(find.textContaining('A lareira crepita'), findsOneWidget);

      final campaigns = await CampaignRepository(db).getAllDocuments();
      expect(campaigns.length, 1);
      final bromCampaign = campaigns.single;
      expect(bromCampaign.gmIsBrom, isTrue);

      // End Session 1 via overflow menu -> Intermission
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Encerrar Sessão 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();

      expect(find.text('Intermissão · Sessão 1 concluída'), findsOneWidget);
      expect(find.text('Subir de nível'), findsOneWidget);
      expect(find.text('Iniciar Sessão 2'), findsOneWidget);

      // Verify Campaign Diary & Memory created cleanly
      final sessions = await CampaignRepository(db)
          .getSessions(bromCampaign.id);
      expect(sessions.length, 1);
      expect(sessions.single.title, 'Ecos na Estalagem');

      final initialMemories = await MemoryRepository(db)
          .getByScope(bromCampaign.id);
      expect(initialMemories.length, greaterThanOrEqualTo(3));

      // Edit extracted memory & confirm "Editado por você" badge
      await tester.ensureVisible(find.text('Memória do Brom'));
      await tester.tap(find.text('Memória do Brom'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mestre Corvin'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Descrição / fato consolidado'),
        'Corvin guarda a passagem secreta sob a ponte.',
      );
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      expect(find.text('Editado por você'), findsOneWidget);

      // Back to Intermission -> visit Level-Up between sessions -> return
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Subir de nível'));
      await tester.pumpAndSettle();
      expect(find.byType(LevelUpScreen), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      // Start Session 2 and verify edited memory is injected into Session 2 prompt
      await tester.tap(find.text('Iniciar Sessão 2'));
      await tester.pumpAndSettle();

      expect(find.text('Sessão 2'), findsOneWidget);
      expect(
        find.textContaining('A Sessão 2 começa ao amanhecer'),
        findsOneWidget,
      );
      expect(
        fakeProvider.recordedRequests.last.messages.first.content,
        contains('passagem secreta sob a ponte'),
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    },
  );
}

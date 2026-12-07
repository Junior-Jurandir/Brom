import 'dart:convert';
import 'dart:typed_data';

import 'package:brom/app/providers.dart';
import 'package:brom/data/brom/adventure_repository.dart';
import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/data/content/content_repository.dart';
import 'package:brom/data/db/app_database.dart';
import 'package:brom/data/secure/secure_key_store.dart';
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

  test('RF-BRM-010 & RF-EXP-006: AdventureRepository CRUD and BackupService round-trip exclude API keys', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final contentRepo = ContentRepository(db);
    await contentRepo.ensureSeeded();
    final charRepo = CharacterRepository(db);
    final advRepo = AdventureRepository(db);
    final backup = BackupService(db, contentRepo, charRepo, null, advRepo);
    final now = DateTime.utc(2026, 12, 6, 23);

    final adv = AdventureDocument(
      id: 'adv-backup-1',
      title: 'Ruínas do Sul',
      characterId: 'char-1',
      sessionZero: const SessionZeroConfig(
        tone: AdventureTone.investigative,
        duration: AdventureDuration.medium,
        lines: ['tortura'],
      ),
      blueprint: const AdventureBlueprint(
        title: 'Ruínas do Sul',
        premise: 'Um selo antigo quebrou.',
        openingHook: 'Sinos dobram na colina.',
        scenes: [
          BlueprintScene(
            id: 'scene_1',
            title: 'Portão Quebrado',
            kind: 'exploration',
            summary: 'Investigar o arco.',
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
          content: 'O vento sopra frio.',
          createdAt: now,
        ),
      ],
      providerId: LlmProviderId.groq,
      modelId: 'llama-3.3-70b-versatile',
      totalInputTokens: 120,
      totalOutputTokens: 40,
      createdAt: now,
      updatedAt: now,
    );

    await advRepo.save(adv);
    final loaded = await advRepo.getById('adv-backup-1');
    expect(loaded, isNotNull);
    expect(loaded!.title, 'Ruínas do Sul');
    expect(loaded.turns.length, 1);

    final jsonStr = await backup.exportBackupJson(now: now);
    expect(jsonStr.contains('gsk_'), isFalse);

    await advRepo.delete('adv-backup-1');
    expect(await advRepo.getById('adv-backup-1'), isNull);

    final parsed = BackupService.parseBackupJson(jsonStr);
    expect(parsed.isValid, isTrue);
    expect(parsed.document!.adventures.length, 1);

    await backup.restoreBackup(
      parsed.document!,
      mode: BackupRestoreMode.mergeByUuid,
    );
    final restored = await advRepo.getById('adv-backup-1');
    expect(restored, isNotNull);
    expect(restored!.title, 'Ruínas do Sul');

    await db.close();
  });

  testWidgets(
    'RF-BRM-001..014 & RF-EXP-008: full one-shot flow (Session Zero, opening, physical roll, damage + undo, X-card, finish, MD export)',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final keyStore = _MemoryKeyStore();
      await keyStore.saveApiKey(LlmProviderId.groq, 'gsk_test_oneshot_key');

      await tester.runAsync(() async {
        final contentRepo = ContentRepository(db);
        await contentRepo.ensureSeeded();
        await db.setSetting('onboarding_completed', 'true');
        final content = await contentRepo.watchActiveContentIndex().first;

        final now = DateTime.utc(2026, 12, 6, 23);
        final elara = CharacterDocument(
          id: 'elara-oneshot-ui',
          name: 'Elara',
          raceRef: 'srd-5.1:race:elf',
          subraceRef: 'srd-5.1:subrace:high-elf',
          backgroundRef: 'srd-5.1:background:acolyte',
          baseAbilities: const {
            Ability.str: 8,
            Ability.dex: 14,
            Ability.con: 12, // 6 + 1 = 7 HP max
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
          jsonEncode({
            'title': 'A Torre da Neblina',
            'premise': 'Sinais antigos chamam na noite.',
            'openingHook': 'A neblina envolve a velha torre.',
            'scenes': [
              {
                'id': 'scene_1',
                'title': 'Portal da Torre',
                'kind': 'exploration',
                'summary': 'Uma porta trancada guarda o acesso.',
                'clues': ['Runas gastas'],
                'encounterMonsters': ['Goblin'],
                'rewards': <String>[],
              },
            ],
            'npcs': [
              {
                'name': 'Corvin',
                'role': 'Mensageiro',
                'motivation': 'Pedir ajuda',
              },
            ],
            'finalRewardSummary': '50 XP',
          }),
          'Elara desvendou o portal da Torre da Neblina e voltou em segurança.',
        ],
        scriptedToolCalls: const [
          [], // opening
          [
            LlmToolCall(
              id: 'call_check_1',
              name: 'request_player_check',
              arguments: {
                'ability': 'dex',
                'skill': 'acrobatics',
                'dc': 14,
                'reason': 'Desviar do dardo oculto',
              },
            ),
          ],
          [
            LlmToolCall(
              id: 'call_dmg_1',
              name: 'apply_damage',
              arguments: {
                'amount': 3,
                'damageType': 'piercing',
                'source': 'Dardo oculto',
              },
            ),
          ],
          [], // follow-up narration after damage
          [], // X-Card redirect narration
        ],
        scriptedResponses: const [
          'A neblina envolve a entrada da torre. O que você faz?',
          'Um fio fino estala perto do batente...',
          '',
          'Um dardo raspa seu braço (−3 PV). O que você faz?',
          'Mudamos o rumo: a cena segue para uma biblioteca serena iluminada por lanternas.',
        ],
      );

      String? exportedFilename;
      Uint8List? exportedBytes;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            contentSeedProvider.overrideWith((ref) async {}),
            secureKeyStoreProvider.overrideWithValue(keyStore),
            llmProviderFactoryProvider.overrideWithValue((_) => fakeProvider),
            fileExporterProvider.overrideWithValue(({
              required Uint8List bytes,
              required String filename,
              required String mimeType,
              String? subject,
            }) async {
              exportedFilename = filename;
              exportedBytes = bytes;
            }),
          ],
          child: const BromApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Open Brom tab -> Nova One-shot
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.text('Brom'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Nova One-shot'));
      await tester.pumpAndSettle();

      // Verify companion auto-enabled at level 1 & toggle showDc, add safety line
      final switches = tester.widgetList<SwitchListTile>(
        find.byType(SwitchListTile),
      );
      expect(switches.first.value, isTrue);

      await tester.ensureVisible(find.text('Mostrar CD dos testes'));
      await tester.tap(find.text('Mostrar CD dos testes'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Aranhas'));
      await tester.tap(find.text('Aranhas'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Iniciar aventura'));
      await tester.tap(find.text('Iniciar aventura'));
      await tester.pumpAndSettle();

      // Opening narration streamed and persisted
      expect(find.text('A Torre da Neblina'), findsOneWidget);
      expect(
        find.textContaining('A neblina envolve a entrada da torre.'),
        findsOneWidget,
      );

      // Player sends action -> triggers request_player_check -> modal opens
      await tester.enterText(
        find.byType(TextField).last,
        'Examino a porta da torre.',
      );
      await tester.tap(find.byIcon(Icons.send));
      await tester.pumpAndSettle();

      // Enter physical die roll 15
      expect(find.textContaining('CD oculta'), findsOneWidget);
      await tester.tap(find.text('Dado físico'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Resultado natural do d20 (1–20)'),
        '15',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmar rolagem'));
      await tester.pumpAndSettle();

      // Damage applied (7 -> 4 HP)
      expect(find.text('PV 4/7'), findsOneWidget);
      final damagedElara = await CharacterRepository(db)
          .getById('elara-oneshot-ui');
      expect(damagedElara?.state.hpCurrent, 4);

      // Tap Desfazer on damage EventCard -> restores HP to 7/7
      await tester.tap(find.text('Desfazer'));
      await tester.pumpAndSettle();
      expect(find.text('PV 7/7'), findsOneWidget);
      expect(find.text('Último evento desfeito na ficha.'), findsOneWidget);
      final restoredElara = await CharacterRepository(db)
          .getById('elara-oneshot-ui');
      expect(restoredElara?.state.hpCurrent, 7);

      // Let SnackBar clear before tapping bottom X-Card button
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Trigger X-Card
      await tester.tap(find.byKey(const ValueKey('x_card_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Redirecionar cena'));
      await tester.pumpAndSettle();
      expect(find.text('Carta X acionada'), findsOneWidget);
      expect(find.textContaining('biblioteca serena'), findsOneWidget);

      // Finish adventure & export Markdown chronicle
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Encerrar aventura'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();

      expect(find.text('Crônica Final da Aventura'), findsOneWidget);
      expect(
        find.textContaining('Elara desvendou o portal da Torre da Neblina'),
        findsOneWidget,
      );

      await tester.ensureVisible(find.text('Exportar crônica (.md)'));
      await tester.tap(find.text('Exportar crônica (.md)'));
      await tester.pumpAndSettle();

      expect(exportedFilename, 'a-torre-da-neblina.md');
      expect(exportedBytes, isNotNull);
      final md = utf8.decode(exportedBytes!);
      expect(md, contains('# A Torre da Neblina'));
      expect(md, contains('**Personagem:** Elara'));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    },
  );
}

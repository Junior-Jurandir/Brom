import 'package:brom/app/providers.dart';
import 'package:brom/data/campaigns/campaign_repository.dart';
import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/data/content/content_repository.dart';
import 'package:brom/data/db/app_database.dart';
import 'package:brom/features/campaigns/campaign_export_service.dart';
import 'package:brom/features/export/backup_service.dart';
import 'package:brom/main.dart';
import 'package:content_model/content_model.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late ContentRepository contentRepo;
  late CharacterRepository charRepo;
  late CampaignRepository campRepo;
  late ContentIndex content;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    contentRepo = ContentRepository(db);
    charRepo = CharacterRepository(db);
    campRepo = CampaignRepository(db);
    await contentRepo.ensureSeeded();
    content = await contentRepo.watchActiveContentIndex().first;
  });

  tearDown(() async {
    await db.close();
  });

  CharacterDocument makeHero(String id, String name) {
    final now = DateTime.utc(2026, 7, 1, 12);
    return CharacterDocument(
      id: id,
      name: name,
      raceRef: 'srd-5.1:race:human',
      backgroundRef: 'srd-5.1:background:acolyte',
      baseAbilities: const {
        Ability.str: 15,
        Ability.dex: 12,
        Ability.con: 14,
        Ability.intel: 10,
        Ability.wis: 10,
        Ability.cha: 8,
      },
      levels: const [ClassLevelEntry(classRef: 'srd-5.1:class:fighter')],
      state: const CharacterState(hpCurrent: 12),
      createdAt: now,
      updatedAt: now,
    );
  }

  test(
    'RF-CAM-001/002/003: campaign CRUD, linking, and reference snapshots',
    () async {
      final hero = makeHero('hero-local-1', 'Borin');
      await charRepo.save(hero, summary: buildCharacterSummary(hero, content));

      final friendSnapshot = makeHero('hero-friend-1', 'Lyra');
      final now = DateTime.utc(2026, 7, 2);
      final campaign = CampaignDocument(
        id: 'camp-m5-1',
        name: 'Ecos de Phandalin',
        synopsis: 'Exploração da mina antiga.',
        gmName: 'Jurandir',
        sources: const ['srd-5.1'],
        status: CampaignStatus.active,
        createdAt: now,
        updatedAt: now,
      );
      await campRepo.save(campaign);
      await campRepo.linkCharacter(campaign.id, hero.id);
      await campRepo.addReferenceCharacter(campaign.id, friendSnapshot);

      final loaded = await campRepo.getById(campaign.id);
      expect(loaded, isNotNull);
      expect(loaded!.characterIds, [hero.id]);
      expect(loaded.referenceCharacters.map((r) => r.id), [friendSnapshot.id]);

      final linkedCampaigns = await campRepo
          .watchCampaignsForCharacter(hero.id)
          .first;
      expect(linkedCampaigns.map((c) => c.id), [campaign.id]);

      await campRepo.unlinkCharacter(campaign.id, hero.id);
      final afterUnlink = await campRepo.getById(campaign.id);
      expect(afterUnlink!.characterIds, isEmpty);
    },
  );

  test('RF-CAM-004: session diary applies XP, split coins, and loot to linked characters', () async {
    final h1 = makeHero('h1', 'Kael');
    final h2 = makeHero('h2', 'Mira');
    await charRepo.save(h1, summary: buildCharacterSummary(h1, content));
    await charRepo.save(h2, summary: buildCharacterSummary(h2, content));

    final now = DateTime.utc(2026, 7, 3);
    final campaign = CampaignDocument(
      id: 'camp-rewards',
      name: 'Caravana do Sul',
      characterIds: [h1.id, h2.id],
      createdAt: now,
      updatedAt: now,
    );
    await campRepo.save(campaign);

    final session = SessionLogDocument(
      id: 'sess-1',
      campaignId: campaign.id,
      number: 1,
      date: now,
      title: 'Covil dos Goblins',
      summary: 'Vitória sobre o chefe goblin.',
      xpAwarded: 450,
      currencyAwarded: const Currency(gp: 25, sp: 10),
      loot: const [
        SessionLootEntry(
          itemRef: 'srd-5.1:item:dagger',
          label: 'Adaga',
          qty: 1,
        ),
      ],
      createdAt: now,
      updatedAt: now,
    );
    await campRepo.saveSession(session);

    final updatedCount = await campRepo.applySessionRewardsToCharacters(
      session: session,
      targetCharacterIds: [h1.id, h2.id],
      characterRepo: charRepo,
      content: content,
      splitCurrencyEvenly: true,
    );
    expect(updatedCount, 2);

    final reloaded1 = await charRepo.getById(h1.id);
    final reloaded2 = await charRepo.getById(h2.id);
    expect(reloaded1!.xp, 450);
    expect(reloaded2!.xp, 450);
    // 25 GP split evenly -> 13 GP first character, 12 GP second character
    expect(reloaded1.currency.gp, 13);
    expect(reloaded2.currency.gp, 12);
    expect(reloaded1.currency.sp, 5);
    expect(reloaded2.currency.sp, 5);
    expect(
      reloaded1.inventory.map((i) => i.itemRef),
      contains('srd-5.1:item:dagger'),
    );
    final sessions = await campRepo.getSessions(campaign.id);
    expect(sessions.single.rewardsApplied, isTrue);
  });

  test('RF-CAM-005: campaign notes CRUD and quest status updates', () async {
    final now = DateTime.utc(2026, 7, 4);
    await campRepo.save(
      CampaignDocument(
        id: 'camp-notes',
        name: 'Vale Sombrio',
        createdAt: now,
        updatedAt: now,
      ),
    );

    final quest = CampaignNoteDocument(
      id: 'note-q1',
      campaignId: 'camp-notes',
      kind: CampaignNoteKind.quest,
      title: 'Salvar o ferreiro',
      body: 'Resgatar nas ruínas.',
      questStatus: QuestStatus.open,
      tags: const ['principal'],
      createdAt: now,
      updatedAt: now,
    );
    await campRepo.saveNote(quest);
    await campRepo.saveNote(
      quest.copyWith(questStatus: QuestStatus.completed, updatedAt: now),
    );

    final notes = await campRepo.getNotes('camp-notes');
    expect(notes.length, 1);
    expect(notes.single.questStatus, QuestStatus.completed);
  });

  test('RF-CAM-006: .bromcampaign.json round-trip keeps local chars and converts foreign snapshots to reference', () async {
    final localHero = makeHero('local-hero', 'Thorin');
    final peerHero = makeHero('peer-hero', 'Aeliana');
    await charRepo.save(
      localHero,
      summary: buildCharacterSummary(localHero, content),
    );

    final now = DateTime.utc(2026, 7, 5);
    final campaign = CampaignDocument(
      id: 'camp-export',
      name: 'Coroa Partida',
      gmName: 'Mestre Ana',
      characterIds: [localHero.id],
      referenceCharacters: [peerHero],
      createdAt: now,
      updatedAt: now,
    );
    await campRepo.save(campaign);
    final session = SessionLogDocument(
      id: 's-exp-1',
      campaignId: campaign.id,
      number: 1,
      date: now,
      title: 'Prólogo',
      createdAt: now,
      updatedAt: now,
    );
    final note = CampaignNoteDocument(
      id: 'n-exp-1',
      campaignId: campaign.id,
      kind: CampaignNoteKind.npc,
      title: 'Lorde Alric',
      createdAt: now,
      updatedAt: now,
    );
    await campRepo.saveSession(session);
    await campRepo.saveNote(note);

    final rawCampaign = exportCampaignJson(
      campaign,
      sessions: [session],
      notes: [note],
      localCharacters: [localHero],
    );

    // Simulate another player's device (neither localHero nor peerHero exists locally -> both become reference)
    await campRepo.delete(campaign.id);
    final preview = parseCampaignImportJson(
      rawCampaign,
      existingCampaignIds: const {},
    );
    expect(preview.isValid, isTrue);
    final imported = await applyCampaignImport(
      preview,
      campaignRepo: campRepo,
      localEditableCharacterIds: {localHero.id},
      replaceExistingIfConflict: false,
    );
    expect(imported.characterIds, [localHero.id]);
    expect(imported.referenceCharacters.map((r) => r.id), [peerHero.id]);
    expect((await campRepo.getSessions(imported.id)).length, 1);
    expect((await campRepo.getNotes(imported.id)).length, 1);
  });

  test('RF-EXP-006 & M5: full backup export/restore preserves campaigns, sessions, and notes', () async {
    final backupService = BackupService(db, contentRepo, charRepo, campRepo);
    final now = DateTime.utc(2026, 7, 6);
    final campaign = CampaignDocument(
      id: 'camp-backup',
      name: 'Torre de Ferro',
      createdAt: now,
      updatedAt: now,
    );
    await campRepo.save(campaign);
    await campRepo.saveSession(
      SessionLogDocument(
        id: 'sess-b1',
        campaignId: campaign.id,
        number: 1,
        date: now,
        title: 'Portão Norte',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await campRepo.saveNote(
      CampaignNoteDocument(
        id: 'note-b1',
        campaignId: campaign.id,
        kind: CampaignNoteKind.location,
        title: 'Taverna do Javali',
        createdAt: now,
        updatedAt: now,
      ),
    );

    final rawBackup = await backupService.exportBackupJson();
    await campRepo.delete(campaign.id);
    expect(await campRepo.getById(campaign.id), isNull);

    final parsed = BackupService.parseBackupJson(rawBackup);
    expect(parsed.isValid, isTrue);
    expect(parsed.document!.campaigns.length, 1);

    await backupService.restoreBackup(
      parsed.document!,
      mode: BackupRestoreMode.replaceAll,
    );
    expect((await campRepo.getById(campaign.id))!.name, 'Torre de Ferro');
    expect((await campRepo.getSessions(campaign.id)).length, 1);
    expect((await campRepo.getNotes(campaign.id)).length, 1);
  });

  testWidgets(
    'UI: creates a campaign, views detail tabs, and shows it on Home dashboard',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final testDb = AppDatabase.forTesting(NativeDatabase.memory());
      await tester.runAsync(() async {
        await ContentRepository(testDb).ensureSeeded();
        await testDb.setSetting('onboarding_completed', 'true');
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(testDb),
            contentSeedProvider.overrideWith((ref) async {}),
          ],
          child: const BromApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Open Campanhas tab and create a new campaign
      await tester.tap(find.text('Campanhas'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nova campanha').first);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).first,
        'Expedição ao Abismo',
      );
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      expect(find.text('Expedição ao Abismo'), findsOneWidget);
      expect(find.text('Grupo'), findsOneWidget);
      expect(find.text('Diário'), findsOneWidget);
      expect(find.text('Registros'), findsOneWidget);

      // Go back to Campanhas list, then switch to Início dashboard
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Início'));
      await tester.pumpAndSettle();

      expect(find.text('Campanhas ativas'), findsOneWidget);
      expect(find.text('Expedição ao Abismo'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(testDb.close);
    },
  );
}

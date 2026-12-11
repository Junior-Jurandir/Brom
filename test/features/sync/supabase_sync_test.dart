import 'dart:async';
import 'dart:convert';

import 'package:brom/app/providers.dart';
import 'package:brom/data/brom/adventure_repository.dart';
import 'package:brom/data/brom/advisor_repository.dart';
import 'package:brom/data/brom/memory_repository.dart';
import 'package:brom/data/campaigns/campaign_repository.dart';
import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/data/content/content_repository.dart';
import 'package:brom/data/db/app_database.dart';
import 'package:brom/data/sync/cloud_auth_service.dart';
import 'package:brom/data/sync/cloud_sync_backend.dart';
import 'package:brom/data/sync/supabase_sync_service.dart';
import 'package:brom/main.dart';
import 'package:brom_ai/brom_ai.dart';
import 'package:content_model/content_model.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class FakeCloudSyncBackend implements CloudSyncBackend {
  final Map<String, Map<String, dynamic>> profiles = {};
  final Map<String, List<Map<String, dynamic>>> tables = {};

  @override
  Future<Map<String, dynamic>?> fetchProfile(String userId) async {
    final row = profiles[userId];
    return row == null ? null : Map<String, dynamic>.from(row);
  }

  @override
  Future<void> upsertProfile(Map<String, dynamic> row) async {
    final id = row['id']! as String;
    profiles[id] = Map<String, dynamic>.from(row);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchTable(
    String table,
    String userId,
  ) async {
    final list = tables[table] ?? const [];
    return [
      for (final r in list)
        if (r['user_id'] == userId) Map<String, dynamic>.from(r),
    ];
  }

  @override
  Future<void> upsertRows(
    String table,
    List<Map<String, dynamic>> rows, {
    String? onConflict,
  }) async {
    final target = tables.putIfAbsent(table, () => []);
    final conflictKeys = (onConflict ?? 'user_id,id')
        .split(',')
        .map((k) => k.trim())
        .toList();

    for (final row in rows) {
      final copy = Map<String, dynamic>.from(
        jsonDecode(jsonEncode(row)) as Map<String, Object?>,
      );
      final idx = target.indexWhere((existing) {
        return conflictKeys.every((k) => existing[k] == copy[k]);
      });
      if (idx >= 0) {
        target[idx] = copy;
      } else {
        target.add(copy);
      }
    }
  }
}

class FakeCloudAuthService implements CloudAuthService {
  FakeCloudAuthService([this._currentUser]);

  final _controller = StreamController<CloudUser?>.broadcast();
  CloudUser? _currentUser;

  @override
  CloudUser? get currentUser => _currentUser;

  @override
  Stream<CloudUser?> get onAuthStateChange => _controller.stream;

  @override
  Future<CloudUser> signInWithPassword({
    required String email,
    required String password,
  }) async {
    final user = CloudUser(id: 'user-1', email: email);
    _currentUser = user;
    _controller.add(user);
    return user;
  }

  @override
  Future<({CloudUser? user, bool emailConfirmationRequired})> signUp({
    required String email,
    required String password,
  }) async {
    final user = CloudUser(id: 'user-1', email: email);
    _currentUser = user;
    _controller.add(user);
    return (user: user, emailConfirmationRequired: false);
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _controller.add(null);
  }

  Future<void> dispose() => _controller.close();
}

class _DeviceHarness {
  _DeviceHarness._({
    required this.db,
    required this.content,
    required this.characters,
    required this.campaigns,
    required this.advisors,
    required this.adventures,
    required this.memories,
    required this.sync,
  });

  final AppDatabase db;
  final ContentRepository content;
  final CharacterRepository characters;
  final CampaignRepository campaigns;
  final AdvisorRepository advisors;
  final AdventureRepository adventures;
  final MemoryRepository memories;
  final SupabaseSyncService sync;

  static Future<_DeviceHarness> create(CloudSyncBackend backend) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final content = ContentRepository(db);
    await content.ensureSeeded();
    final characters = CharacterRepository(db);
    final campaigns = CampaignRepository(db);
    final advisors = AdvisorRepository(db);
    final adventures = AdventureRepository(db);
    final memories = MemoryRepository(db);
    final sync = SupabaseSyncService(
      db: db,
      backend: backend,
      contentRepository: content,
      characterRepository: characters,
      campaignRepository: campaigns,
      advisorRepository: advisors,
      adventureRepository: adventures,
      memoryRepository: memories,
    );
    return _DeviceHarness._(
      db: db,
      content: content,
      characters: characters,
      campaigns: campaigns,
      advisors: advisors,
      adventures: adventures,
      memories: memories,
      sync: sync,
    );
  }

  Future<void> close() => db.close();
}

CharacterDocument _makeChar(String id, String name, DateTime updatedAt) {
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
    createdAt: DateTime.utc(2026, 12, 1),
    updatedAt: updatedAt,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const userId = '11111111-1111-4111-8111-111111111111';

  test(
    'bidirectional LWW sync converges across two devices for all entities',
    () async {
      final backend = FakeCloudSyncBackend();
      final devA = await _DeviceHarness.create(backend);
      final devB = await _DeviceHarness.create(backend);
      addTearDown(() async {
        await devA.close();
        await devB.close();
      });

      final t1 = DateTime.utc(2026, 12, 1, 10, 0);
      final t2 = DateTime.utc(2026, 12, 1, 11, 0);

      // Device A creates character, campaign, session, note, advisor, adventure, memory, custom spell, favorite
      await devA.characters.save(
        _makeChar('char-1', 'Kael (v1)', t1),
        summary: 'Humano · Guerreiro 1',
      );
      await devA.campaigns.save(
        CampaignDocument(
          id: 'camp-1',
          name: 'Coroa das Cinzas',
          gmName: 'Brom',
          gmIsBrom: true,
          characterIds: const ['char-1'],
          createdAt: t1,
          updatedAt: t1,
        ),
      );
      await devA.campaigns.saveSession(
        SessionLogDocument(
          id: 'sess-1',
          campaignId: 'camp-1',
          number: 1,
          date: t1,
          title: 'Taverna da Brasa',
          summary: 'Primeiro encontro.',
          createdAt: t1,
          updatedAt: t1,
        ),
      );
      await devA.campaigns.saveNote(
        CampaignNoteDocument(
          id: 'note-1',
          campaignId: 'camp-1',
          kind: CampaignNoteKind.npc,
          title: 'Taverneiro',
          body: 'Guarda um segredo.',
          createdAt: t1,
          updatedAt: t1,
        ),
      );
      await devA.advisors.save(
        AdvisorThreadDocument(
          id: 'adv-1',
          title: 'Build de Guerreiro',
          characterId: 'char-1',
          messages: [
            AdvisorTurnRecord(
              isUser: true,
              content: 'Como evoluir?',
              createdAt: t1,
            ),
          ],
          totalInputTokens: 42,
          updatedAt: t1,
        ),
      );
      await devA.adventures.save(
        AdventureDocument(
          id: 'adv-game-1',
          title: 'Ruínas do Norte',
          characterId: 'char-1',
          campaignId: 'camp-1',
          sessionZero: const SessionZeroConfig(
            tone: AdventureTone.heroic,
            duration: AdventureDuration.short,
          ),
          blueprint: const AdventureBlueprint(
            title: 'Ruínas do Norte',
            premise: 'Mistério nas montanhas.',
            openingHook: 'Um pedido urgente.',
            scenes: [],
          ),
          worldState: const AdventureWorldState(currentSceneId: 'scene_1'),
          providerId: LlmProviderId.groq,
          modelId: 'llama-3.3-70b-versatile',
          createdAt: t1,
          updatedAt: t1,
        ),
      );
      await devA.memories.save(
        MemoryEntry(
          id: 'mem-1',
          scopeId: 'camp-1',
          kind: MemoryEntryKind.fact,
          title: 'Pacto na taverna',
          body: 'O grupo aceitou escoltar o mercador.',
          updatedAt: t1,
        ),
      );
      await devA.content.saveCustomSpell(
        const SpellEntry(
          id: 'my-content:spell:chama-azul',
          source: ContentRepository.myContentPackId,
          name: LocalizedText({'pt-BR': 'Chama Azul'}),
          level: 1,
          school: SpellSchool.evocation,
          castingTime: CastingTime(unit: CastingTimeUnit.action),
          range: SpellRange(type: SpellRangeType.ranged, distanceFt: 60),
          components: SpellComponents(v: true),
          duration: SpellDuration(type: SpellDurationType.instant),
          description: LocalizedText({'pt-BR': 'Raio ígneo azulado.'}),
          classes: ['srd-5.1:class:wizard'],
          isCustom: true,
        ),
      );
      await devA.content.toggleFavorite('srd-5.1:spell:magic-missile');

      await devA.db.setSetting('theme_mode', 'dark');
      await devA.sync.markProfilePreferencesChanged();

      final pushReport = await devA.sync.syncAll(userId);
      expect(pushReport.pushedCount, greaterThanOrEqualTo(9));

      // Device B pulls everything from cloud
      final pullReport = await devB.sync.syncAll(userId);
      expect(pullReport.pulledCount, greaterThanOrEqualTo(9));

      expect((await devB.characters.getById('char-1'))?.name, 'Kael (v1)');
      expect(
        (await devB.campaigns.getById('camp-1'))?.name,
        'Coroa das Cinzas',
      );
      expect((await devB.campaigns.getSessions('camp-1')).length, 1);
      expect((await devB.campaigns.getNotes('camp-1')).length, 1);
      expect(
        (await devB.advisors.getById('adv-1'))?.title,
        'Build de Guerreiro',
      );
      expect(
        (await devB.adventures.getById('adv-game-1'))?.title,
        'Ruínas do Norte',
      );
      expect((await devB.memories.getByScope('camp-1')).length, 1);
      expect(
        (await devB.content.getPackSpells(ContentRepository.myContentPackId))
            .map((s) => s.id),
        contains('my-content:spell:chama-azul'),
      );
      expect(
        await devB.content.getFavoriteIds(),
        contains('srd-5.1:spell:magic-missile'),
      );
      expect(await devB.db.getSetting('theme_mode'), 'dark');

      // Device B updates char-1 with newer timestamp (t2 > t1); Device A should receive v2
      await devB.characters.save(
        _makeChar('char-1', 'Kael (v2)', t2),
        summary: 'Humano · Guerreiro 1',
      );
      await devB.sync.syncAll(userId);
      await devA.sync.syncAll(userId);

      expect((await devA.characters.getById('char-1'))?.name, 'Kael (v2)');
    },
  );

  test(
    'deletion tombstones propagate across devices and do not resurrect',
    () async {
      final backend = FakeCloudSyncBackend();
      final devA = await _DeviceHarness.create(backend);
      final devB = await _DeviceHarness.create(backend);
      addTearDown(() async {
        await devA.close();
        await devB.close();
      });

      final t1 = DateTime.utc(2026, 12, 1, 10, 0);
      await devA.characters.save(
        _makeChar('char-del', 'Lyra', t1),
        summary: 'Humano · Guerreiro 1',
      );
      await devA.advisors.save(
        AdvisorThreadDocument(
          id: 'adv-del',
          title: 'Consulta temporária',
          messages: const [],
          updatedAt: t1,
        ),
      );
      await devA.sync.syncAll(userId);
      await devB.sync.syncAll(userId);

      expect(await devB.characters.getById('char-del'), isNotNull);
      expect(await devB.advisors.getById('adv-del'), isNotNull);

      // Delete on Device A and sync
      await devA.characters.delete('char-del');
      await devA.advisors.delete('adv-del');
      final reportA = await devA.sync.syncAll(userId);
      expect(reportA.pushedCount, greaterThanOrEqualTo(2));

      // Device B syncs and removes local copies without re-uploading them
      final reportB = await devB.sync.syncAll(userId);
      expect(reportB.deletedCount, greaterThanOrEqualTo(2));
      expect(await devB.characters.getById('char-del'), isNull);
      expect(await devB.advisors.getById('adv-del'), isNull);

      // Extra roundtrip confirms no resurrection
      await devA.sync.syncAll(userId);
      await devB.sync.syncAll(userId);
      expect(await devA.characters.getById('char-del'), isNull);
      expect(await devB.characters.getById('char-del'), isNull);
    },
  );

  test(
    'BYOK API keys are never uploaded in profile preferences or tables',
    () async {
      final backend = FakeCloudSyncBackend();
      final dev = await _DeviceHarness.create(backend);
      addTearDown(dev.close);

      // Simulate even an unexpected secret setting key in local settings; only allowlisted prefs sync.
      await dev.db.setSetting('theme_mode', 'light');
      await dev.db.setSetting(
        'groq_api_key',
        'gsk_super_secret_should_not_sync',
      );
      await dev.sync.markProfilePreferencesChanged();

      await dev.sync.syncAll(userId);

      final serializedCloud =
          backend.profiles.toString() + backend.tables.toString();
      expect(serializedCloud.contains('gsk_super_secret'), isFalse);
      expect(serializedCloud.contains('groq_api_key'), isFalse);
      final prefs =
          backend.profiles[userId]?['preferences'] as Map<String, dynamic>?;
      expect(prefs?['theme_mode'], 'light');
    },
  );

  testWidgets(
    'AccountScreen supports sign in, automatic sync, and sign out via fakes',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final backend = FakeCloudSyncBackend();
      final auth = FakeCloudAuthService();
      addTearDown(auth.dispose);

      await tester.runAsync(() async {
        await ContentRepository(db).ensureSeeded();
        await db.setSetting('onboarding_completed', 'true');
        await backend.upsertRows('characters', [
          {
            'user_id': 'user-1',
            'id': 'cloud-hero-1',
            'name': 'Arannis Nuvem',
            'summary': 'Elfo · Mago 1',
            'total_level': 1,
            'schema_version': 1,
            'document_json': _makeChar(
              'cloud-hero-1',
              'Arannis Nuvem',
              DateTime.utc(2026, 12, 7, 12),
            ).toJson(),
            'updated_at': DateTime.utc(2026, 12, 7, 12).toIso8601String(),
            'deleted_at': null,
          },
        ], onConflict: 'user_id,id');
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            contentSeedProvider.overrideWith((ref) async {}),
            cloudAuthServiceProvider.overrideWithValue(auth),
            cloudSyncBackendProvider.overrideWithValue(backend),
          ],
          child: const BromApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Open account screen from Home AppBar
      await tester.tap(find.byTooltip('Conta e sincronização na nuvem'));
      await tester.pumpAndSettle();

      expect(find.text('Modo offline ativo'), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'jogador@brom.app',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'senha123');
      await tester.tap(find.text('Entrar e sincronizar'));
      await tester.pumpAndSettle();

      expect(find.text('Conectado como jogador@brom.app'), findsOneWidget);
      final syncedHero = await tester.runAsync(
        () => CharacterRepository(db).getById('cloud-hero-1'),
      );
      expect(syncedHero?.name, 'Arannis Nuvem');

      // Sign out returns to guest form
      await tester.tap(find.text('Sair da conta'));
      await tester.pumpAndSettle();
      expect(find.text('Modo offline ativo'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    },
  );

  testWidgets(
    'OnboardingScreen allows sign in, syncs cloud data, and navigates to Home',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final backend = FakeCloudSyncBackend();
      final auth = FakeCloudAuthService();
      addTearDown(auth.dispose);

      await tester.runAsync(() async {
        await ContentRepository(db).ensureSeeded();
        await backend.upsertRows('characters', [
          {
            'user_id': 'user-1',
            'id': 'cloud-hero-onboarding',
            'name': 'Lyra Estrela',
            'summary': 'Elfa · Mago 1',
            'total_level': 1,
            'schema_version': 1,
            'document_json': _makeChar(
              'cloud-hero-onboarding',
              'Lyra Estrela',
              DateTime.utc(2026, 12, 8, 12),
            ).toJson(),
            'updated_at': DateTime.utc(2026, 12, 8, 12).toIso8601String(),
            'deleted_at': null,
          },
        ], onConflict: 'user_id,id');
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            contentSeedProvider.overrideWith((ref) async {}),
            cloudAuthServiceProvider.overrideWithValue(auth),
            cloudSyncBackendProvider.overrideWithValue(backend),
          ],
          child: const BromApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bem-vindo ao Brom'), findsOneWidget);
      expect(find.text('Continuar como convidado'), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'jogador@brom.app',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'senha123');
      await tester.tap(find.text('Entrar e sincronizar'));
      await tester.pumpAndSettle();

      expect(find.text('Início'), findsOneWidget);
      expect(find.text('Lyra Estrela'), findsOneWidget);
      final onboardingSaved = await tester.runAsync(
        () => db.getSetting('onboarding_completed'),
      );
      expect(onboardingSaved, 'true');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    },
  );

  testWidgets(
    'Restored cloud session skips OnboardingScreen and auto-syncs Home',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final backend = FakeCloudSyncBackend();
      final auth = FakeCloudAuthService(
        const CloudUser(id: 'user-1', email: 'jogador@brom.app'),
      );
      addTearDown(auth.dispose);

      await tester.runAsync(() async {
        await ContentRepository(db).ensureSeeded();
        await backend.upsertRows('characters', [
          {
            'user_id': 'user-1',
            'id': 'cloud-hero-restored',
            'name': 'Kael Restaurado',
            'summary': 'Humano · Guerreiro 1',
            'total_level': 1,
            'schema_version': 1,
            'document_json': _makeChar(
              'cloud-hero-restored',
              'Kael Restaurado',
              DateTime.utc(2026, 12, 8, 13),
            ).toJson(),
            'updated_at': DateTime.utc(2026, 12, 8, 13).toIso8601String(),
            'deleted_at': null,
          },
        ], onConflict: 'user_id,id');
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            contentSeedProvider.overrideWith((ref) async {}),
            cloudAuthServiceProvider.overrideWithValue(auth),
            cloudSyncBackendProvider.overrideWithValue(backend),
          ],
          child: const BromApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Início'), findsOneWidget);
      expect(find.text('Bem-vindo ao Brom'), findsNothing);
      expect(find.text('Kael Restaurado'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    },
  );
}

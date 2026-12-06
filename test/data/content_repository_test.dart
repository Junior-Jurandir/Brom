import 'dart:convert';

import 'package:brom/data/content/content_repository.dart';
import 'package:brom/data/db/app_database.dart';
import 'package:brom/features/compendium/presentation/compendium_filters.dart';
import 'package:content_model/content_model.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late ContentRepository repo;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = ContentRepository(db);
    await repo.ensureSeeded();
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'seeds 319 SRD 5.1 spells, 622 items, 9 races, 12 classes, 1 background',
    () async {
      final packs = await repo.watchPacks().first;
      expect(packs.map((p) => p.id), containsAll(['srd-5.1', 'my-content']));

      final spells = await repo.watchActiveSpells().first;
      expect(spells.length, 319);
      expect(spells.every((s) => (s.name.ptBr ?? '').isNotEmpty), isTrue);

      final items = await repo.watchActiveItems().first;
      expect(items.length, 622);
      final kits = items.where((i) => i.category == ItemCategory.pack).toList();
      expect(kits.length, 7);
      expect(kits.every((k) => k.packContents.isNotEmpty), isTrue);

      final fireball = spells.firstWhere(
        (s) => s.id == 'srd-5.1:spell:fireball',
      );
      expect(
        fireball.description.resolve().text,
        isNot(contains('foot-radius')),
      );

      final index = await repo.watchActiveContentIndex().first;
      expect(index.races.length, 9);
      expect(index.classes.length, 12);
      expect(index.backgrounds.length, 1);
      expect(index.spells.length, 319);
      expect(index.items.length, 622);
    },
  );

  test('searches accent-insensitively in pt-BR and EN', () async {
    final spells = await repo.watchActiveSpells().first;

    final byPt = const SpellFilterState(query: 'bola de fogo')
        .apply(spells, const {});
    expect(byPt.any((s) => s.id == 'srd-5.1:spell:fireball'), isTrue);

    final byEn = const SpellFilterState(query: 'fireball')
        .apply(spells, const {});
    expect(byEn.any((s) => s.id == 'srd-5.1:spell:fireball'), isTrue);

    final noAccent = const SpellFilterState(query: 'bolha acida')
        .apply(spells, const {});
    expect(noAccent.any((s) => s.id == 'srd-5.1:spell:acid-splash'), isTrue);
  });

  test(
    'disabling source hides its entries and re-enabling restores them',
    () async {
      await repo.setPackEnabled(ContentRepository.srdPackId, false);
      expect(await repo.watchActiveSpells().first, isEmpty);
      expect(await repo.watchActiveItems().first, isEmpty);

      await repo.setPackEnabled(ContentRepository.srdPackId, true);
      expect((await repo.watchActiveSpells().first).length, 319);
    },
  );

  test(
    'imports valid pack and rejects invalid JSON without writing (RF-FON-004)',
    () async {
      final badOutcome = await repo.importPackJson('{"format":"wrong"}');
      expect(badOutcome.isSuccess, isFalse);
      expect(badOutcome.errors, isNotEmpty);
      expect((await repo.watchPacks().first).length, 2);

      final validPack = jsonEncode({
        'format': 'brom.content_pack',
        'schemaVersion': 1,
        'id': 'mesa-norte',
        'name': 'Mesa Norte',
        'version': '1.0.0',
        'rulesVersion': 'srd-5.1',
        'catalogId': 'xge-2017',
        'entries': {
          'spells': [
            {
              'id': 'mesa-norte:spell:raio-gelido-local',
              'source': 'mesa-norte',
              'isCustom': true,
              'name': {'pt-BR': 'Raio Gélido Local'},
              'level': 1,
              'school': 'evocation',
              'castingTime': {'amount': 1, 'unit': 'action'},
              'range': {'type': 'ranged', 'distanceFt': 60},
              'components': {'v': true, 's': true},
              'duration': {'type': 'instant'},
              'description': {'pt-BR': 'Causam 2d8 de dano gélido.'},
              'tags': ['Personalizada'],
            },
          ],
          'items': <Object>[],
        },
      });

      final ok = await repo.importPackJson(validPack);
      expect(ok.isSuccess, isTrue);
      expect(ok.spellsCount, 1);

      final activeSpells = await repo.watchActiveSpells().first;
      expect(
        activeSpells.any((s) => s.id == 'mesa-norte:spell:raio-gelido-local'),
        isTrue,
      );

      await repo.deleteImportedPack('mesa-norte');
      final afterDelete = await repo.watchActiveSpells().first;
      expect(
        afterDelete.any((s) => s.id == 'mesa-norte:spell:raio-gelido-local'),
        isFalse,
      );
    },
  );

  test(
    'creates, duplicates, deletes custom content and toggles favorites',
    () async {
      final fireball = await repo.getSpellById('srd-5.1:spell:fireball');
      expect(fireball, isNotNull);

      final customSpell = await repo.duplicateSpellAsCustom(fireball!);
      expect(customSpell.isCustom, isTrue);
      expect(customSpell.source, ContentRepository.myContentPackId);
      expect(customSpell.tags, contains('Personalizada'));

      final addedFav = await repo.toggleFavorite(customSpell.id);
      expect(addedFav, isTrue);
      expect(await repo.watchFavoriteIds().first, contains(customSpell.id));

      await repo.deleteCustomSpell(customSpell.id);
      expect(await repo.getSpellById(customSpell.id), isNull);

      final savedItem = await repo.saveCustomItem(
        const ItemEntry(
          id: '',
          source: 'my-content',
          isCustom: true,
          name: LocalizedText({'pt-BR': 'Amuleto da Lareira'}),
          category: ItemCategory.wondrous,
          requiresAttunement: true,
          description: LocalizedText({'pt-BR': 'Mantém o portador aquecido.'}),
        ),
      );
      expect(savedItem.tags, contains('Personalizado'));
      await repo.deleteCustomItem(savedItem.id);
      expect(await repo.getItemById(savedItem.id), isNull);
    },
  );
}

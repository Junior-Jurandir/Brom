import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/data/content/content_repository.dart';
import 'package:brom/data/db/app_database.dart';
import 'package:content_model/content_model.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late ContentRepository contentRepo;
  late CharacterRepository charRepo;
  late ContentIndex index;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    contentRepo = ContentRepository(db);
    charRepo = CharacterRepository(db);
    await contentRepo.ensureSeeded();
    index = await contentRepo.watchActiveContentIndex().first;
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'saves, watches, builds summary, duplicates and deletes a character',
    () async {
      final now = DateTime.utc(2026, 2, 1);
      final doc = CharacterDocument(
        id: 'hero-1',
        name: 'Elowen',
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
        choices: const [
          CharacterChoice(
            origin: 'subrace',
            key: 'cantrip',
            values: ['srd-5.1:spell:fire-bolt'],
          ),
        ],
        state: const CharacterState(hpCurrent: 7),
        createdAt: now,
        updatedAt: now,
      );

      final summary = buildCharacterSummary(doc, index);
      expect(summary, 'Elfo (Alto Elfo) · Mago 1');

      await charRepo.save(doc, summary: summary);

      final list = await charRepo.watchAll().first;
      expect(list.length, 1);
      expect(list.first.id, 'hero-1');
      expect(list.first.name, 'Elowen');
      expect(list.first.summary, summary);
      expect(list.first.totalLevel, 1);

      final fetched = await charRepo.getById('hero-1');
      expect(fetched?.name, 'Elowen');
      expect(fetched?.choices.first.values, ['srd-5.1:spell:fire-bolt']);

      final watched = await charRepo.watchById('hero-1').first;
      expect(watched?.id, 'hero-1');

      final copy = await charRepo.duplicate('hero-1');
      expect(copy, isNotNull);
      expect(copy!.id, isNot('hero-1'));
      expect(copy.name, 'Elowen (Cópia)');
      expect(copy.choices, doc.choices);
      expect((await charRepo.watchAll().first).length, 2);

      await charRepo.delete('hero-1');
      expect(await charRepo.getById('hero-1'), isNull);
      expect((await charRepo.watchAll().first).length, 1);
    },
  );
}

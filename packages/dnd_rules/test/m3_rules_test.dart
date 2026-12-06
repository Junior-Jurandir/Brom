import 'dart:convert';
import 'dart:io';

import 'package:content_model/content_model.dart';
import 'package:dnd_rules/dnd_rules.dart';
import 'package:test/test.dart';

ContentIndex _loadSrdIndex() {
  final root = Directory.current.path.endsWith('dnd_rules')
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
  late ContentIndex content;

  setUpAll(() {
    content = _loadSrdIndex();
  });

  group('M3 XP & Advancement table', () {
    test('xpForLevel, xpForNextLevel and levelForXp match SRD 5.1', () {
      expect(xpForLevel(1), 0);
      expect(xpForLevel(2), 300);
      expect(xpForLevel(5), 6500);
      expect(xpForLevel(20), 355000);
      expect(xpForNextLevel(1), 300);
      expect(xpForNextLevel(20), isNull);
      expect(levelForXp(0), 1);
      expect(levelForXp(299), 1);
      expect(levelForXp(300), 2);
      expect(levelForXp(6500), 5);
      expect(levelForXp(400000), 20);
    });
  });

  group('M3 Level-Up, Multiclass, Undo & Class Resources', () {
    test(
      'builds Cleric 3 / Wizard 2 via applyLevelUp, checks RF-MAG-020, and undoes level',
      () {
        final now = DateTime.utc(2026, 3, 1);
        var doc = CharacterDocument(
          id: 'c3w2',
          name: 'Aldric',
          raceRef: 'srd-5.1:race:human',
          backgroundRef: 'srd-5.1:background:acolyte',
          baseAbilities: const {
            Ability.str: 10,
            Ability.dex: 12,
            Ability.con: 14,
            Ability.intel: 14, // 15 w/ human -> >= 13 for Wizard
            Ability.wis: 15, // 16 w/ human -> >= 13 for Cleric
            Ability.cha: 8,
          },
          levels: const [ClassLevelEntry(classRef: 'srd-5.1:class:cleric')],
          subclasses: const {'srd-5.1:class:cleric': 'srd-5.1:subclass:life'},
          spells: const [
            CharacterSpellEntry(
              spellRef: 'srd-5.1:spell:bless',
              classRef: 'srd-5.1:class:cleric',
              prepared: true,
              alwaysPrepared: true,
            ),
            CharacterSpellEntry(
              spellRef: 'srd-5.1:spell:cure-wounds',
              classRef: 'srd-5.1:class:cleric',
              prepared: true,
              alwaysPrepared: true,
            ),
          ],
          state: const CharacterState(hpCurrent: 10),
          createdAt: now,
          updatedAt: now,
        );

        // Cleric 2 (gains Channel Divinity resource)
        doc = applyLevelUp(
          doc,
          content,
          classRef: 'srd-5.1:class:cleric',
          now: now,
        );
        // Cleric 3 (auto-gains Life Domain 2nd-circle spells)
        doc = applyLevelUp(
          doc,
          content,
          classRef: 'srd-5.1:class:cleric',
          now: now,
        );
        expect(
          doc.spells.any(
            (s) =>
                s.spellRef == 'srd-5.1:spell:spiritual-weapon' &&
                s.alwaysPrepared,
          ),
          isTrue,
        );

        // Multiclass into Wizard 1 -> Wizard 2 (unlocks Arcane Tradition Evocation)
        doc = applyLevelUp(
          doc,
          content,
          classRef: 'srd-5.1:class:wizard',
          now: now,
        );
        doc = applyLevelUp(
          doc,
          content,
          classRef: 'srd-5.1:class:wizard',
          chosenSubclassId: 'srd-5.1:subclass:evocation',
          now: now,
        );

        final sheet = computeSheet(doc, content);
        expect(sheet.totalLevel, 5);
        expect(sheet.spellSlots, {1: 4, 2: 3, 3: 2});
        expect(
          sheet.resources.map((r) => r.id),
          containsAll(['channel_divinity', 'arcane_recovery']),
        );

        // RF-MAG-020: Wizard 2 only sees 0 & 1st circle spells despite 3rd-circle slots
        final wizard = content.classById('srd-5.1:class:wizard')!;
        final wizardEligible = eligibleSpellsForClass(
          doc: doc,
          forClass: wizard,
          content: content,
        );
        expect(wizardEligible.every((s) => s.level <= 1), isTrue);
        expect(
          wizardEligible.any((s) => s.id == 'srd-5.1:spell:magic-missile'),
          isTrue,
        );

        // Undo Wizard 2 removes subclass & restores totalLevel = 4
        final undone = undoLastLevel(doc, content, now: now)!;
        expect(undone.levels.length, 4);
        expect(undone.subclasses.containsKey('srd-5.1:class:wizard'), isFalse);
      },
    );

    test(
      'tracks resources on short/long rest, conditions, exhaustion, death saves, spells and inventory',
      () {
        final now = DateTime.utc(2026, 3, 2);
        var doc = CharacterDocument(
          id: 'res-test',
          name: 'Kael',
          raceRef: 'srd-5.1:race:dragonborn',
          baseAbilities: const {
            Ability.str: 16,
            Ability.dex: 12,
            Ability.con: 14,
            Ability.intel: 10,
            Ability.wis: 10,
            Ability.cha: 10,
          },
          levels: const [
            ClassLevelEntry(classRef: 'srd-5.1:class:fighter'),
            ClassLevelEntry(classRef: 'srd-5.1:class:fighter'),
          ],
          state: const CharacterState(hpCurrent: 18),
          createdAt: now,
          updatedAt: now,
        );

        final sheet = computeSheet(doc, content);
        expect(
          sheet.resources.map((r) => r.id),
          containsAll(['second_wind', 'action_surge', 'breath_weapon']),
        );

        doc = spendResource(doc, 'second_wind', 1, now: now);
        doc = spendResource(doc, 'breath_weapon', 1, now: now);
        expect(doc.state.resourcesSpent['second_wind'], 1);

        // Short rest restores short-rest resources
        doc = shortRest(doc, sheet, content, now: now);
        expect(doc.state.resourcesSpent['second_wind'], isNull);
        expect(doc.state.resourcesSpent['breath_weapon'], isNull);

        // Conditions, Exhaustion, Inspiration & Death Saves
        doc = toggleCondition(doc, Condition.poisoned, now: now);
        expect(doc.state.conditions, contains(Condition.poisoned));
        doc = toggleCondition(doc, Condition.poisoned, now: now);
        expect(doc.state.conditions, isEmpty);

        doc = setExhaustion(doc, 7, now: now);
        expect(doc.state.exhaustion, 6);
        doc = toggleInspiration(doc, now: now);
        expect(doc.state.inspiration, isTrue);
        doc = setDeathSaves(doc, successes: 2, failures: 1, now: now);
        expect(doc.state.deathSaveSuccesses, 2);
        expect(doc.state.deathSaveFailures, 1);

        // Long rest clears death saves and drops exhaustion 6 -> 5
        doc = longRest(doc, sheet, now: now);
        expect(doc.state.deathSaveSuccesses, 0);
        expect(doc.state.deathSaveFailures, 0);
        expect(doc.state.exhaustion, 5);

        // Inventory & Currency consolidation
        doc = addItemToInventory(
          doc,
          'srd-5.1:item:longsword',
          entryId: 'inv-1',
          qty: 1,
          now: now,
        );
        doc = updateInventoryEntry(
          doc,
          'inv-1',
          equipped: true,
          notes: 'Herança de família',
          now: now,
        );
        expect(doc.inventory.first.equipped, isTrue);
        expect(doc.inventory.first.notes, 'Herança de família');
        doc = removeInventoryEntry(doc, 'inv-1', now: now);
        expect(doc.inventory, isEmpty);

        final consolidated = consolidateCurrency(
          const Currency(cp: 125, sp: 15, gp: 2),
        );
        expect(consolidated, const Currency(gp: 4, sp: 7, cp: 5));
      },
    );
  });
}

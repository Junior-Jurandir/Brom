import 'dart:convert';
import 'dart:io';
import 'dart:math';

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

CharacterDocument _baseDoc({
  String id = 'char-1',
  String name = 'Aventureiro',
  String raceRef = 'srd-5.1:race:human',
  String? subraceRef,
  String? backgroundRef = 'srd-5.1:background:acolyte',
  Map<Ability, int>? baseAbilities,
  List<ClassLevelEntry> levels = const [
    ClassLevelEntry(classRef: 'srd-5.1:class:fighter'),
  ],
  Map<String, String> subclasses = const {},
  List<CharacterChoice> choices = const [],
  List<CharacterSpellEntry> spells = const [],
  List<InventoryItemEntry> inventory = const [],
  Currency currency = const Currency(),
  int hpCurrent = 12,
  int exhaustion = 0,
}) {
  final now = DateTime.utc(2026, 1, 1);
  return CharacterDocument(
    id: id,
    name: name,
    raceRef: raceRef,
    subraceRef: subraceRef,
    backgroundRef: backgroundRef,
    baseAbilities:
        baseAbilities ??
        const {
          Ability.str: 15,
          Ability.dex: 14,
          Ability.con: 13,
          Ability.intel: 12,
          Ability.wis: 10,
          Ability.cha: 8,
        },
    levels: levels,
    subclasses: subclasses,
    choices: choices,
    spells: spells,
    inventory: inventory,
    currency: currency,
    state: CharacterState(hpCurrent: hpCurrent, exhaustion: exhaustion),
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  late ContentIndex content;

  setUpAll(() {
    content = _loadSrdIndex();
  });

  group('All 12 SRD 5.1 classes at level 1', () {
    test('computes valid level 1 sheet for every SRD class', () {
      expect(content.classes.length, 12);
      for (final cls in content.classes.values) {
        final sub = cls.subclassLevel == 1 && cls.subclasses.isNotEmpty
            ? {cls.id: cls.subclasses.first.id}
            : const <String, String>{};
        final doc = _baseDoc(
          levels: [ClassLevelEntry(classRef: cls.id)],
          subclasses: sub,
        );
        final sheet = computeSheet(doc, content);
        expect(sheet.totalLevel, 1, reason: cls.id);
        expect(sheet.proficiencyBonus, 2, reason: cls.id);
        expect(sheet.hpMax.total, greaterThan(0), reason: cls.id);
        expect(
          sheet.armorClass.total,
          greaterThanOrEqualTo(10),
          reason: cls.id,
        );
        expect(
          sheet.savingThrowProficient.values.where((v) => v).length,
          2,
          reason: '${cls.id} should have 2 save proficiencies',
        );
      }
    });
  });

  group('SRD 5.1 Spellcasting & Multiclassing', () {
    test(
      'Cleric 3 / Wizard 2 has lvl 5 slots but restricts known/prepared spell level per class',
      () {
        final cleric = content.classById('srd-5.1:class:cleric')!;
        final wizard = content.classById('srd-5.1:class:wizard')!;
        final doc = _baseDoc(
          baseAbilities: const {
            Ability.str: 10,
            Ability.dex: 12,
            Ability.con: 14,
            Ability.intel: 16,
            Ability.wis: 16,
            Ability.cha: 8,
          },
          levels: const [
            ClassLevelEntry(classRef: 'srd-5.1:class:cleric'),
            ClassLevelEntry(classRef: 'srd-5.1:class:cleric'),
            ClassLevelEntry(classRef: 'srd-5.1:class:cleric'),
            ClassLevelEntry(classRef: 'srd-5.1:class:wizard'),
            ClassLevelEntry(classRef: 'srd-5.1:class:wizard'),
          ],
          subclasses: const {'srd-5.1:class:cleric': 'srd-5.1:subclass:life'},
        );

        final sheet = computeSheet(doc, content);
        expect(sheet.totalLevel, 5);
        expect(sheet.proficiencyBonus, 3);
        // Effective caster level = 3 + 2 = 5 -> 4 / 3 / 2 slots
        expect(sheet.spellSlots, {1: 4, 2: 3, 3: 2});

        // Cleric 3 can learn 2nd-level cleric spell (aid), NOT 3rd-level (revivify)
        final aid = content.spellById('srd-5.1:spell:aid')!;
        final revivify = content.spellById('srd-5.1:spell:revivify')!;
        expect(
          canLearnSpell(
            doc: doc,
            spell: aid,
            forClass: cleric,
            content: content,
          ),
          isNull,
        );
        expect(
          canLearnSpell(
            doc: doc,
            spell: revivify,
            forClass: cleric,
            content: content,
          )?.code,
          'spell_level_too_high',
        );

        // Wizard 2 can learn 1st-level wizard spell (magic-missile), NOT 2nd-level (misty-step)
        final magicMissile = content.spellById('srd-5.1:spell:magic-missile')!;
        final mistyStep = content.spellById('srd-5.1:spell:misty-step')!;
        expect(
          canLearnSpell(
            doc: doc,
            spell: magicMissile,
            forClass: wizard,
            content: content,
          ),
          isNull,
        );
        expect(
          canLearnSpell(
            doc: doc,
            spell: mistyStep,
            forClass: wizard,
            content: content,
          )?.code,
          'spell_level_too_high',
        );
      },
    );

    test(
      'Warlock 2 / Sorcerer 3 keeps Pact Magic separate and restores on short rest',
      () {
        final doc = _baseDoc(
          baseAbilities: const {
            Ability.str: 8,
            Ability.dex: 14,
            Ability.con: 14,
            Ability.intel: 10,
            Ability.wis: 12,
            Ability.cha: 16,
          },
          levels: const [
            ClassLevelEntry(classRef: 'srd-5.1:class:warlock'),
            ClassLevelEntry(classRef: 'srd-5.1:class:warlock'),
            ClassLevelEntry(classRef: 'srd-5.1:class:sorcerer'),
            ClassLevelEntry(classRef: 'srd-5.1:class:sorcerer'),
            ClassLevelEntry(classRef: 'srd-5.1:class:sorcerer'),
          ],
          subclasses: const {
            'srd-5.1:class:warlock': 'srd-5.1:subclass:fiend',
            'srd-5.1:class:sorcerer': 'srd-5.1:subclass:draconic',
          },
        );
        final sheet = computeSheet(doc, content);
        // Sorcerer 3 slots only (Warlock never mixes into Spellcasting table)
        expect(sheet.spellSlots, {1: 4, 2: 2});
        expect(sheet.pactSlots, 2);
        expect(sheet.pactSlotLevel, 1);

        final now = DateTime.utc(2026, 1, 2);
        final afterPact = spendSpellSlot(
          doc,
          sheet,
          1,
          preferPact: true,
          now: now,
        )!;
        final afterSorc = spendSpellSlot(afterPact, sheet, 2, now: now)!;
        expect(afterSorc.state.pactSlotsSpent, 1);
        expect(afterSorc.state.slotsSpent[2], 1);

        final rested = shortRest(afterSorc, sheet, content, now: now);
        expect(rested.state.pactSlotsSpent, 0);
        expect(rested.state.slotsSpent[2], 1);
      },
    );
  });

  group('AC formulas, armor, speed & dwarf', () {
    test('Barbarian Unarmored Defense allows shield (10 + DEX + CON + 2)', () {
      final doc = _baseDoc(
        raceRef: 'srd-5.1:race:elf',
        subraceRef: 'srd-5.1:subrace:high-elf', // +2 DEX, +1 INT
        baseAbilities: const {
          Ability.str: 14,
          Ability.dex: 14, // 16 (+3)
          Ability.con: 16, // +3
          Ability.intel: 8,
          Ability.wis: 10,
          Ability.cha: 10,
        },
        levels: const [ClassLevelEntry(classRef: 'srd-5.1:class:barbarian')],
        inventory: const [
          InventoryItemEntry(
            id: 'inv-shield',
            itemRef: 'srd-5.1:item:shield',
            equipped: true,
          ),
        ],
      );
      final sheet = computeSheet(doc, content);
      // 10 + 3 (DEX) + 3 (CON) + 2 (Shield) = 18
      expect(sheet.armorClass.total, 18);
    });

    test('Monk Unarmored Defense disallows shield and falls back cleanly', () {
      final base = _baseDoc(
        raceRef: 'srd-5.1:race:human', // +1 all -> DEX 16 (+3), WIS 16 (+3)
        baseAbilities: const {
          Ability.str: 10,
          Ability.dex: 15,
          Ability.con: 12,
          Ability.intel: 10,
          Ability.wis: 15,
          Ability.cha: 8,
        },
        levels: const [ClassLevelEntry(classRef: 'srd-5.1:class:monk')],
      );
      expect(computeSheet(base, content).armorClass.total, 16);

      final withShield = base.copyWith(
        inventory: const [
          InventoryItemEntry(
            id: 'inv-shield',
            itemRef: 'srd-5.1:item:shield',
            equipped: true,
          ),
        ],
      );
      // With shield, Monk loses 10+DEX+WIS -> 10 + 3 + 2 = 15
      expect(computeSheet(withShield, content).armorClass.total, 15);
    });

    test(
      'Draconic Sorcerer gains 13 + DEX AC and +1 HP per sorcerer level',
      () {
        final doc = _baseDoc(
          raceRef: 'srd-5.1:race:human', // DEX 15 -> 16 (+3), CON 13 -> 14 (+2)
          baseAbilities: const {
            Ability.str: 8,
            Ability.dex: 15,
            Ability.con: 13,
            Ability.intel: 10,
            Ability.wis: 10,
            Ability.cha: 15,
          },
          levels: const [
            ClassLevelEntry(classRef: 'srd-5.1:class:sorcerer'),
            ClassLevelEntry(classRef: 'srd-5.1:class:sorcerer'),
          ],
          subclasses: const {
            'srd-5.1:class:sorcerer': 'srd-5.1:subclass:draconic',
          },
        );
        final sheet = computeSheet(doc, content);
        expect(sheet.armorClass.total, 16); // 13 + 3
        // Level 1: 6+2=8, Level 2: 4+2=6, Draconic +2 => 16
        expect(sheet.hpMax.total, 16);
      },
    );

    test(
      'Heavy armor with low STR slows Elf by 10 ft but Dwarf ignores penalty',
      () {
        const chainMail = [
          InventoryItemEntry(
            id: 'inv-armor',
            itemRef: 'srd-5.1:item:chain-mail',
            equipped: true,
          ),
        ];
        final elf = _baseDoc(
          raceRef: 'srd-5.1:race:elf',
          subraceRef: 'srd-5.1:subrace:high-elf',
          baseAbilities: const {
            Ability.str: 10,
            Ability.dex: 14,
            Ability.con: 14,
            Ability.intel: 12,
            Ability.wis: 10,
            Ability.cha: 8,
          },
          inventory: chainMail,
        );
        expect(computeSheet(elf, content).speedFt.total, 20);
        expect(computeSheet(elf, content).armorClass.total, 16);

        final dwarf = elf.copyWith(
          raceRef: 'srd-5.1:race:dwarf',
          subraceRef: 'srd-5.1:subrace:hill-dwarf',
        );
        expect(computeSheet(dwarf, content).speedFt.total, 25);
      },
    );
  });

  group('HP, Exhaustion, Carrying Capacity & Rests', () {
    test(
      'Hill Dwarf +1 HP/lvl, min 1 HP/lvl with negative CON, retroactive CON, exhaustion 4',
      () {
        // Wizard lvl 2 with Human base CON 5 (+1 = 6, mod -2) vs CON 3 (mod -4 -> min 1/lvl)
        final frailWizard = _baseDoc(
          raceRef: 'srd-5.1:race:elf',
          subraceRef: 'srd-5.1:subrace:high-elf',
          baseAbilities: const {
            Ability.str: 8,
            Ability.dex: 10,
            Ability.con:
                3, // -4 mod -> d6(6-4=2 lvl1) + avg(4-4=0 -> clamped 1 lvl2) = 3
            Ability.intel: 15,
            Ability.wis: 10,
            Ability.cha: 8,
          },
          levels: const [
            ClassLevelEntry(classRef: 'srd-5.1:class:wizard'),
            ClassLevelEntry(classRef: 'srd-5.1:class:wizard'),
          ],
        );
        expect(computeSheet(frailWizard, content).hpMax.total, 3);

        // Hill Dwarf Fighter lvl 2 with base CON 12 (+2 race = 14, mod +2)
        final hillDwarf = _baseDoc(
          raceRef: 'srd-5.1:race:dwarf',
          subraceRef: 'srd-5.1:subrace:hill-dwarf',
          baseAbilities: const {
            Ability.str: 15,
            Ability.dex: 10,
            Ability.con: 12,
            Ability.intel: 8,
            Ability.wis: 13,
            Ability.cha: 8,
          },
          levels: const [
            ClassLevelEntry(classRef: 'srd-5.1:class:fighter'),
            ClassLevelEntry(classRef: 'srd-5.1:class:fighter'),
          ],
        );
        // Lvl 1: 10+2=12, Lvl 2: 6+2=8, Hill Dwarf +2 => 22
        expect(computeSheet(hillDwarf, content).hpMax.total, 22);

        // Retroactive CON bump (+2 -> +3) adds +2 HP => 24
        final higherCon = hillDwarf.copyWith(
          baseAbilities: {
            ...hillDwarf.baseAbilities,
            Ability.con: 14, // 16 (+3)
          },
        );
        expect(computeSheet(higherCon, content).hpMax.total, 24);

        // Exhaustion 4 halves hpMax (24 -> 12) and halves speed (25 -> 12)
        final exhausted = higherCon.copyWith(
          state: higherCon.state.copyWith(exhaustion: 4),
        );
        final exSheet = computeSheet(exhausted, content);
        expect(exSheet.hpMax.total, 12);
        expect(exSheet.speedFt.total, 12);
      },
    );

    test(
      'Carrying capacity includes coin weight and detects 4+ attunements',
      () {
        final doc = _baseDoc(
          raceRef: 'srd-5.1:race:elf', // no STR bonus -> STR 10 -> 150 lb cap
          baseAbilities: const {
            Ability.str: 10,
            Ability.dex: 14,
            Ability.con: 12,
            Ability.intel: 10,
            Ability.wis: 10,
            Ability.cha: 8,
          },
          currency: const Currency(gp: 5000), // 100 lb
          inventory: const [
            InventoryItemEntry(
              id: '1',
              itemRef: 'srd-5.1:item:chain-mail', // 55 lb
              attuned: true,
            ),
            InventoryItemEntry(
              id: '2',
              itemRef: 'srd-5.1:item:dagger',
              attuned: true,
            ),
            InventoryItemEntry(
              id: '3',
              itemRef: 'srd-5.1:item:dagger',
              attuned: true,
            ),
            InventoryItemEntry(
              id: '4',
              itemRef: 'srd-5.1:item:dagger',
              attuned: true,
            ),
          ],
        );
        final sheet = computeSheet(doc, content);
        expect(sheet.carryingCapacityLb, 150.0);
        expect(sheet.carriedWeightLb, closeTo(158.0, 0.01));
        expect(sheet.isEncumbered, isTrue);
        expect(sheet.attunedCount, 4);
        expect(
          sheet.issues.map((i) => i.code),
          containsAll(['encumbered', 'too_many_attunements']),
        );
      },
    );

    test(
      'Damage resistance, temp HP, healing, short rest, and long rest work per SRD 5.1',
      () {
        final doc = _baseDoc(
          raceRef: 'srd-5.1:race:tiefling', // fire resistance
          levels: const [
            ClassLevelEntry(classRef: 'srd-5.1:class:fighter'),
            ClassLevelEntry(classRef: 'srd-5.1:class:fighter'),
            ClassLevelEntry(classRef: 'srd-5.1:class:fighter'),
          ],
          hpCurrent: 20,
        );
        final sheet = computeSheet(doc, content);
        final now = DateTime.utc(2026, 1, 3);

        // Non-stacking temp HP (keep max)
        final withTemp = addTempHp(addTempHp(doc, 8, now: now), 5, now: now);
        expect(withTemp.state.hpTemp, 8);

        // Fire resistance halves 20 -> 10, temp absorbs 8, HP drops by 2 (20 -> 18)
        final dmg = applyDamage(
          withTemp,
          20,
          sheet,
          damageType: DamageType.fire,
          now: now,
        );
        expect(dmg.effectiveDamage, 10);
        expect(dmg.absorbedByTempHp, 8);
        expect(dmg.document.state.hpTemp, 0);
        expect(dmg.document.state.hpCurrent, 18);
        expect(dmg.instantDeath, isFalse);

        // Short rest with fixed seed spends 1d10 Hit Die
        final restedShort = shortRest(
          dmg.document,
          sheet,
          content,
          hitDiceToSpendByDie: const {10: 1},
          roller: DiceRoller(Random(1)),
          now: now,
        );
        expect(restedShort.state.hitDiceSpent['d10'], 1);
        expect(restedShort.state.hpCurrent, greaterThan(18));

        // Exhaustion + spent hit dice on Long Rest recovers max(1, 3 ~/ 2) = 1 HD
        final exhausted = restedShort.copyWith(
          state: restedShort.state.copyWith(
            exhaustion: 2,
            hitDiceSpent: const {'d10': 3},
          ),
        );
        final restedLong = longRest(exhausted, sheet, now: now);
        expect(restedLong.state.hpCurrent, sheet.hpMax.total);
        expect(restedLong.state.exhaustion, 1);
        expect(restedLong.state.hitDiceSpent['d10'], 2);
      },
    );

    test(
      'Dragonborn draconic ancestry sets resistance and Breath Weapon DC',
      () {
        final withoutAncestry = _baseDoc(raceRef: 'srd-5.1:race:dragonborn');
        expect(
          computeSheet(withoutAncestry, content).issues.map((i) => i.code),
          contains('pending_draconic_ancestry'),
        );

        final redDragonborn = withoutAncestry.copyWith(
          choices: const [
            CharacterChoice(
              origin: 'race',
              key: 'draconic_ancestry',
              values: ['red'],
            ),
          ],
        );
        final sheet = computeSheet(redDragonborn, content);
        expect(
          sheet.issues.map((i) => i.code),
          isNot(contains('pending_draconic_ancestry')),
        );
        expect(sheet.resistances, contains(DamageType.fire));
        // CON 13 -> +1, PB +2 => DC 11
        final breath = sheet.activeFeatures.firstWhere(
          (f) => f.id.startsWith('srd-5.1:trait:breath-weapon:red'),
        );
        expect(breath.description.resolve().text, contains('CD 11'));
        expect(breath.description.resolve().text, contains('2d6'));
      },
    );

    test('Custom background grants chosen skills, extras and feature', () {
      final doc = _baseDoc(
        backgroundRef: 'custom',
        choices: const [
          CharacterChoice(
            origin: 'background',
            key: 'skill',
            values: ['stealth', 'perception'],
          ),
          CharacterChoice(
            origin: 'background',
            key: 'language',
            values: ['Élfico'],
          ),
          CharacterChoice(
            origin: 'background',
            key: 'tool',
            values: ['Alaúde'],
          ),
          CharacterChoice(
            origin: 'background',
            key: 'custom_meta',
            values: [
              'Batedor da Fronteira',
              'Mapas Secretos',
              'Conhece rotas antigas.',
            ],
          ),
        ],
      );
      final sheet = computeSheet(doc, content);
      expect(
        sheet.skills[Skill.stealth]!.level,
        SkillProficiencyLevel.proficient,
      );
      expect(
        sheet.skills[Skill.perception]!.level,
        SkillProficiencyLevel.proficient,
      );
      expect(sheet.languages, contains('Élfico'));
      expect(sheet.proficiencies, contains('tool:Alaúde'));
      expect(
        sheet.activeFeatures.map((f) => f.name.resolve().text),
        contains('Mapas Secretos'),
      );
    });

    test(
      'Manual ability method supports up to 20 in freeMode and warns otherwise',
      () {
        final manualFree =
            _baseDoc(
              raceRef: 'srd-5.1:race:human',
              baseAbilities: const {
                Ability.str: 20,
                Ability.dex: 14,
                Ability.con: 12,
                Ability.intel: 10,
                Ability.wis: 10,
                Ability.cha: 8,
              },
              levels: const [
                ClassLevelEntry(classRef: 'srd-5.1:class:fighter'),
              ],
            ).copyWith(
              freeMode: true,
              abilityMethod: AbilityGenerationMethod.manual,
            );
        final freeSheet = computeSheet(manualFree, content);
        expect(freeSheet.abilities[Ability.str], greaterThanOrEqualTo(20));
        expect(
          freeSheet.abilityModifiers[Ability.str],
          greaterThanOrEqualTo(5),
        );
        expect(
          freeSheet.issues.where((i) => i.code == 'manual_requires_free_mode'),
          isEmpty,
        );

        final manualStrict = manualFree.copyWith(freeMode: false);
        final strictSheet = computeSheet(manualStrict, content);
        expect(
          strictSheet.issues.map((i) => i.code),
          contains('manual_requires_free_mode'),
        );
      },
    );
  });
}

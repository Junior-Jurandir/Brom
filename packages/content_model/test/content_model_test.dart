import 'dart:convert';

import 'package:content_model/content_model.dart';
import 'package:test/test.dart';

void main() {
  group('ContentRef', () {
    test('parses and serializes valid id', () {
      final ref = ContentRef.parse('srd-5.1:spell:fireball');
      expect(ref.packId, 'srd-5.1');
      expect(ref.type, 'spell');
      expect(ref.slug, 'fireball');
      expect(ref.toJson(), 'srd-5.1:spell:fireball');
    });

    test('throws FormatException on invalid id', () {
      expect(() => ContentRef.parse('invalid-id'), throwsFormatException);
      expect(() => ContentRef.parse('srd:spell:'), throwsFormatException);
    });

    test('slugifies English names deterministically', () {
      expect(ContentRef.slugify('Acid (vial)'), 'acid-vial');
      expect(ContentRef.slugify("Artificer's Lore"), 'artificer-s-lore');
    });
  });

  group('LocalizedText', () {
    test('prefers pt-BR and falls back to en with flag', () {
      const both = LocalizedText({'en': 'Fireball', 'pt-BR': 'Bola de Fogo'});
      final resolvedBoth = both.resolve();
      expect(resolvedBoth.text, 'Bola de Fogo');
      expect(resolvedBoth.isFallback, isFalse);

      const englishOnly = LocalizedText({'en': 'Aboleth'});
      final resolvedFallback = englishOnly.resolve();
      expect(resolvedFallback.text, 'Aboleth');
      expect(resolvedFallback.isFallback, isTrue);
    });
  });

  group('Currency', () {
    test('round-trip JSON and SRD conversions', () {
      const pouch = Currency(cp: 25, sp: 10, ep: 1, gp: 15, pp: 2);
      final json = pouch.toJson();
      final decoded = Currency.fromJson(json);

      expect(decoded, pouch);
      expect(decoded.totalCp, 3675);
      expect(decoded.weightLb, closeTo(1.06, 0.0001));
    });
  });

  group('SpellEntry & ItemEntry', () {
    test('round-trip SpellEntry JSON', () {
      const spell = SpellEntry(
        id: 'srd-5.1:spell:fireball',
        source: 'srd-5.1',
        name: LocalizedText({'en': 'Fireball', 'pt-BR': 'Bola de Fogo'}),
        level: 3,
        school: SpellSchool.evocation,
        castingTime: CastingTime(unit: CastingTimeUnit.action),
        range: SpellRange(type: SpellRangeType.ranged, distanceFt: 150),
        components: SpellComponents(
          v: true,
          s: true,
          m: true,
          material: 'guano de morcego',
        ),
        duration: SpellDuration(type: SpellDurationType.instant),
        classes: ['srd-5.1:class:sorcerer', 'srd-5.1:class:wizard'],
        description: LocalizedText({'pt-BR': 'Explosão de fogo.'}),
        higherLevels: LocalizedText({'pt-BR': '+1d6 por círculo.'}),
      );

      final decoded = SpellEntry.fromJson(
        jsonDecode(jsonEncode(spell.toJson())) as Map<String, dynamic>,
      );
      expect(decoded, spell);
      expect(decoded.components.formatShort(), 'V, S, M');
    });

    test('round-trip ItemEntry JSON', () {
      const sword = ItemEntry(
        id: 'srd-5.1:item:longsword',
        source: 'srd-5.1',
        name: LocalizedText({'en': 'Longsword', 'pt-BR': 'Espada Longa'}),
        category: ItemCategory.weapon,
        costCp: 1500,
        weightLb: 3.0,
        weapon: WeaponData(
          category: WeaponCategory.martial,
          kind: WeaponKind.melee,
          damageDice: '1d8',
          damageType: DamageType.slashing,
          versatileDice: '1d10',
          properties: ['Versátil'],
        ),
        description: LocalizedText({'pt-BR': 'Uma espada longa versátil.'}),
      );

      final decoded = ItemEntry.fromJson(
        jsonDecode(jsonEncode(sword.toJson())) as Map<String, dynamic>,
      );
      expect(decoded, sword);
    });
  });

  group('ContentPackValidator', () {
    test('accepts valid .brompack.json and overrides entry source', () {
      final raw = jsonEncode({
        'format': 'brom.content_pack',
        'schemaVersion': 1,
        'id': 'mesa-sul',
        'name': 'Mesa do Sul',
        'version': '1.0.0',
        'rulesVersion': 'srd-5.1',
        'entries': {
          'spells': [
            {
              'id': 'mesa-sul:spell:centelha',
              'source': 'outro',
              'isCustom': true,
              'name': {'pt-BR': 'Centelha'},
              'level': 0,
              'school': 'evocation',
              'castingTime': {'amount': 1, 'unit': 'action'},
              'range': {'type': 'ranged', 'distanceFt': 30},
              'components': {'v': true, 's': true},
              'duration': {'type': 'instant'},
              'description': {'pt-BR': 'Pequena faísca ígnea.'},
              'tags': ['Personalizada'],
            },
          ],
          'items': <Object>[],
        },
      });

      final result = ContentPackValidator.validateRawJson(raw);
      expect(result.isValid, isTrue);
      expect(result.document!.spells.single.source, 'mesa-sul');
    });

    test('rejects invalid JSON, wrong rulesVersion, and reserved ids', () {
      expect(ContentPackValidator.validateRawJson('{bad').isValid, isFalse);

      final reserved = ContentPackValidator.validateRawJson(
        jsonEncode({
          'format': 'brom.content_pack',
          'schemaVersion': 1,
          'id': 'srd-5.1',
          'name': 'Fake SRD',
          'version': '1.0.0',
          'rulesVersion': 'srd-5.2',
          'entries': {'spells': <Object>[], 'items': <Object>[]},
        }),
      );
      expect(reserved.isValid, isFalse);
      expect(reserved.errors.any((e) => e.contains('rulesVersion')), isTrue);
      expect(reserved.errors.any((e) => e.contains('reservado')), isTrue);
    });
  });

  group('TextNormalizer & UnitFormatter', () {
    test('normalizeForSearch removes accents and collapses spaces', () {
      expect(
        normalizeForSearch('  Bola  de Fogo · Ígneo / Ácido  '),
        'bola de fogo · igneo / acido',
      );
    });

    test('formats distances, weights, and costs per glossary', () {
      expect(formatDistanceFt(5, UnitSystem.metric), '1,5 m');
      expect(formatDistanceFt(30, UnitSystem.metric), '9 m');
      expect(formatDistanceFt(30, UnitSystem.imperial), '30 ft');

      expect(formatWeightLb(1.0, UnitSystem.metric), '0,5 kg');
      expect(formatWeightLb(3.0, UnitSystem.metric), '1,5 kg');
      expect(formatWeightLb(3.0, UnitSystem.imperial), '3 lb');

      expect(formatCostCp(1500), '15 PO');
      expect(formatCostCp(50), '1 PE');
      expect(formatCostCp(20), '2 PP');
      expect(formatCostCp(5), '5 PC');
    });
  });

  group('Race, Class, Background, CharacterDocument, ContentIndex', () {
    test('round-trip JSON for CharacterDocument and ContentIndex lookups', () {
      const race = RaceEntry(
        id: 'srd-5.1:race:elf',
        source: 'srd-5.1',
        name: LocalizedText({'en': 'Elf', 'pt-BR': 'Elfo'}),
        description: LocalizedText({'pt-BR': 'Ágil e longevo.'}),
        size: CreatureSize.medium,
        speedFt: 30,
        darkvisionFt: 60,
        abilityBonuses: {Ability.dex: 2},
        subraces: [
          SubraceEntry(
            id: 'srd-5.1:subrace:high-elf',
            raceId: 'srd-5.1:race:elf',
            source: 'srd-5.1',
            name: LocalizedText({'en': 'High Elf', 'pt-BR': 'Alto Elfo'}),
            description: LocalizedText({'pt-BR': 'Mente aguçada.'}),
            abilityBonuses: {Ability.intel: 1},
            cantripChoices: 1,
            cantripClassRef: 'srd-5.1:class:wizard',
          ),
        ],
      );

      const wizard = ClassEntry(
        id: 'srd-5.1:class:wizard',
        source: 'srd-5.1',
        name: LocalizedText({'en': 'Wizard', 'pt-BR': 'Mago'}),
        description: LocalizedText({'pt-BR': 'Estudioso arcano.'}),
        hitDie: 6,
        primaryAbilities: [Ability.intel],
        savingThrows: [Ability.intel, Ability.wis],
        skillChoicesCount: 2,
        skillChoicesFrom: [Skill.arcana, Skill.history],
        subclassLevel: 2,
        multiclass: MulticlassRequirements(
          anyOf: [
            {Ability.intel: 13},
          ],
        ),
        spellcasting: ClassSpellcasting(
          ability: Ability.intel,
          progression: SpellcastingProgression.full,
          preparation: SpellPreparationMode.spellbook,
          spellListClassId: 'srd-5.1:class:wizard',
        ),
      );

      const acolyte = BackgroundEntry(
        id: 'srd-5.1:background:acolyte',
        source: 'srd-5.1',
        name: LocalizedText({'en': 'Acolyte', 'pt-BR': 'Acólito'}),
        description: LocalizedText({'pt-BR': 'Servo do templo.'}),
        skillProficiencies: [Skill.insight, Skill.religion],
        languageChoices: 2,
        startingGoldGp: 15,
        featureName: LocalizedText({'pt-BR': 'Abrigo dos Fiéis'}),
        featureDescription: LocalizedText({'pt-BR': 'Apoio em templos.'}),
      );

      final doc = CharacterDocument(
        id: 'char-1',
        name: 'Elara',
        raceRef: race.id,
        subraceRef: race.subraces.first.id,
        backgroundRef: acolyte.id,
        abilityMethod: AbilityGenerationMethod.standardArray,
        baseAbilities: const {
          Ability.str: 8,
          Ability.dex: 14,
          Ability.con: 13,
          Ability.intel: 15,
          Ability.wis: 12,
          Ability.cha: 10,
        },
        levels: const [
          ClassLevelEntry(
            classRef: 'srd-5.1:class:wizard',
            hpMethod: HpRollMethod.max,
          ),
        ],
        state: const CharacterState(hpCurrent: 7),
        createdAt: DateTime.utc(2026, 12, 6),
        updatedAt: DateTime.utc(2026, 12, 6),
      );

      final decodedRace = RaceEntry.fromJson(
        jsonDecode(jsonEncode(race.toJson())) as Map<String, dynamic>,
      );
      final decodedClass = ClassEntry.fromJson(
        jsonDecode(jsonEncode(wizard.toJson())) as Map<String, dynamic>,
      );
      final decodedBg = BackgroundEntry.fromJson(
        jsonDecode(jsonEncode(acolyte.toJson())) as Map<String, dynamic>,
      );
      final decodedDoc = CharacterDocument.fromJson(
        jsonDecode(jsonEncode(doc.toJson())) as Map<String, dynamic>,
      );

      expect(decodedRace, race);
      expect(decodedClass, wizard);
      expect(decodedBg, acolyte);
      expect(decodedDoc, doc);

      final index = ContentIndex(
        races: [decodedRace],
        classes: [decodedClass],
        backgrounds: [decodedBg],
      );
      expect(index.subraceById('srd-5.1:subrace:high-elf')?.raceId, race.id);
    });

    test(
      'CampaignDocument, SessionLogDocument, CampaignNoteDocument round-trip JSON',
      () {
        final now = DateTime.utc(2026, 12, 6, 20);
        final campaign = CampaignDocument(
          id: 'camp-1',
          name: 'A Mina Perdida',
          synopsis: 'Explorando ruínas antigas.',
          gmName: 'Jurandir',
          sources: const ['srd-5.1'],
          status: CampaignStatus.active,
          characterIds: const ['char-1'],
          createdAt: now,
          updatedAt: now,
        );
        final session = SessionLogDocument(
          id: 'sess-1',
          campaignId: campaign.id,
          number: 1,
          date: now,
          title: 'Emboscada na Estrada',
          summary: 'O grupo salvou a caravana.',
          xpAwarded: 300,
          currencyAwarded: const Currency(gp: 50),
          loot: const [
            SessionLootEntry(
              itemRef: 'srd-5.1:item:dagger',
              label: 'Adaga',
              qty: 2,
            ),
          ],
          createdAt: now,
          updatedAt: now,
        );
        final note = CampaignNoteDocument(
          id: 'note-1',
          campaignId: campaign.id,
          kind: CampaignNoteKind.quest,
          title: 'Encontrar Gundren',
          body: 'Seguir os rastros até o esconderijo.',
          questStatus: QuestStatus.open,
          tags: const ['missão', 'phandalin'],
          createdAt: now,
          updatedAt: now,
        );

        expect(
          CampaignDocument.fromJson(
            jsonDecode(jsonEncode(campaign.toJson())) as Map<String, dynamic>,
          ),
          campaign,
        );
        expect(
          SessionLogDocument.fromJson(
            jsonDecode(jsonEncode(session.toJson())) as Map<String, dynamic>,
          ),
          session,
        );
        expect(
          CampaignNoteDocument.fromJson(
            jsonDecode(jsonEncode(note.toJson())) as Map<String, dynamic>,
          ),
          note,
        );
      },
    );
  });
}

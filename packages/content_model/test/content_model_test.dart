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
}

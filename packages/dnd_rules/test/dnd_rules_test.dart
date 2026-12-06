import 'dart:math';

import 'package:content_model/content_model.dart';
import 'package:dnd_rules/dnd_rules.dart';
import 'package:test/test.dart';

void main() {
  group('Core SRD 5.1 formulas', () {
    test('abilityModifier matches SRD 5.1 table (Using Ability Scores)', () {
      expect(abilityModifier(1), -5);
      expect(abilityModifier(8), -1);
      expect(abilityModifier(9), -1);
      expect(abilityModifier(10), 0);
      expect(abilityModifier(11), 0);
      expect(abilityModifier(15), 2);
      expect(abilityModifier(20), 5);
      expect(abilityModifier(24), 7);

      const expectedTable = [
        -5, -4, -4, -3, -3, -2, -2, -1, -1, 0, // 1..10
        0, 1, 1, 2, 2, 3, 3, 4, 4, 5, // 11..20
        5, 6, 6, 7, 7, 8, 8, 9, 9, 10, // 21..30
      ];
      for (var score = 1; score <= 30; score++) {
        expect(abilityModifier(score), expectedTable[score - 1]);
      }
    });

    test('proficiencyBonus matches SRD 5.1 levels 1..20', () {
      for (var lvl = 1; lvl <= 4; lvl++) {
        expect(proficiencyBonus(lvl), 2);
      }
      for (var lvl = 5; lvl <= 8; lvl++) {
        expect(proficiencyBonus(lvl), 3);
      }
      for (var lvl = 9; lvl <= 12; lvl++) {
        expect(proficiencyBonus(lvl), 4);
      }
      for (var lvl = 13; lvl <= 16; lvl++) {
        expect(proficiencyBonus(lvl), 5);
      }
      for (var lvl = 17; lvl <= 20; lvl++) {
        expect(proficiencyBonus(lvl), 6);
      }
      expect(() => proficiencyBonus(0), throwsRangeError);
      expect(() => proficiencyBonus(21), throwsRangeError);
    });

    test('pointBuyCost validates standard array and limits (27 pts)', () {
      final standardMap = {
        Ability.str: 15,
        Ability.dex: 14,
        Ability.con: 13,
        Ability.intel: 12,
        Ability.wis: 10,
        Ability.cha: 8,
      };
      expect(pointBuyCost(standardMap), 27);
      expect(isValidPointBuy(standardMap), isTrue);

      final overBudget = {
        Ability.str: 15,
        Ability.dex: 15,
        Ability.con: 15,
        Ability.intel: 8,
        Ability.wis: 8,
        Ability.cha: 8,
      };
      expect(pointBuyCost(overBudget), 27);

      final tooHigh = Map<Ability, int>.from(standardMap)..[Ability.cha] = 9;
      expect(pointBuyCost(tooHigh), 28);
      expect(isValidPointBuy(tooHigh), isFalse);

      final outOfRange = Map<Ability, int>.from(standardMap)
        ..[Ability.str] = 16;
      expect(isValidPointBuy(outOfRange), isFalse);
    });
  });

  group('DiceRoller', () {
    test('is deterministic with fixed seed', () {
      final rollerA = DiceRoller(Random(42));
      final rollerB = DiceRoller(Random(42));
      expect(rollerA.roll(5, 20), rollerB.roll(5, 20));
    });

    test('advantage and disadvantage cancel when both are set', () {
      final roller = DiceRoller(Random(7));
      final result = roller.rollD20(advantage: true, disadvantage: true);
      expect(result.rolls.length, 1);
      expect(result.advantage, isFalse);
      expect(result.disadvantage, isFalse);
    });
  });
}

import 'dart:math';

import 'package:content_model/content_model.dart';
import 'package:dnd_rules/src/computed_sheet.dart';
import 'package:dnd_rules/src/dice_roller.dart';
import 'package:dnd_rules/src/sheet_calculator.dart';

/// Result of applying damage to a character (tracks instant death per SRD 5.1).
class DamageOutcome {
  const DamageOutcome({
    required this.document,
    required this.effectiveDamage,
    required this.absorbedByTempHp,
    required this.instantDeath,
  });

  final CharacterDocument document;
  final int effectiveDamage;
  final int absorbedByTempHp;
  final bool instantDeath;
}

/// Applies [amount] damage (halved when [sheet.resistances] contains [damageType]).
/// Absorbs from temporary HP first, clamps current HP at 0, and detects instant death.
DamageOutcome applyDamage(
  CharacterDocument doc,
  int amount,
  ComputedSheet sheet, {
  DamageType? damageType,
  required DateTime now,
}) {
  if (amount <= 0) {
    return DamageOutcome(
      document: doc,
      effectiveDamage: 0,
      absorbedByTempHp: 0,
      instantDeath: false,
    );
  }

  final effective =
      (damageType != null && sheet.resistances.contains(damageType))
      ? amount ~/ 2
      : amount;

  final temp = doc.state.hpTemp;
  final absorbedByTemp = min(temp, effective);
  final newTemp = temp - absorbedByTemp;
  final overflow = effective - absorbedByTemp;
  final newHp = max(0, doc.state.hpCurrent - overflow);
  final remainingOverflow = max(0, overflow - doc.state.hpCurrent);
  final instantDeath = newHp == 0 && remainingOverflow >= sheet.hpMax.total;

  return DamageOutcome(
    document: doc.copyWith(
      state: doc.state.copyWith(hpCurrent: newHp, hpTemp: newTemp),
      updatedAt: now,
    ),
    effectiveDamage: effective,
    absorbedByTempHp: absorbedByTemp,
    instantDeath: instantDeath,
  );
}

/// Restores [amount] hit points up to `sheet.hpMax.total` and resets death saves
/// when returning above 0 HP.
CharacterDocument applyHealing(
  CharacterDocument doc,
  int amount,
  ComputedSheet sheet, {
  required DateTime now,
}) {
  if (amount <= 0) return doc;
  final newHp = min(sheet.hpMax.total, doc.state.hpCurrent + amount);
  final resetDeathSaves = doc.state.hpCurrent == 0 && newHp > 0;
  return doc.copyWith(
    state: doc.state.copyWith(
      hpCurrent: newHp,
      deathSaveSuccesses: resetDeathSaves ? 0 : doc.state.deathSaveSuccesses,
      deathSaveFailures: resetDeathSaves ? 0 : doc.state.deathSaveFailures,
    ),
    updatedAt: now,
  );
}

/// Grants [amount] temporary HP without stacking (keeps `max(current, amount)`).
CharacterDocument addTempHp(
  CharacterDocument doc,
  int amount, {
  required DateTime now,
}) {
  if (amount <= doc.state.hpTemp) return doc;
  return doc.copyWith(
    state: doc.state.copyWith(hpTemp: amount),
    updatedAt: now,
  );
}

/// Spends one spell slot of [circle] (1..9), choosing either Pact Magic or
/// standard Spellcasting slots. Returns `null` if no slot is available.
CharacterDocument? spendSpellSlot(
  CharacterDocument doc,
  ComputedSheet sheet,
  int circle, {
  bool preferPact = false,
  required DateTime now,
}) {
  final canUsePact =
      sheet.pactSlots > 0 &&
      circle <= sheet.pactSlotLevel &&
      doc.state.pactSlotsSpent < sheet.pactSlots;
  final totalStandard = sheet.spellSlots[circle] ?? 0;
  final spentStandard = doc.state.slotsSpent[circle] ?? 0;
  final canUseStandard = totalStandard > spentStandard;

  if (preferPact && canUsePact) {
    return doc.copyWith(
      state: doc.state.copyWith(pactSlotsSpent: doc.state.pactSlotsSpent + 1),
      updatedAt: now,
    );
  }
  if (canUseStandard) {
    final updatedSlots = Map<int, int>.from(doc.state.slotsSpent)
      ..[circle] = spentStandard + 1;
    return doc.copyWith(
      state: doc.state.copyWith(slotsSpent: updatedSlots),
      updatedAt: now,
    );
  }
  if (canUsePact) {
    return doc.copyWith(
      state: doc.state.copyWith(pactSlotsSpent: doc.state.pactSlotsSpent + 1),
      updatedAt: now,
    );
  }
  return null;
}

/// Performs a Short Rest (SRD 5.1 Resting -> Short Rest):
/// recovers Warlock Pact Magic slots and spends requested Hit Dice to heal.
CharacterDocument shortRest(
  CharacterDocument doc,
  ComputedSheet sheet,
  ContentIndex content, {
  Map<int, int> hitDiceToSpendByDie = const {},
  DiceRoller? roller,
  required DateTime now,
}) {
  final dice = roller ?? DiceRoller();
  final conMod = sheet.abilityModifiers[Ability.con] ?? 0;
  final spentMap = Map<String, int>.from(doc.state.hitDiceSpent);
  var healed = 0;

  for (final req in hitDiceToSpendByDie.entries) {
    final die = req.key;
    final requested = req.value;
    if (requested <= 0) continue;

    final dieKey = 'd$die';
    final totalForDie = sheet.hitDiceByDie[die] ?? 0;
    final alreadySpent = spentMap[dieKey] ?? 0;
    final available = max(0, totalForDie - alreadySpent);
    final toSpend = min(requested, available);

    for (var i = 0; i < toSpend; i++) {
      final roll = dice.rollDie(die);
      healed += max(0, roll + conMod);
    }
    if (toSpend > 0) {
      spentMap[dieKey] = alreadySpent + toSpend;
    }
  }

  final newHp = healed > 0
      ? min(sheet.hpMax.total, doc.state.hpCurrent + healed)
      : doc.state.hpCurrent;

  return doc.copyWith(
    state: doc.state.copyWith(
      hpCurrent: newHp,
      hitDiceSpent: spentMap,
      pactSlotsSpent: 0,
    ),
    updatedAt: now,
  );
}

/// Performs a Long Rest (SRD 5.1 Resting -> Long Rest):
/// restores full HP, clears temp HP and all spell slots, recovers half of total
/// Hit Dice (minimum 1), and reduces exhaustion by 1 if above 0.
CharacterDocument longRest(
  CharacterDocument doc,
  ComputedSheet sheet, {
  required DateTime now,
}) {
  final totalHitDice = sheet.hitDiceByDie.values.fold(0, (a, b) => a + b);
  var toRecover = max(1, totalHitDice ~/ 2);
  final spentMap = Map<String, int>.from(doc.state.hitDiceSpent);

  // Recover largest Hit Dice first when multiclassing.
  final keysBySize = spentMap.keys.toList()
    ..sort((a, b) {
      final da = int.tryParse(a.replaceFirst('d', '')) ?? 0;
      final db = int.tryParse(b.replaceFirst('d', '')) ?? 0;
      return db.compareTo(da);
    });

  for (final k in keysBySize) {
    if (toRecover <= 0) break;
    final spent = spentMap[k] ?? 0;
    if (spent <= 0) continue;
    final recovered = min(spent, toRecover);
    spentMap[k] = spent - recovered;
    toRecover -= recovered;
  }

  final nextExhaustion = doc.state.exhaustion > 0
      ? doc.state.exhaustion - 1
      : 0;

  return doc.copyWith(
    state: doc.state.copyWith(
      hpCurrent: sheet.hpMax.total,
      hpTemp: 0,
      hitDiceSpent: spentMap,
      slotsSpent: const {},
      pactSlotsSpent: 0,
      resourcesSpent: const {},
      deathSaveSuccesses: 0,
      deathSaveFailures: 0,
      exhaustion: nextExhaustion,
    ),
    updatedAt: now,
  );
}

/// Recomputes [sheet] with [computeSheet] for convenience after state mutations.
ComputedSheet recomputeAfterRest(CharacterDocument doc, ContentIndex content) =>
    computeSheet(doc, content);

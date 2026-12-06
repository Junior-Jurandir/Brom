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

  final updatedResources = Map<String, int>.from(doc.state.resourcesSpent);
  for (final res in sheet.resources) {
    if (res.recoverOnShortRest) {
      updatedResources.remove(res.id);
    }
  }

  return doc.copyWith(
    state: doc.state.copyWith(
      hpCurrent: newHp,
      hitDiceSpent: spentMap,
      pactSlotsSpent: 0,
      resourcesSpent: updatedResources,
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

/// Restores one spent spell slot of [circle] (or one Pact Magic slot).
CharacterDocument restoreSpellSlot(
  CharacterDocument doc,
  int circle, {
  bool isPact = false,
  required DateTime now,
}) {
  if (isPact) {
    if (doc.state.pactSlotsSpent <= 0) return doc;
    return doc.copyWith(
      state: doc.state.copyWith(pactSlotsSpent: doc.state.pactSlotsSpent - 1),
      updatedAt: now,
    );
  }
  final spent = doc.state.slotsSpent[circle] ?? 0;
  if (spent <= 0) return doc;
  final nextSlots = Map<int, int>.from(doc.state.slotsSpent)
    ..[circle] = spent - 1;
  return doc.copyWith(
    state: doc.state.copyWith(slotsSpent: nextSlots),
    updatedAt: now,
  );
}

/// Spends [amount] uses of a tracked [resourceId] up to [maxUses].
CharacterDocument spendResource(
  CharacterDocument doc,
  String resourceId,
  int maxUses, {
  int amount = 1,
  required DateTime now,
}) {
  final spent = doc.state.resourcesSpent[resourceId] ?? 0;
  final nextSpent = min(maxUses, spent + amount);
  if (nextSpent == spent) return doc;
  final nextMap = Map<String, int>.from(doc.state.resourcesSpent)
    ..[resourceId] = nextSpent;
  return doc.copyWith(
    state: doc.state.copyWith(resourcesSpent: nextMap),
    updatedAt: now,
  );
}

/// Restores [amount] uses of a tracked [resourceId] down to 0 spent.
CharacterDocument restoreResource(
  CharacterDocument doc,
  String resourceId, {
  int amount = 1,
  required DateTime now,
}) {
  final spent = doc.state.resourcesSpent[resourceId] ?? 0;
  final nextSpent = max(0, spent - amount);
  if (nextSpent == spent) return doc;
  final nextMap = Map<String, int>.from(doc.state.resourcesSpent)
    ..[resourceId] = nextSpent;
  return doc.copyWith(
    state: doc.state.copyWith(resourcesSpent: nextMap),
    updatedAt: now,
  );
}

/// Toggles an active [Condition] on [doc].
CharacterDocument toggleCondition(
  CharacterDocument doc,
  Condition condition, {
  required DateTime now,
}) {
  final list = List<Condition>.from(doc.state.conditions);
  if (list.contains(condition)) {
    list.remove(condition);
  } else {
    list.add(condition);
  }
  return doc.copyWith(
    state: doc.state.copyWith(conditions: list),
    updatedAt: now,
  );
}

/// Sets exhaustion level clamped between `0` and `6` (SRD 5.1 Exhaustion).
CharacterDocument setExhaustion(
  CharacterDocument doc,
  int level, {
  required DateTime now,
}) {
  final clamped = level.clamp(0, 6);
  return doc.copyWith(
    state: doc.state.copyWith(exhaustion: clamped),
    updatedAt: now,
  );
}

/// Toggles Heroic Inspiration on [doc].
CharacterDocument toggleInspiration(
  CharacterDocument doc, {
  required DateTime now,
}) {
  return doc.copyWith(
    state: doc.state.copyWith(inspiration: !doc.state.inspiration),
    updatedAt: now,
  );
}

/// Updates death saving throw counters (`0..3`).
CharacterDocument setDeathSaves(
  CharacterDocument doc, {
  int? successes,
  int? failures,
  required DateTime now,
}) {
  return doc.copyWith(
    state: doc.state.copyWith(
      deathSaveSuccesses: (successes ?? doc.state.deathSaveSuccesses).clamp(
        0,
        3,
      ),
      deathSaveFailures: (failures ?? doc.state.deathSaveFailures).clamp(0, 3),
    ),
    updatedAt: now,
  );
}

/// Links [spell] to [doc] attributed to [forClass] (`RF-MAG-020..022`).
CharacterDocument linkSpellToCharacter(
  CharacterDocument doc,
  SpellEntry spell,
  ClassEntry forClass, {
  bool? prepared,
  bool? inSpellbook,
  required DateTime now,
}) {
  final isBook =
      inSpellbook ??
      (forClass.spellcasting?.preparation == SpellPreparationMode.spellbook &&
          spell.level > 0);
  final isPrep =
      prepared ??
      (spell.level == 0 ||
          forClass.spellcasting?.preparation != SpellPreparationMode.prepared);

  final list = List<CharacterSpellEntry>.from(doc.spells);
  final idx = list.indexWhere(
    (e) => e.spellRef == spell.id && e.classRef == forClass.id,
  );
  if (idx >= 0) return doc;

  list.add(
    CharacterSpellEntry(
      spellRef: spell.id,
      classRef: forClass.id,
      prepared: isPrep,
      inSpellbook: isBook,
    ),
  );
  return doc.copyWith(spells: list, updatedAt: now);
}

/// Removes a linked spell from [doc] unless marked [alwaysPrepared].
CharacterDocument unlinkSpellFromCharacter(
  CharacterDocument doc,
  String spellRef,
  String classRef, {
  required DateTime now,
}) {
  final list = doc.spells
      .where(
        (e) =>
            !(e.spellRef == spellRef &&
                e.classRef == classRef &&
                !e.alwaysPrepared),
      )
      .toList();
  return doc.copyWith(spells: list, updatedAt: now);
}

/// Toggles `prepared` status for a non-`alwaysPrepared` spell.
CharacterDocument toggleSpellPrepared(
  CharacterDocument doc,
  String spellRef,
  String classRef, {
  required DateTime now,
}) {
  final list = doc.spells.map((e) {
    if (e.spellRef == spellRef && e.classRef == classRef && !e.alwaysPrepared) {
      return e.copyWith(prepared: !e.prepared);
    }
    return e;
  }).toList();
  return doc.copyWith(spells: list, updatedAt: now);
}

/// Adds an item to [doc.inventory] (merging quantity when notes are empty and
/// an entry with the same [itemRef] & empty notes already exists).
CharacterDocument addItemToInventory(
  CharacterDocument doc,
  String itemRef, {
  required String entryId,
  int qty = 1,
  String notes = '',
  required DateTime now,
}) {
  final list = List<InventoryItemEntry>.from(doc.inventory);
  if (notes.trim().isEmpty) {
    final existingIdx = list.indexWhere(
      (e) => e.itemRef == itemRef && e.notes.trim().isEmpty,
    );
    if (existingIdx >= 0) {
      list[existingIdx] = list[existingIdx].copyWith(
        qty: list[existingIdx].qty + qty,
      );
      return doc.copyWith(inventory: list, updatedAt: now);
    }
  }
  list.add(
    InventoryItemEntry(
      id: entryId,
      itemRef: itemRef,
      qty: max(1, qty),
      notes: notes.trim(),
    ),
  );
  return doc.copyWith(inventory: list, updatedAt: now);
}

/// Updates quantity, equipped, attuned, or notes on an inventory entry.
CharacterDocument updateInventoryEntry(
  CharacterDocument doc,
  String entryId, {
  int? qty,
  bool? equipped,
  bool? attuned,
  String? notes,
  required DateTime now,
}) {
  final list = doc.inventory.map((e) {
    if (e.id != entryId) return e;
    return e.copyWith(
      qty: qty != null ? max(1, qty) : e.qty,
      equipped: equipped ?? e.equipped,
      attuned: attuned ?? e.attuned,
      notes: notes ?? e.notes,
    );
  }).toList();
  return doc.copyWith(inventory: list, updatedAt: now);
}

/// Removes an inventory entry by [entryId].
CharacterDocument removeInventoryEntry(
  CharacterDocument doc,
  String entryId, {
  required DateTime now,
}) {
  final list = doc.inventory.where((e) => e.id != entryId).toList();
  return doc.copyWith(inventory: list, updatedAt: now);
}

/// Consolidates coins up to GP/SP/CP (and optionally PP) per SRD 5.1 rates.
Currency consolidateCurrency(Currency c, {bool convertToPlatinum = false}) {
  var remaining = c.totalCp;
  var pp = 0;
  if (convertToPlatinum) {
    pp = remaining ~/ 1000;
    remaining %= 1000;
  }
  final gp = remaining ~/ 100;
  remaining %= 100;
  final sp = remaining ~/ 10;
  final cp = remaining % 10;
  return Currency(pp: pp, gp: gp, ep: 0, sp: sp, cp: cp);
}

/// Recomputes [sheet] with [computeSheet] for convenience after state mutations.
ComputedSheet recomputeAfterRest(CharacterDocument doc, ContentIndex content) =>
    computeSheet(doc, content);

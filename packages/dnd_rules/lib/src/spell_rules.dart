import 'package:content_model/content_model.dart';
import 'package:dnd_rules/src/core_formulas.dart';
import 'package:dnd_rules/src/rule_issue.dart';

/// Standard full-caster (and multiclass) spell slots by effective caster level 1..20
/// (SRD 5.1, Spellcasting & Multiclassing).
const List<List<int>> _fullCasterSlotsTable = [
  [2, 0, 0, 0, 0, 0, 0, 0, 0], // 1
  [3, 0, 0, 0, 0, 0, 0, 0, 0], // 2
  [4, 2, 0, 0, 0, 0, 0, 0, 0], // 3
  [4, 3, 0, 0, 0, 0, 0, 0, 0], // 4
  [4, 3, 2, 0, 0, 0, 0, 0, 0], // 5
  [4, 3, 3, 0, 0, 0, 0, 0, 0], // 6
  [4, 3, 3, 1, 0, 0, 0, 0, 0], // 7
  [4, 3, 3, 2, 0, 0, 0, 0, 0], // 8
  [4, 3, 3, 3, 1, 0, 0, 0, 0], // 9
  [4, 3, 3, 3, 2, 0, 0, 0, 0], // 10
  [4, 3, 3, 3, 2, 1, 0, 0, 0], // 11
  [4, 3, 3, 3, 2, 1, 0, 0, 0], // 12
  [4, 3, 3, 3, 2, 1, 1, 0, 0], // 13
  [4, 3, 3, 3, 2, 1, 1, 0, 0], // 14
  [4, 3, 3, 3, 2, 1, 1, 1, 0], // 15
  [4, 3, 3, 3, 2, 1, 1, 1, 0], // 16
  [4, 3, 3, 3, 2, 1, 1, 1, 1], // 17
  [4, 3, 3, 3, 3, 1, 1, 1, 1], // 18
  [4, 3, 3, 3, 3, 2, 1, 1, 1], // 19
  [4, 3, 3, 3, 3, 2, 2, 1, 1], // 20
];

/// Converts a 1-based spell slot row (1..9) into a sparse `{level: count}` map.
Map<int, int> slotsForEffectiveCasterLevel(int effectiveLevel) {
  if (effectiveLevel < 1) return const {};
  final clamped = effectiveLevel > 20 ? 20 : effectiveLevel;
  final row = _fullCasterSlotsTable[clamped - 1];
  return {
    for (var i = 0; i < row.length; i++)
      if (row[i] > 0) i + 1: row[i],
  };
}

/// Computes total Spellcasting slots across [classLevels] (SRD 5.1 Multiclassing).
/// Pact Magic is intentionally excluded here because it tracks separately.
Map<int, int> computeSpellSlots(
  Map<String, int> classLevels,
  ContentIndex content,
) {
  final spellcastingClasses = <(ClassEntry, int)>[];
  for (final entry in classLevels.entries) {
    final cls = content.classById(entry.key);
    if (cls == null) continue;
    final sc = cls.spellcasting;
    if (sc == null ||
        sc.progression == SpellcastingProgression.none ||
        sc.progression == SpellcastingProgression.pact) {
      continue;
    }
    spellcastingClasses.add((cls, entry.value));
  }

  if (spellcastingClasses.isEmpty) return const {};

  if (spellcastingClasses.length == 1) {
    final (cls, lvl) = spellcastingClasses.first;
    final effective = switch (cls.spellcasting!.progression) {
      SpellcastingProgression.full => lvl,
      SpellcastingProgression.half => lvl < 2 ? 0 : (lvl + 1) ~/ 2,
      SpellcastingProgression.third => lvl < 3 ? 0 : (lvl + 2) ~/ 3,
      _ => 0,
    };
    return slotsForEffectiveCasterLevel(effective);
  }

  var effectiveSum = 0;
  for (final (cls, lvl) in spellcastingClasses) {
    effectiveSum += switch (cls.spellcasting!.progression) {
      SpellcastingProgression.full => lvl,
      SpellcastingProgression.half => lvl ~/ 2,
      SpellcastingProgression.third => lvl ~/ 3,
      _ => 0,
    };
  }
  return slotsForEffectiveCasterLevel(effectiveSum);
}

/// Computes Warlock Pact Magic `(slots, slotLevel)` for a given [warlockLevel].
({int slots, int slotLevel}) computePactMagic(
  ClassEntry warlockClass,
  int warlockLevel,
) {
  final sc = warlockClass.spellcasting;
  if (sc == null ||
      sc.progression != SpellcastingProgression.pact ||
      warlockLevel < 1) {
    return (slots: 0, slotLevel: 0);
  }
  final idx = (warlockLevel - 1).clamp(0, 19);
  final slots = idx < sc.pactSlots.length ? sc.pactSlots[idx] : 0;
  final slotLevel = idx < sc.pactSlotLevel.length ? sc.pactSlotLevel[idx] : 1;
  return (slots: slots, slotLevel: slotLevel);
}

/// Highest spell circle a character with [classLevel] levels in [cls] may
/// learn or prepare individually (ignores combined multiclass slot level).
int maxSpellLevelForClass(ClassEntry cls, int classLevel) {
  final sc = cls.spellcasting;
  if (sc == null || classLevel < 1) return 0;
  return switch (sc.progression) {
    SpellcastingProgression.none => 0,
    SpellcastingProgression.full => ((classLevel + 1) ~/ 2).clamp(1, 9),
    SpellcastingProgression.half =>
      classLevel < 2 ? 0 : ((classLevel + 3) ~/ 4).clamp(1, 5),
    SpellcastingProgression.third =>
      classLevel < 3 ? 0 : ((classLevel + 5) ~/ 6).clamp(1, 4),
    SpellcastingProgression.pact => computePactMagic(cls, classLevel).slotLevel,
  };
}

/// Allowed cantrips for [cls] at [classLevel].
int cantripsAllowedForClass(ClassEntry cls, int classLevel) {
  final sc = cls.spellcasting;
  if (sc == null || classLevel < 1 || sc.cantripsKnown.isEmpty) return 0;
  final idx = (classLevel - 1).clamp(0, sc.cantripsKnown.length - 1);
  return sc.cantripsKnown[idx];
}

/// Allowed known spells (for `known` casters like Bard/Ranger/Sorcerer/Warlock)
/// or initial spellbook count / null for `prepared` casters.
int? spellsKnownAllowedForClass(ClassEntry cls, int classLevel) {
  final sc = cls.spellcasting;
  if (sc == null || classLevel < 1) return null;
  if (sc.preparation == SpellPreparationMode.known &&
      sc.spellsKnown.isNotEmpty) {
    final idx = (classLevel - 1).clamp(0, sc.spellsKnown.length - 1);
    return sc.spellsKnown[idx];
  }
  if (sc.preparation == SpellPreparationMode.spellbook) {
    // SRD 5.1 Wizard: 6 1st-level spells at lvl 1 + 2 per level after 1st.
    return 6 + (classLevel - 1) * 2;
  }
  return null;
}

/// Maximum number of spells a `prepared` or `spellbook` class can prepare
/// per day (SRD 5.1: abilityModifier + classLevel, minimum 1; half for Paladin/Ranger).
int? preparedSpellLimit(
  ClassEntry cls,
  int classLevel,
  Map<Ability, int> finalAbilities,
) {
  final sc = cls.spellcasting;
  if (sc == null || classLevel < 1) return null;
  if (sc.preparation != SpellPreparationMode.prepared &&
      sc.preparation != SpellPreparationMode.spellbook) {
    return null;
  }
  if (sc.progression == SpellcastingProgression.half && classLevel < 2) {
    return 0;
  }
  final mod = abilityModifier(finalAbilities[sc.ability] ?? 10);
  final effectiveLvl = sc.progression == SpellcastingProgression.half
      ? classLevel ~/ 2
      : classLevel;
  final limit = mod + effectiveLvl;
  return limit < 1 ? 1 : limit;
}

/// Validates whether [doc] can legally add or prepare [spell] for [forClass]
/// under SRD 5.1 rules (Spellcasting & Multiclassing). Returns `null` if valid.
RuleIssue? canLearnSpell({
  required CharacterDocument doc,
  required SpellEntry spell,
  required ClassEntry forClass,
  required ContentIndex content,
  bool ignoreRules = false,
}) {
  if (ignoreRules || doc.freeMode) return null;

  final sc = forClass.spellcasting;
  if (sc == null || sc.progression == SpellcastingProgression.none) {
    return RuleIssue(
      code: 'class_not_spellcaster',
      severity: RuleSeverity.error,
      messagePtBr:
          '${forClass.name.resolve().text} não possui conjuração de magias.',
      stepHint: 'spells',
    );
  }

  final classLevel = doc.levels.where((l) => l.classRef == forClass.id).length;
  if (classLevel == 0) {
    return RuleIssue(
      code: 'class_not_on_character',
      severity: RuleSeverity.error,
      messagePtBr:
          'O personagem não possui níveis em ${forClass.name.resolve().text}.',
      stepHint: 'spells',
    );
  }

  // Spell list check (canonical slug or full class ID in spell.classes).
  final listSlug = sc.spellListClassId.split(':').last;
  final onList = spell.classes.any(
    (c) => c == sc.spellListClassId || c == listSlug,
  );
  if (!onList) {
    return RuleIssue(
      code: 'spell_not_on_class_list',
      severity: RuleSeverity.warning,
      messagePtBr:
          '${spell.name.resolve().text} não faz parte da lista de magias de '
          '${forClass.name.resolve().text}.',
      stepHint: 'spells',
    );
  }

  if (spell.level == 0) {
    if (cantripsAllowedForClass(forClass, classLevel) <= 0) {
      return RuleIssue(
        code: 'no_cantrips_at_level',
        severity: RuleSeverity.warning,
        messagePtBr:
            '${forClass.name.resolve().text} no nível $classLevel não possui truques.',
        stepHint: 'spells',
      );
    }
    return null;
  }

  final maxCircle = maxSpellLevelForClass(forClass, classLevel);
  if (spell.level > maxCircle) {
    return RuleIssue(
      code: 'spell_level_too_high',
      severity: RuleSeverity.warning,
      messagePtBr:
          '${spell.name.resolve().text} (${spell.level}º círculo) excede o '
          'círculo máximo ($maxCircleº) para ${forClass.name.resolve().text} nível $classLevel.',
      stepHint: 'spells',
    );
  }

  return null;
}

/// Filters [content.spells] down to spells [doc] can legally learn or prepare
/// for [forClass] (RF-MAG-020: enforces class list & isolated class circle).
List<SpellEntry> eligibleSpellsForClass({
  required CharacterDocument doc,
  required ClassEntry forClass,
  required ContentIndex content,
  bool ignoreRules = false,
}) {
  final eligible = <SpellEntry>[];
  for (final spell in content.spells.values) {
    final issue = canLearnSpell(
      doc: doc,
      spell: spell,
      forClass: forClass,
      content: content,
      ignoreRules: ignoreRules,
    );
    if (issue == null) {
      eligible.add(spell);
    }
  }
  eligible.sort((a, b) {
    final lvl = a.level.compareTo(b.level);
    if (lvl != 0) return lvl;
    return a.name.resolve().text.compareTo(b.name.resolve().text);
  });
  return eligible;
}

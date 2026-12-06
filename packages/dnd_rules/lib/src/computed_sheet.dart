import 'package:content_model/content_model.dart';
import 'package:dnd_rules/src/breakdown.dart';
import 'package:dnd_rules/src/rule_issue.dart';

/// Degree of proficiency applied to a skill check.
enum SkillProficiencyLevel { none, half, halfUp, proficient, expertise }

/// Computed details for one of the 18 skills.
class ComputedSkill {
  const ComputedSkill({
    required this.skill,
    required this.ability,
    required this.level,
    required this.bonus,
    required this.passive,
    required this.breakdown,
  });

  final Skill skill;
  final Ability ability;
  final SkillProficiencyLevel level;
  final int bonus;
  final int passive;
  final StatBreakdown breakdown;
}

/// Computed weapon or unarmed attack row for the Combat tab.
class ComputedAttack {
  const ComputedAttack({
    required this.name,
    this.itemRef,
    required this.toHit,
    required this.damageDice,
    required this.damageBonus,
    required this.damageType,
    this.properties = const [],
    this.notes = const [],
  });

  final String name;
  final String? itemRef;
  final int toHit;
  final String damageDice;
  final int damageBonus;
  final DamageType damageType;
  final List<String> properties;
  final List<String> notes;
}

/// Derived spellcasting metrics for a single spellcasting class.
class ComputedSpellcasting {
  const ComputedSpellcasting({
    required this.classId,
    required this.classNamePtBr,
    required this.ability,
    required this.spellSaveDc,
    required this.spellAttackBonus,
    required this.cantripsAllowed,
    this.spellsAllowed,
    this.preparedLimit,
    required this.isPrepared,
    required this.isSpellbook,
    required this.isPact,
  });

  final String classId;
  final String classNamePtBr;
  final Ability ability;
  final int spellSaveDc;
  final int spellAttackBonus;
  final int cantripsAllowed;
  final int? spellsAllowed;
  final int? preparedLimit;
  final bool isPrepared;
  final bool isSpellbook;
  final bool isPact;
}

/// Trackable class or racial feature resource with short/long rest recovery.
class ComputedResource {
  const ComputedResource({
    required this.id,
    required this.namePtBr,
    required this.maxUses,
    required this.recoverOnShortRest,
    required this.recoverOnLongRest,
  });

  final String id;
  final String namePtBr;
  final int maxUses;
  final bool recoverOnShortRest;
  final bool recoverOnLongRest;
}

/// Complete derived character sheet produced by [computeSheet].
/// Never persisted directly; always recomputed from [CharacterDocument] + [ContentIndex].
class ComputedSheet {
  const ComputedSheet({
    required this.totalLevel,
    required this.proficiencyBonus,
    required this.abilities,
    required this.abilityBreakdowns,
    required this.abilityModifiers,
    required this.savingThrows,
    required this.savingThrowProficient,
    required this.skills,
    required this.armorClass,
    required this.initiative,
    required this.speedFt,
    required this.hpMax,
    required this.hitDiceByDie,
    required this.passivePerception,
    required this.passiveInvestigation,
    required this.passiveInsight,
    required this.spellSlots,
    required this.pactSlots,
    required this.pactSlotLevel,
    required this.spellcastingByClass,
    required this.attacks,
    required this.activeFeatures,
    required this.proficiencies,
    required this.languages,
    required this.senses,
    required this.resistances,
    required this.carryingCapacityLb,
    required this.carriedWeightLb,
    required this.isEncumbered,
    required this.attunedCount,
    required this.attunedLimit,
    this.resources = const [],
    required this.issues,
  });

  final int totalLevel;
  final int proficiencyBonus;
  final Map<Ability, int> abilities;
  final Map<Ability, StatBreakdown> abilityBreakdowns;
  final Map<Ability, int> abilityModifiers;
  final Map<Ability, StatBreakdown> savingThrows;
  final Map<Ability, bool> savingThrowProficient;
  final Map<Skill, ComputedSkill> skills;
  final StatBreakdown armorClass;
  final StatBreakdown initiative;
  final StatBreakdown speedFt;
  final StatBreakdown hpMax;
  final Map<int, int> hitDiceByDie;
  final int passivePerception;
  final int passiveInvestigation;
  final int passiveInsight;
  final Map<int, int> spellSlots;
  final int pactSlots;
  final int pactSlotLevel;
  final Map<String, ComputedSpellcasting> spellcastingByClass;
  final List<ComputedAttack> attacks;
  final List<FeatureEntry> activeFeatures;
  final Set<String> proficiencies;
  final Set<String> languages;
  final Map<String, int> senses;
  final Set<DamageType> resistances;
  final double carryingCapacityLb;
  final double carriedWeightLb;
  final bool isEncumbered;
  final int attunedCount;
  final int attunedLimit;
  final List<ComputedResource> resources;
  final List<RuleIssue> issues;

  bool get hasPendingIssues =>
      issues.any((i) => i.severity != RuleSeverity.info);
}

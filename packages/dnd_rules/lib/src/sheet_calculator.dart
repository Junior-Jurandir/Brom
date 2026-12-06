import 'dart:math';

import 'package:content_model/content_model.dart';
import 'package:dnd_rules/src/breakdown.dart';
import 'package:dnd_rules/src/computed_sheet.dart';
import 'package:dnd_rules/src/core_formulas.dart';
import 'package:dnd_rules/src/multiclass_rules.dart';
import 'package:dnd_rules/src/rule_issue.dart';
import 'package:dnd_rules/src/spell_rules.dart';

/// Computes the complete derived sheet from persisted [doc] choices/state and
/// active [content] definitions (SRD 5.1 pure deterministic rules engine).
ComputedSheet computeSheet(CharacterDocument doc, ContentIndex content) {
  final issues = <RuleIssue>[];

  final race = content.raceById(doc.raceRef);
  if (race == null) {
    issues.add(
      RuleIssue(
        code: 'missing_race',
        severity: RuleSeverity.error,
        messagePtBr: 'Raça selecionada não encontrada (${doc.raceRef}).',
        stepHint: 'race',
      ),
    );
  }

  final subrace = doc.subraceRef != null
      ? content.subraceById(doc.subraceRef)
      : null;
  if (doc.subraceRef != null && subrace == null) {
    issues.add(
      RuleIssue(
        code: 'missing_subrace',
        severity: RuleSeverity.warning,
        messagePtBr: 'Sub-raça selecionada não encontrada (${doc.subraceRef}).',
        stepHint: 'race',
      ),
    );
  } else if (race != null && race.subraces.isNotEmpty && subrace == null) {
    issues.add(
      const RuleIssue(
        code: 'pending_subrace',
        severity: RuleSeverity.warning,
        messagePtBr: 'Escolha uma sub-raça para esta raça.',
        stepHint: 'race',
      ),
    );
  }

  final background = doc.backgroundRef != null
      ? content.backgroundById(doc.backgroundRef)
      : null;

  // Group class levels while preserving primary starting class order.
  final classOrder = <String>[];
  final classLevels = <String, int>{};
  for (final lvl in doc.levels) {
    if (!classLevels.containsKey(lvl.classRef)) {
      classOrder.add(lvl.classRef);
    }
    classLevels[lvl.classRef] = (classLevels[lvl.classRef] ?? 0) + 1;
  }

  if (doc.levels.isEmpty) {
    issues.add(
      const RuleIssue(
        code: 'missing_class',
        severity: RuleSeverity.error,
        messagePtBr: 'Escolha pelo menos 1 nível de classe.',
        stepHint: 'class',
      ),
    );
  }

  final totalLevel = doc.levels.length.clamp(1, 20);
  final pb = proficiencyBonus(totalLevel);

  // Validate multiclass prerequisites across all secondary classes.
  // First compute ability scores before/with racial + ASI so multiclass prereqs
  // reflect final ability scores per SRD 5.1.
  final activeFeatures = <_SourcedFeature>[];
  if (race != null) {
    for (final t in race.traits) {
      activeFeatures.add(_SourcedFeature(feature: t, origin: 'race'));
    }
  }
  if (subrace != null) {
    for (final t in subrace.traits) {
      activeFeatures.add(_SourcedFeature(feature: t, origin: 'subrace'));
    }
  }
  for (final classId in classOrder) {
    final cls = content.classById(classId);
    if (cls == null) {
      issues.add(
        RuleIssue(
          code: 'missing_class_def',
          severity: RuleSeverity.error,
          messagePtBr: 'Classe não encontrada ($classId).',
          stepHint: 'class',
        ),
      );
      continue;
    }
    final clsLvl = classLevels[classId]!;
    for (var l = 1; l <= clsLvl; l++) {
      final feats = cls.featuresByLevel[l] ?? const [];
      for (final f in feats) {
        activeFeatures.add(
          _SourcedFeature(feature: f, origin: classId, classLevel: clsLvl),
        );
      }
    }

    final subId = doc.subclasses[classId];
    final sub = subId != null ? content.subclassById(subId) : null;
    if (clsLvl >= cls.subclassLevel &&
        sub == null &&
        cls.subclasses.isNotEmpty) {
      issues.add(
        RuleIssue(
          code: 'pending_subclass',
          severity: RuleSeverity.warning,
          messagePtBr:
              'Escolha uma subclasse para ${cls.name.resolve().text} (nível $clsLvl).',
          stepHint: 'class',
        ),
      );
    }
    if (sub != null) {
      for (var l = 1; l <= clsLvl; l++) {
        final feats = sub.featuresByLevel[l] ?? const [];
        for (final f in feats) {
          activeFeatures.add(
            _SourcedFeature(feature: f, origin: classId, classLevel: clsLvl),
          );
        }
      }
    }
  }

  // 1. Abilities & Breakdown
  if (doc.abilityMethod == AbilityGenerationMethod.pointBuy && !doc.freeMode) {
    if (!isValidPointBuy(doc.baseAbilities)) {
      issues.add(
        const RuleIssue(
          code: 'invalid_point_buy',
          severity: RuleSeverity.warning,
          messagePtBr:
              'Compra de Pontos inválida (use valores entre 8 e 15 somando até 27 pontos).',
          stepHint: 'abilities',
        ),
      );
    }
  }
  if (doc.abilityMethod == AbilityGenerationMethod.manual && !doc.freeMode) {
    issues.add(
      const RuleIssue(
        code: 'manual_requires_free_mode',
        severity: RuleSeverity.warning,
        messagePtBr: 'O método Manual de atributos exige o Modo Livre ativado.',
        stepHint: 'abilities',
      ),
    );
  }

  final chosenRaceAbilityBonuses = _choiceValues(
    doc.choices,
    'race',
    'ability_bonus',
  );
  if (race != null &&
      race.abilityBonusChoices > 0 &&
      chosenRaceAbilityBonuses.length < race.abilityBonusChoices) {
    issues.add(
      RuleIssue(
        code: 'pending_race_ability',
        severity: RuleSeverity.warning,
        messagePtBr:
            'Escolha ${race.abilityBonusChoices - chosenRaceAbilityBonuses.length} '
            'bônus de atributo racial para ${race.name.resolve().text}.',
        stepHint: 'abilities',
      ),
    );
  }

  final abilities = <Ability, int>{};
  final abilityBreakdowns = <Ability, StatBreakdown>{};
  final abilityModifiers = <Ability, int>{};

  for (final ability in Ability.values) {
    final base = doc.baseAbilities[ability] ?? 10;
    final parts = <BreakdownPart>[BreakdownPart(label: 'Base', value: base)];
    var total = base;

    final raceBonus = race?.abilityBonuses[ability] ?? 0;
    if (raceBonus != 0) {
      total += raceBonus;
      parts.add(
        BreakdownPart(label: race!.name.resolve().text, value: raceBonus),
      );
    }

    final subBonus = subrace?.abilityBonuses[ability] ?? 0;
    if (subBonus != 0) {
      total += subBonus;
      parts.add(
        BreakdownPart(label: subrace!.name.resolve().text, value: subBonus),
      );
    }

    final racePickCount = chosenRaceAbilityBonuses
        .where((c) => c == ability.code)
        .length;
    if (racePickCount > 0) {
      if (race != null &&
          race.abilityBonusExcluded.contains(ability) &&
          !doc.freeMode) {
        issues.add(
          RuleIssue(
            code: 'invalid_race_ability_pick',
            severity: RuleSeverity.warning,
            messagePtBr:
                '${race.name.resolve().text} não pode escolher ${ability.shortPtBr} no bônus adicional.',
            stepHint: 'abilities',
          ),
        );
      }
      total += racePickCount;
      parts.add(BreakdownPart(label: 'Escolha racial', value: racePickCount));
    }

    // ASI choices
    for (final choice in doc.choices) {
      if (choice.key.startsWith('asi:')) {
        final asiCount = choice.values.where((v) => v == ability.code).length;
        if (asiCount > 0) {
          total += asiCount;
          parts.add(
            BreakdownPart(label: 'Incremento (${choice.key})', value: asiCount),
          );
        }
      }
    }

    // Feature abilityMaxBonus (e.g. Barbarian lvl 20 Primal Champion: +4 STR/CON, cap 24)
    var cap = 20;
    for (final sf in activeFeatures) {
      for (final eff in sf.feature.effects) {
        if (eff.kind == FeatureEffectKind.abilityMaxBonus &&
            eff.target == ability.code) {
          final bonus = eff.intValue ?? 0;
          total += bonus;
          cap = 20 + bonus;
          parts.add(
            BreakdownPart(label: sf.feature.name.resolve().text, value: bonus),
          );
        }
      }
    }

    final notes = <String>[];
    if (!doc.freeMode && total > cap) {
      notes.add('Acima do limite padrão ($cap), limitado a $cap.');
      total = cap;
    }

    abilities[ability] = total;
    abilityBreakdowns[ability] = StatBreakdown(
      total: total,
      parts: parts,
      notes: notes,
    );
    abilityModifiers[ability] = abilityModifier(total);
  }

  // Check multiclass prerequisites now that final abilities exist.
  if (classOrder.length > 1) {
    final firstClass = content.classById(classOrder.first);
    for (var i = 1; i < classOrder.length; i++) {
      final cls = content.classById(classOrder[i]);
      if (cls == null) continue;
      issues.addAll(
        canMulticlass(doc, cls, content, finalAbilities: abilities),
      );
      if (firstClass != null) {
        // Also validate starting class is checked when leaving it.
        // Handled cleanly inside canMulticlass.
      }
    }
  }

  // 2. Collect proficiencies, languages, senses, resistances, expertise.
  final proficiencies = <String>{};
  final skillProfs = <Skill>{};
  final skillExpertise = <Skill>{};
  final languages = <String>{};
  final senses = <String, int>{};
  final resistances = <DamageType>{};
  var hasHalfProficiency = false;
  var hasHeavyArmorSpeedIgnore = false;

  if (race != null) {
    proficiencies.addAll(race.proficiencies);
    languages.addAll(race.languages);
    if (race.darkvisionFt != null) {
      senses['darkvision'] = max(senses['darkvision'] ?? 0, race.darkvisionFt!);
    }
    for (final s in _choiceValues(doc.choices, 'race', 'skill')) {
      final parsed = _parseSkill(s);
      if (parsed != null) skillProfs.add(parsed);
    }
    final raceSkillsChosen = _choiceValues(doc.choices, 'race', 'skill');
    if (race.skillChoicesCount > 0 &&
        raceSkillsChosen.length < race.skillChoicesCount) {
      issues.add(
        RuleIssue(
          code: 'pending_race_skill',
          severity: RuleSeverity.warning,
          messagePtBr:
              'Escolha ${race.skillChoicesCount - raceSkillsChosen.length} perícia(s) racial(is).',
          stepHint: 'proficiencies',
        ),
      );
    }
    final raceLangsChosen = _choiceValues(doc.choices, 'race', 'language');
    languages.addAll(raceLangsChosen);
    if (race.languageChoices > 0 &&
        raceLangsChosen.length < race.languageChoices) {
      issues.add(
        RuleIssue(
          code: 'pending_race_language',
          severity: RuleSeverity.warning,
          messagePtBr:
              'Escolha ${race.languageChoices - raceLangsChosen.length} idioma(s) racial(is).',
          stepHint: 'proficiencies',
        ),
      );
    }
  }

  if (subrace != null) {
    proficiencies.addAll(subrace.proficiencies);
    languages.addAll(subrace.languages);
    final subLangsChosen = _choiceValues(doc.choices, 'subrace', 'language');
    languages.addAll(subLangsChosen);
    if (subrace.languageChoices > 0 &&
        subLangsChosen.length < subrace.languageChoices) {
      issues.add(
        RuleIssue(
          code: 'pending_subrace_language',
          severity: RuleSeverity.warning,
          messagePtBr:
              'Escolha ${subrace.languageChoices - subLangsChosen.length} idioma(s) da sub-raça.',
          stepHint: 'proficiencies',
        ),
      );
    }
    if (subrace.cantripChoices > 0 &&
        _choiceValues(doc.choices, 'subrace', 'cantrip').length <
            subrace.cantripChoices) {
      issues.add(
        const RuleIssue(
          code: 'pending_subrace_cantrip',
          severity: RuleSeverity.warning,
          messagePtBr: 'Escolha 1 truque da lista de Mago (Alto Elfo).',
          stepHint: 'proficiencies',
        ),
      );
    }
  }

  if (background != null) {
    skillProfs.addAll(background.skillProficiencies);
    proficiencies.addAll(background.toolProficiencies);
    final bgLangsChosen = _choiceValues(doc.choices, 'background', 'language');
    languages.addAll(bgLangsChosen);
    if (background.languageChoices > 0 &&
        bgLangsChosen.length < background.languageChoices) {
      issues.add(
        RuleIssue(
          code: 'pending_bg_language',
          severity: RuleSeverity.warning,
          messagePtBr:
              'Escolha ${background.languageChoices - bgLangsChosen.length} idioma(s) do antecedente.',
          stepHint: 'proficiencies',
        ),
      );
    }
  } else if (doc.backgroundRef == 'custom') {
    final bgSkills = _choiceValues(doc.choices, 'background', 'skill');
    for (final s in bgSkills) {
      final parsed = _parseSkill(s);
      if (parsed != null) skillProfs.add(parsed);
    }
    if (bgSkills.length < 2) {
      issues.add(
        const RuleIssue(
          code: 'pending_custom_bg_skills',
          severity: RuleSeverity.warning,
          messagePtBr: 'Escolha 2 perícias para o antecedente personalizado.',
          stepHint: 'background',
        ),
      );
    }
    final bgLangs = _choiceValues(doc.choices, 'background', 'language');
    final bgTools = _choiceValues(doc.choices, 'background', 'tool');
    languages.addAll(bgLangs);
    proficiencies.addAll(bgTools.map((t) => 'tool:$t'));
    if (bgLangs.length + bgTools.length < 2) {
      issues.add(
        const RuleIssue(
          code: 'pending_custom_bg_extras',
          severity: RuleSeverity.warning,
          messagePtBr:
              'Escolha 2 idiomas ou ferramentas para o antecedente personalizado.',
          stepHint: 'background',
        ),
      );
    }
    final meta = _choiceValues(doc.choices, 'background', 'custom_meta');
    final featName = meta.length > 1 ? meta[1].trim() : '';
    final featDesc = meta.length > 2 ? meta[2].trim() : '';
    if (featName.isNotEmpty) {
      activeFeatures.add(
        _SourcedFeature(
          origin: 'background',
          feature: FeatureEntry(
            id: 'custom:bg_feature',
            source: 'my-content',
            name: LocalizedText({'pt-BR': featName}),
            description: LocalizedText({
              'pt-BR': featDesc.isEmpty ? featName : featDesc,
            }),
          ),
        ),
      );
    }
  }

  if (doc.raceRef == 'srd-5.1:race:dragonborn') {
    final ancestryRaw = _choiceValues(
      doc.choices,
      'race',
      'draconic_ancestry',
    ).firstOrNull;
    final ancestry = draconicAncestryById(ancestryRaw);
    if (ancestry == null) {
      issues.add(
        const RuleIssue(
          code: 'pending_draconic_ancestry',
          severity: RuleSeverity.warning,
          messagePtBr:
              'Escolha sua Ancestralidade Dracônica para definir resistência e Arma de Sopro.',
          stepHint: 'race',
        ),
      );
    } else {
      resistances.add(ancestry.damageType);
      final conModForBreath = abilityModifiers[Ability.con] ?? 0;
      final breathDc = 8 + conModForBreath + pb;
      final breathDice = totalLevel >= 16
          ? '5d6'
          : totalLevel >= 11
          ? '4d6'
          : totalLevel >= 6
          ? '3d6'
          : '2d6';
      activeFeatures.add(
        _SourcedFeature(
          origin: 'race',
          feature: FeatureEntry(
            id: 'srd-5.1:trait:breath-weapon:${ancestry.id}',
            source: 'srd-5.1',
            name: LocalizedText({
              'pt-BR': 'Arma de Sopro (${ancestry.dragonPtBr})',
            }),
            description: LocalizedText({
              'pt-BR':
                  'Área: ${ancestry.breathShapePtBr}. Salvaguarda de ${ancestry.saveAbility.ptBr} (CD $breathDc): '
                  '$breathDice de dano ${ancestry.damageType.ptBr} em falha, ou metade em sucesso. Recarrega com descanso curto ou longo.',
            }),
          ),
        ),
      );
    }
  }

  // Starting class vs multiclass proficiencies
  for (var i = 0; i < classOrder.length; i++) {
    final classId = classOrder[i];
    final cls = content.classById(classId);
    if (cls == null) continue;
    if (i == 0) {
      proficiencies
        ..addAll(cls.armorProficiencies)
        ..addAll(cls.weaponProficiencies)
        ..addAll(cls.toolProficiencies);

      final chosenSkills = _choiceValues(doc.choices, classId, 'skill');
      for (final s in chosenSkills) {
        final parsed = _parseSkill(s);
        if (parsed != null) skillProfs.add(parsed);
      }
      if (cls.skillChoicesCount > 0 &&
          chosenSkills.length < cls.skillChoicesCount) {
        issues.add(
          RuleIssue(
            code: 'pending_class_skill',
            severity: RuleSeverity.warning,
            messagePtBr:
                'Escolha ${cls.skillChoicesCount - chosenSkills.length} perícia(s) para ${cls.name.resolve().text}.',
            stepHint: 'proficiencies',
          ),
        );
      }
    } else {
      proficiencies.addAll(cls.multiclass.proficienciesGained);
      final mcSkills = _choiceValues(doc.choices, classId, 'skill');
      for (final s in mcSkills) {
        final parsed = _parseSkill(s);
        if (parsed != null) skillProfs.add(parsed);
      }
    }

    final chosenTools = _choiceValues(doc.choices, classId, 'tool');
    proficiencies.addAll(chosenTools.map((t) => 'tool:$t'));
    if (i == 0 &&
        cls.toolChoicesCount > 0 &&
        chosenTools.length < cls.toolChoicesCount) {
      issues.add(
        RuleIssue(
          code: 'pending_class_tool',
          severity: RuleSeverity.warning,
          messagePtBr:
              'Escolha ${cls.toolChoicesCount - chosenTools.length} ferramenta(s) ou instrumento(s) para ${cls.name.resolve().text}.',
          stepHint: 'proficiencies',
        ),
      );
    }

    // Subclass bonus proficiencies
    final subId = doc.subclasses[classId];
    final sub = subId != null ? content.subclassById(subId) : null;
    if (sub != null) {
      proficiencies.addAll(sub.bonusProficiencies);
    }

    // Expertise choices (e.g., Rogue lvl 1 / Bard lvl 3)
    for (final exp in _choiceValues(doc.choices, classId, 'expertise')) {
      final parsed = _parseSkill(exp);
      if (parsed != null) skillExpertise.add(parsed);
    }
  }

  for (final sf in activeFeatures) {
    for (final eff in sf.feature.effects) {
      switch (eff.kind) {
        case FeatureEffectKind.proficiency:
          final t = eff.target;
          if (t != null) {
            if (t.startsWith('skill:')) {
              final parsed = _parseSkill(t);
              if (parsed != null) skillProfs.add(parsed);
            } else {
              proficiencies.add(t);
            }
          }
        case FeatureEffectKind.expertise:
          final parsed = _parseSkill(eff.target ?? '');
          if (parsed != null) skillExpertise.add(parsed);
        case FeatureEffectKind.halfProficiency:
          hasHalfProficiency = true;
        case FeatureEffectKind.sense:
          if (eff.target != null && eff.intValue != null) {
            senses[eff.target!] = max(senses[eff.target!] ?? 0, eff.intValue!);
          }
        case FeatureEffectKind.resistance:
          final dmg = _parseDamageType(eff.target);
          if (dmg != null) resistances.add(dmg);
        case FeatureEffectKind.heavyArmorSpeedIgnore:
          hasHeavyArmorSpeedIgnore = true;
        case FeatureEffectKind.acFormula:
        case FeatureEffectKind.acBonus:
        case FeatureEffectKind.speedBonus:
        case FeatureEffectKind.hpPerLevel:
        case FeatureEffectKind.savingThrowBonus:
        case FeatureEffectKind.attackBonus:
        case FeatureEffectKind.damageBonus:
        case FeatureEffectKind.abilityMaxBonus:
          break;
      }
    }
  }

  // 3. Saving Throws (starting class ONLY per SRD 5.1 Multiclassing)
  final startingClass = classOrder.isNotEmpty
      ? content.classById(classOrder.first)
      : null;
  final saveProfSet = startingClass?.savingThrows.toSet() ?? const <Ability>{};
  final magicSaveBonus = _sumEquippedMagicSaves(doc, content);

  final savingThrows = <Ability, StatBreakdown>{};
  final savingThrowProficient = <Ability, bool>{};
  for (final ability in Ability.values) {
    final isProf = saveProfSet.contains(ability);
    savingThrowProficient[ability] = isProf;
    final mod = abilityModifiers[ability]!;
    final parts = <BreakdownPart>[
      BreakdownPart(label: 'Modificador de ${ability.shortPtBr}', value: mod),
    ];
    var total = mod;
    if (isProf) {
      total += pb;
      parts.add(BreakdownPart(label: 'Proficiência', value: pb));
    }
    if (magicSaveBonus != 0) {
      total += magicSaveBonus;
      parts.add(BreakdownPart(label: 'Itens mágicos', value: magicSaveBonus));
    }
    for (final sf in activeFeatures) {
      for (final eff in sf.feature.effects) {
        if (eff.kind == FeatureEffectKind.savingThrowBonus &&
            (eff.target == null || eff.target == ability.code)) {
          final bonus = eff.intValue ?? 0;
          if (bonus != 0) {
            total += bonus;
            parts.add(
              BreakdownPart(
                label: sf.feature.name.resolve().text,
                value: bonus,
              ),
            );
          }
        }
      }
    }
    savingThrows[ability] = StatBreakdown(total: total, parts: parts);
  }

  // 4. Skills & Passive checks
  final skills = <Skill, ComputedSkill>{};
  for (final skill in Skill.values) {
    final mod = abilityModifiers[skill.defaultAbility]!;
    final parts = <BreakdownPart>[
      BreakdownPart(
        label: 'Modificador de ${skill.defaultAbility.shortPtBr}',
        value: mod,
      ),
    ];
    var bonus = mod;
    final SkillProficiencyLevel level;
    if (skillExpertise.contains(skill)) {
      level = SkillProficiencyLevel.expertise;
      bonus += pb * 2;
      parts.add(BreakdownPart(label: 'Especialização (2×BP)', value: pb * 2));
    } else if (skillProfs.contains(skill)) {
      level = SkillProficiencyLevel.proficient;
      bonus += pb;
      parts.add(BreakdownPart(label: 'Proficiência', value: pb));
    } else if (hasHalfProficiency) {
      level = SkillProficiencyLevel.half;
      final half = pb ~/ 2;
      bonus += half;
      parts.add(BreakdownPart(label: 'Versatilidade (½ BP)', value: half));
    } else {
      level = SkillProficiencyLevel.none;
    }

    final breakdown = StatBreakdown(total: bonus, parts: parts);
    skills[skill] = ComputedSkill(
      skill: skill,
      ability: skill.defaultAbility,
      level: level,
      bonus: bonus,
      passive: 10 + bonus,
      breakdown: breakdown,
    );
  }

  // 5. Armor Class, Initiative & Speed
  final equippedItems = <(InventoryItemEntry, ItemEntry)>[];
  for (final entry in doc.inventory) {
    if (!entry.equipped || entry.qty <= 0) continue;
    final item = content.itemById(entry.itemRef);
    if (item != null) equippedItems.add((entry, item));
  }

  final equippedArmors = equippedItems
      .where(
        (e) => e.$2.armor != null && e.$2.armor!.armorType != ArmorType.shield,
      )
      .toList();
  final equippedShields = equippedItems
      .where(
        (e) =>
            e.$2.category == ItemCategory.shield ||
            e.$2.armor?.armorType == ArmorType.shield,
      )
      .toList();

  if (equippedArmors.length > 1) {
    issues.add(
      const RuleIssue(
        code: 'multiple_armors_equipped',
        severity: RuleSeverity.warning,
        messagePtBr: 'Apenas uma armadura pode ser vestida por vez.',
        stepHint: 'inventory',
      ),
    );
  }
  if (equippedShields.length > 1) {
    issues.add(
      const RuleIssue(
        code: 'multiple_shields_equipped',
        severity: RuleSeverity.warning,
        messagePtBr: 'Apenas um escudo pode ser empunhado por vez.',
        stepHint: 'inventory',
      ),
    );
  }

  final primaryArmor = equippedArmors.isNotEmpty
      ? equippedArmors.first.$2
      : null;
  final primaryShield = equippedShields.isNotEmpty
      ? equippedShields.first.$2
      : null;
  final hasShield = primaryShield != null;

  if (primaryArmor != null &&
      !_isProficientWithArmor(primaryArmor.armor!.armorType, proficiencies)) {
    issues.add(
      RuleIssue(
        code: 'unproficient_armor',
        severity: RuleSeverity.warning,
        messagePtBr:
            'Sem proficiência com ${primaryArmor.name.resolve().text} '
            '(desvantagem em ataques/testes de FOR/DES e sem conjuração).',
        stepHint: 'inventory',
      ),
    );
  }
  if (primaryShield != null && !_isProficientWithShield(proficiencies)) {
    issues.add(
      const RuleIssue(
        code: 'unproficient_shield',
        severity: RuleSeverity.warning,
        messagePtBr: 'Sem proficiência com escudos.',
        stepHint: 'inventory',
      ),
    );
  }

  final dexMod = abilityModifiers[Ability.dex]!;
  final conMod = abilityModifiers[Ability.con]!;
  final wisMod = abilityModifiers[Ability.wis]!;

  // Determine highest legal base AC (formulas never stack in 5e).
  final acCandidates = <_AcCandidate>[];
  if (primaryArmor != null) {
    final armor = primaryArmor.armor!;
    final cappedDex = armor.dexCap == null
        ? dexMod
        : min(dexMod, armor.dexCap!);
    final armorMagicAc = primaryArmor.magicBonus?.ac ?? 0;
    acCandidates.add(
      _AcCandidate(
        baseTotal: armor.baseAc + cappedDex + armorMagicAc,
        allowShield: true,
        parts: [
          BreakdownPart(
            label: primaryArmor.name.resolve().text,
            value: armor.baseAc,
          ),
          if (cappedDex != 0)
            BreakdownPart(label: 'DES (limitada)', value: cappedDex),
          if (armorMagicAc != 0)
            BreakdownPart(
              label: 'Bônus mágico da armadura',
              value: armorMagicAc,
            ),
        ],
      ),
    );
  } else {
    acCandidates.add(
      _AcCandidate(
        baseTotal: 10 + dexMod,
        allowShield: true,
        parts: [
          const BreakdownPart(label: 'Base sem armadura', value: 10),
          if (dexMod != 0)
            BreakdownPart(label: 'Modificador de DES', value: dexMod),
        ],
      ),
    );
    for (final sf in activeFeatures) {
      for (final eff in sf.feature.effects) {
        if (eff.kind != FeatureEffectKind.acFormula) continue;
        if (eff.when == 'noArmorNoShield' && hasShield) continue;
        final eval = _evalAcFormula(
          eff.formula,
          dexMod: dexMod,
          conMod: conMod,
          wisMod: wisMod,
          featureLabel: sf.feature.name.resolve().text,
        );
        if (eval != null) {
          acCandidates.add(
            _AcCandidate(
              baseTotal: eval.$1,
              allowShield: eff.allowShield,
              parts: eval.$2,
            ),
          );
        }
      }
    }
  }

  final shieldBonus = hasShield
      ? (primaryShield.armor?.baseAc ?? 2) + (primaryShield.magicBonus?.ac ?? 0)
      : 0;

  // Choose candidate yielding the highest effective AC including allowed shield.
  _AcCandidate bestAc = acCandidates.first;
  int bestScore = bestAc.baseTotal + (bestAc.allowShield ? shieldBonus : 0);
  for (final candidate in acCandidates.skip(1)) {
    final score =
        candidate.baseTotal + (candidate.allowShield ? shieldBonus : 0);
    if (score > bestScore) {
      bestAc = candidate;
      bestScore = score;
    }
  }

  final acParts = <BreakdownPart>[...bestAc.parts];
  var acTotal = bestAc.baseTotal;
  if (hasShield && bestAc.allowShield) {
    acTotal += shieldBonus;
    acParts.add(
      BreakdownPart(
        label: primaryShield.name.resolve().text,
        value: shieldBonus,
      ),
    );
  }

  // Add non-armor, non-shield magic AC bonuses (e.g. Ring of Protection) & Defense fighting style.
  for (final (_, item) in equippedItems) {
    if (identical(item, primaryArmor) || identical(item, primaryShield)) {
      continue;
    }
    final bonus = item.magicBonus?.ac ?? 0;
    if (bonus != 0) {
      acTotal += bonus;
      acParts.add(BreakdownPart(label: item.name.resolve().text, value: bonus));
    }
  }
  for (final sf in activeFeatures) {
    for (final eff in sf.feature.effects) {
      if (eff.kind != FeatureEffectKind.acBonus) continue;
      if (eff.when == 'wearingArmor' && primaryArmor == null) continue;
      final bonus = eff.intValue ?? 0;
      if (bonus != 0) {
        acTotal += bonus;
        acParts.add(
          BreakdownPart(label: sf.feature.name.resolve().text, value: bonus),
        );
      }
    }
  }
  final armorClass = StatBreakdown(total: acTotal, parts: acParts);

  // Initiative
  final initParts = <BreakdownPart>[
    BreakdownPart(label: 'Modificador de DES', value: dexMod),
  ];
  var initTotal = dexMod;
  if (hasHalfProficiency) {
    final half = pb ~/ 2;
    initTotal += half;
    initParts.add(BreakdownPart(label: 'Versatilidade (½ BP)', value: half));
  }
  final initiative = StatBreakdown(total: initTotal, parts: initParts);

  // Speed
  final baseSpeed = race?.speedFt ?? 30;
  final speedParts = <BreakdownPart>[
    BreakdownPart(label: race?.name.resolve().text ?? 'Base', value: baseSpeed),
  ];
  final speedNotes = <String>[];
  var speedTotal = baseSpeed;
  for (final sf in activeFeatures) {
    for (final eff in sf.feature.effects) {
      if (eff.kind == FeatureEffectKind.speedBonus) {
        if (eff.when == 'noHeavyArmor' &&
            primaryArmor?.armor?.armorType == ArmorType.heavy) {
          continue;
        }
        final bonus = eff.intValue ?? 0;
        if (bonus != 0) {
          speedTotal += bonus;
          speedParts.add(
            BreakdownPart(label: sf.feature.name.resolve().text, value: bonus),
          );
        }
      }
    }
  }
  final strReq = primaryArmor?.armor?.strengthReq;
  if (strReq != null &&
      abilities[Ability.str]! < strReq &&
      !hasHeavyArmorSpeedIgnore) {
    speedTotal = max(0, speedTotal - 10);
    speedParts.add(
      BreakdownPart(label: 'Armadura pesada sem FOR $strReq', value: -10),
    );
    speedNotes.add(
      'Deslocamento reduzido em 10 pés (3 m) por FOR insuficiente.',
    );
  }
  if (doc.state.exhaustion >= 5) {
    speedTotal = 0;
    speedNotes.add('Exaustão nível ${doc.state.exhaustion}: deslocamento 0.');
  } else if (doc.state.exhaustion >= 2) {
    speedTotal = speedTotal ~/ 2;
    speedNotes.add(
      'Exaustão nível ${doc.state.exhaustion}: deslocamento reduzido à metade.',
    );
  }
  final speedFt = StatBreakdown(
    total: speedTotal,
    parts: speedParts,
    notes: speedNotes,
  );

  // 6. HP Max & Hit Dice
  final hpParts = <BreakdownPart>[];
  final hpNotes = <String>[];
  final hitDiceByDie = <int, int>{};
  var hpTotal = 0;

  for (var idx = 0; idx < doc.levels.length; idx++) {
    final entry = doc.levels[idx];
    final cls = content.classById(entry.classRef);
    final hitDie = cls?.hitDie ?? 8;
    hitDiceByDie[hitDie] = (hitDiceByDie[hitDie] ?? 0) + 1;

    final int levelHp;
    if (idx == 0) {
      // Character level 1: maximum hit die + CON modifier (min 1 per SRD errata).
      final raw = hitDie + conMod;
      levelHp = max(1, raw);
      hpParts.add(
        BreakdownPart(
          label:
              'Nível 1 (${cls?.name.resolve().text ?? entry.classRef} d$hitDie máx + CON)',
          value: levelHp,
        ),
      );
    } else {
      final base = switch (entry.hpMethod) {
        HpRollMethod.max => hitDie,
        HpRollMethod.average => (hitDie ~/ 2) + 1,
        HpRollMethod.roll => entry.rolledHp ?? ((hitDie ~/ 2) + 1),
      };
      levelHp = max(1, base + conMod);
      hpParts.add(
        BreakdownPart(
          label:
              'Nível ${idx + 1} (${cls?.name.resolve().text ?? entry.classRef})',
          value: levelHp,
        ),
      );
    }
    hpTotal += levelHp;
  }

  for (final sf in activeFeatures) {
    for (final eff in sf.feature.effects) {
      if (eff.kind == FeatureEffectKind.hpPerLevel) {
        final mult = sf.classLevel ?? totalLevel;
        final bonus = (eff.intValue ?? 0) * mult;
        if (bonus != 0) {
          hpTotal += bonus;
          hpParts.add(
            BreakdownPart(label: sf.feature.name.resolve().text, value: bonus),
          );
        }
      }
    }
  }

  if (doc.state.exhaustion >= 4) {
    hpTotal = max(1, hpTotal ~/ 2);
    hpNotes.add(
      'Exaustão nível ${doc.state.exhaustion}: PV máximos reduzidos à metade.',
    );
  }
  final hpMax = StatBreakdown(total: hpTotal, parts: hpParts, notes: hpNotes);

  // 7. Spellcasting
  final spellSlots = computeSpellSlots(classLevels, content);
  var pactSlots = 0;
  var pactSlotLevel = 0;
  final spellcastingByClass = <String, ComputedSpellcasting>{};

  for (final classId in classOrder) {
    final cls = content.classById(classId);
    final sc = cls?.spellcasting;
    if (cls == null ||
        sc == null ||
        sc.progression == SpellcastingProgression.none) {
      continue;
    }
    final clsLvl = classLevels[classId]!;
    if (sc.progression == SpellcastingProgression.pact) {
      final pact = computePactMagic(cls, clsLvl);
      pactSlots += pact.slots;
      pactSlotLevel = max(pactSlotLevel, pact.slotLevel);
    }
    final castMod = abilityModifiers[sc.ability] ?? 0;
    spellcastingByClass[classId] = ComputedSpellcasting(
      classId: classId,
      classNamePtBr: cls.name.resolve().text,
      ability: sc.ability,
      spellSaveDc: 8 + pb + castMod,
      spellAttackBonus: pb + castMod,
      cantripsAllowed: cantripsAllowedForClass(cls, clsLvl),
      spellsAllowed: spellsKnownAllowedForClass(cls, clsLvl),
      preparedLimit: preparedSpellLimit(cls, clsLvl, abilities),
      isPrepared: sc.preparation == SpellPreparationMode.prepared,
      isSpellbook: sc.preparation == SpellPreparationMode.spellbook,
      isPact: sc.progression == SpellcastingProgression.pact,
    );
  }

  // Check for pending spells if the caster has cantrip/known slots open
  for (final sc in spellcastingByClass.values) {
    final knownForClass = doc.spells.where((s) => s.classRef == sc.classId);
    var cantripCount = 0;
    var leveledCount = 0;
    var preparedLeveledCount = 0;
    for (final s in knownForClass) {
      final entry = content.spellById(s.spellRef);
      if (entry == null) continue;
      if (entry.level == 0) {
        cantripCount++;
      } else if (!s.alwaysPrepared) {
        leveledCount++;
        if (s.prepared) preparedLeveledCount++;
      }
    }
    if (cantripCount < sc.cantripsAllowed) {
      issues.add(
        RuleIssue(
          code: 'pending_cantrips',
          severity: RuleSeverity.warning,
          messagePtBr:
              'Escolha ${sc.cantripsAllowed - cantripCount} truque(s) para ${sc.classNamePtBr}.',
          stepHint: 'spells',
        ),
      );
    }
    if (sc.spellsAllowed != null &&
        !sc.isSpellbook &&
        leveledCount < sc.spellsAllowed!) {
      issues.add(
        RuleIssue(
          code: 'pending_spells_known',
          severity: RuleSeverity.warning,
          messagePtBr:
              'Escolha ${sc.spellsAllowed! - leveledCount} magia(s) conhecida(s) para ${sc.classNamePtBr}.',
          stepHint: 'spells',
        ),
      );
    }
    if (!doc.freeMode &&
        sc.preparedLimit != null &&
        preparedLeveledCount > sc.preparedLimit!) {
      issues.add(
        RuleIssue(
          code: 'too_many_prepared_spells',
          severity: RuleSeverity.warning,
          messagePtBr:
              'Magias preparadas acima do limite para ${sc.classNamePtBr} '
              '($preparedLeveledCount de ${sc.preparedLimit}).',
          stepHint: 'spells',
        ),
      );
    }
  }

  // 8. Attacks
  final strMod = abilityModifiers[Ability.str]!;
  final attacks = <ComputedAttack>[];
  final isMonk = (classLevels['srd-5.1:class:monk'] ?? 0) > 0;

  for (final (_, item) in equippedItems) {
    final w = item.weapon;
    if (w == null) continue;
    final propsLower = w.properties.map((p) => p.toLowerCase()).toSet();
    final isFinesse = propsLower.contains('finesse');
    final isRanged = w.kind == WeaponKind.ranged;
    final isMonkWeapon =
        isMonk &&
        w.kind == WeaponKind.melee &&
        !propsLower.contains('heavy') &&
        !propsLower.contains('two-handed');

    final int atkAbilityMod;
    if (isRanged) {
      atkAbilityMod = dexMod;
    } else if (isFinesse || isMonkWeapon) {
      atkAbilityMod = max(strMod, dexMod);
    } else {
      atkAbilityMod = strMod;
    }

    final proficient = _isProficientWithWeapon(item, w, proficiencies);
    final magicAtk = item.magicBonus?.attack ?? 0;
    final magicDmg = item.magicBonus?.damage ?? 0;

    attacks.add(
      ComputedAttack(
        name: item.name.resolve().text,
        itemRef: item.id,
        toHit: atkAbilityMod + (proficient ? pb : 0) + magicAtk,
        damageDice: w.damageDice,
        damageBonus: atkAbilityMod + magicDmg,
        damageType: w.damageType,
        properties: w.properties,
        notes: [if (!proficient) 'Sem proficiência'],
      ),
    );
  }

  // Always show Unarmed Strike
  final monkLevel = classLevels['srd-5.1:class:monk'] ?? 0;
  final unarmedMod = isMonk ? max(strMod, dexMod) : strMod;
  final unarmedDice = monkLevel == 0
      ? '1'
      : monkLevel >= 17
      ? '1d10'
      : monkLevel >= 11
      ? '1d8'
      : monkLevel >= 5
      ? '1d6'
      : '1d4';
  attacks.add(
    ComputedAttack(
      name: 'Ataque Desarmado',
      toHit: unarmedMod + pb,
      damageDice: unarmedDice,
      damageBonus: unarmedMod,
      damageType: DamageType.bludgeoning,
    ),
  );

  // 9. Carrying capacity & Attunement
  final carryingCapacityLb = abilities[Ability.str]! * 15.0;
  var itemWeight = 0.0;
  for (final entry in doc.inventory) {
    final item = content.itemById(entry.itemRef);
    if (item?.weightLb != null) {
      itemWeight += item!.weightLb! * entry.qty;
    }
  }
  final carriedWeightLb = itemWeight + doc.currency.weightLb;
  final isEncumbered = carriedWeightLb > carryingCapacityLb;
  if (isEncumbered) {
    issues.add(
      const RuleIssue(
        code: 'encumbered',
        severity: RuleSeverity.info,
        messagePtBr:
            'Peso carregado acima da capacidade de carga (FOR × 15 lb).',
        stepHint: 'inventory',
      ),
    );
  }

  final attunedCount = doc.inventory.where((e) => e.attuned).length;
  const attunedLimit = 3;
  if (attunedCount > attunedLimit) {
    issues.add(
      RuleIssue(
        code: 'too_many_attunements',
        severity: RuleSeverity.warning,
        messagePtBr:
            'Limite de sintonização excedido ($attunedCount de $attunedLimit itens).',
        stepHint: 'inventory',
      ),
    );
  }

  // 10. Trackable Class & Racial Resources (SRD 5.1)
  final resources = _computeResources(
    doc: doc,
    classLevels: classLevels,
    abilityModifiers: abilityModifiers,
  );

  return ComputedSheet(
    totalLevel: totalLevel,
    proficiencyBonus: pb,
    abilities: abilities,
    abilityBreakdowns: abilityBreakdowns,
    abilityModifiers: abilityModifiers,
    savingThrows: savingThrows,
    savingThrowProficient: savingThrowProficient,
    skills: skills,
    armorClass: armorClass,
    initiative: initiative,
    speedFt: speedFt,
    hpMax: hpMax,
    hitDiceByDie: hitDiceByDie,
    passivePerception: skills[Skill.perception]!.passive,
    passiveInvestigation: skills[Skill.investigation]!.passive,
    passiveInsight: skills[Skill.insight]!.passive,
    spellSlots: spellSlots,
    pactSlots: pactSlots,
    pactSlotLevel: pactSlotLevel,
    spellcastingByClass: spellcastingByClass,
    attacks: attacks,
    activeFeatures: activeFeatures.map((sf) => sf.feature).toList(),
    proficiencies: proficiencies,
    languages: languages,
    senses: senses,
    resistances: resistances,
    carryingCapacityLb: carryingCapacityLb,
    carriedWeightLb: carriedWeightLb,
    isEncumbered: isEncumbered,
    attunedCount: attunedCount,
    attunedLimit: attunedLimit,
    resources: resources,
    issues: issues,
  );
}

/// Returns only the rule validation issues for [doc] against [content].
List<RuleIssue> validateBuild(CharacterDocument doc, ContentIndex content) =>
    computeSheet(doc, content).issues;

List<String> _choiceValues(
  List<CharacterChoice> choices,
  String origin,
  String key,
) {
  for (final c in choices) {
    if (c.origin == origin && c.key == key) return c.values;
  }
  return const [];
}

Skill? _parseSkill(String raw) {
  final clean = raw
      .replaceFirst('skill:', '')
      .replaceAll('-', '')
      .replaceAll('_', '')
      .toLowerCase();
  for (final s in Skill.values) {
    if (s.name.toLowerCase() == clean) return s;
  }
  return null;
}

DamageType? _parseDamageType(String? raw) {
  if (raw == null) return null;
  final clean = raw.toLowerCase().trim();
  for (final d in DamageType.values) {
    if (d.name.toLowerCase() == clean) return d;
  }
  return null;
}

bool _isProficientWithArmor(ArmorType type, Set<String> profs) {
  if (profs.contains('armor:all')) return true;
  return switch (type) {
    ArmorType.light => profs.contains('armor:light'),
    ArmorType.medium => profs.contains('armor:medium'),
    ArmorType.heavy => profs.contains('armor:heavy'),
    ArmorType.shield => profs.contains('armor:shields'),
  };
}

bool _isProficientWithShield(Set<String> profs) =>
    profs.contains('armor:all') || profs.contains('armor:shields');

bool _isProficientWithWeapon(ItemEntry item, WeaponData w, Set<String> profs) {
  final slug = item.id.split(':').last;
  if (profs.contains('weapon:$slug') || profs.contains('weapon:${slug}s')) {
    return true;
  }
  return switch (w.category) {
    WeaponCategory.simple => profs.contains('weapon:simple'),
    WeaponCategory.martial => profs.contains('weapon:martial'),
  };
}

int _sumEquippedMagicSaves(CharacterDocument doc, ContentIndex content) {
  var sum = 0;
  for (final entry in doc.inventory) {
    if (!entry.equipped || entry.qty <= 0) continue;
    final item = content.itemById(entry.itemRef);
    sum += item?.magicBonus?.saves ?? 0;
  }
  return sum;
}

(int, List<BreakdownPart>)? _evalAcFormula(
  String? formula, {
  required int dexMod,
  required int conMod,
  required int wisMod,
  required String featureLabel,
}) {
  return switch (formula) {
    '10 + dex + con' => (
      10 + dexMod + conMod,
      [
        BreakdownPart(label: 'Base ($featureLabel)', value: 10),
        if (dexMod != 0) BreakdownPart(label: 'DES', value: dexMod),
        if (conMod != 0) BreakdownPart(label: 'CON', value: conMod),
      ],
    ),
    '10 + dex + wis' => (
      10 + dexMod + wisMod,
      [
        BreakdownPart(label: 'Base ($featureLabel)', value: 10),
        if (dexMod != 0) BreakdownPart(label: 'DES', value: dexMod),
        if (wisMod != 0) BreakdownPart(label: 'SAB', value: wisMod),
      ],
    ),
    '13 + dex' => (
      13 + dexMod,
      [
        BreakdownPart(label: 'Base ($featureLabel)', value: 13),
        if (dexMod != 0) BreakdownPart(label: 'DES', value: dexMod),
      ],
    ),
    _ => null,
  };
}

class _SourcedFeature {
  const _SourcedFeature({
    required this.feature,
    required this.origin,
    this.classLevel,
  });

  final FeatureEntry feature;
  final String origin;
  final int? classLevel;
}

class _AcCandidate {
  const _AcCandidate({
    required this.baseTotal,
    required this.allowShield,
    required this.parts,
  });

  final int baseTotal;
  final bool allowShield;
  final List<BreakdownPart> parts;
}

List<ComputedResource> _computeResources({
  required CharacterDocument doc,
  required Map<String, int> classLevels,
  required Map<Ability, int> abilityModifiers,
}) {
  final out = <ComputedResource>[];

  final barb = classLevels['srd-5.1:class:barbarian'] ?? 0;
  if (barb > 0) {
    final uses = barb >= 20
        ? 99
        : barb >= 17
        ? 6
        : barb >= 12
        ? 5
        : barb >= 6
        ? 4
        : barb >= 3
        ? 3
        : 2;
    out.add(
      ComputedResource(
        id: 'rage',
        namePtBr: 'Fúria',
        maxUses: uses,
        recoverOnShortRest: false,
        recoverOnLongRest: true,
      ),
    );
  }

  final bard = classLevels['srd-5.1:class:bard'] ?? 0;
  if (bard > 0) {
    out.add(
      ComputedResource(
        id: 'bardic_inspiration',
        namePtBr: 'Inspiração de Bardo',
        maxUses: max(1, abilityModifiers[Ability.cha] ?? 0),
        recoverOnShortRest: bard >= 5,
        recoverOnLongRest: true,
      ),
    );
  }

  final cleric = classLevels['srd-5.1:class:cleric'] ?? 0;
  if (cleric >= 2) {
    out.add(
      ComputedResource(
        id: 'channel_divinity',
        namePtBr: 'Canalizar Divindade',
        maxUses: cleric >= 18
            ? 3
            : cleric >= 6
            ? 2
            : 1,
        recoverOnShortRest: true,
        recoverOnLongRest: true,
      ),
    );
  }

  final druid = classLevels['srd-5.1:class:druid'] ?? 0;
  if (druid >= 2) {
    out.add(
      const ComputedResource(
        id: 'wild_shape',
        namePtBr: 'Forma Selvagem',
        maxUses: 2,
        recoverOnShortRest: true,
        recoverOnLongRest: true,
      ),
    );
  }

  final fighter = classLevels['srd-5.1:class:fighter'] ?? 0;
  if (fighter > 0) {
    out.add(
      const ComputedResource(
        id: 'second_wind',
        namePtBr: 'Retomar o Fôlego',
        maxUses: 1,
        recoverOnShortRest: true,
        recoverOnLongRest: true,
      ),
    );
    if (fighter >= 2) {
      out.add(
        ComputedResource(
          id: 'action_surge',
          namePtBr: 'Surto de Ação',
          maxUses: fighter >= 17 ? 2 : 1,
          recoverOnShortRest: true,
          recoverOnLongRest: true,
        ),
      );
    }
    if (fighter >= 9) {
      out.add(
        ComputedResource(
          id: 'indomitable',
          namePtBr: 'Indomável',
          maxUses: fighter >= 17
              ? 3
              : fighter >= 13
              ? 2
              : 1,
          recoverOnShortRest: false,
          recoverOnLongRest: true,
        ),
      );
    }
  }

  final monk = classLevels['srd-5.1:class:monk'] ?? 0;
  if (monk >= 2) {
    out.add(
      ComputedResource(
        id: 'ki',
        namePtBr: 'Pontos de Ki',
        maxUses: monk,
        recoverOnShortRest: true,
        recoverOnLongRest: true,
      ),
    );
  }

  final paladin = classLevels['srd-5.1:class:paladin'] ?? 0;
  if (paladin > 0) {
    out.add(
      ComputedResource(
        id: 'lay_on_hands',
        namePtBr: 'Cura pelas Mãos (PV)',
        maxUses: paladin * 5,
        recoverOnShortRest: false,
        recoverOnLongRest: true,
      ),
    );
    if (paladin >= 3) {
      out.add(
        const ComputedResource(
          id: 'paladin_channel_divinity',
          namePtBr: 'Canalizar Divindade (Paladino)',
          maxUses: 1,
          recoverOnShortRest: true,
          recoverOnLongRest: true,
        ),
      );
    }
  }

  final sorcerer = classLevels['srd-5.1:class:sorcerer'] ?? 0;
  if (sorcerer >= 2) {
    out.add(
      ComputedResource(
        id: 'sorcery_points',
        namePtBr: 'Pontos de Feitiçaria',
        maxUses: sorcerer,
        recoverOnShortRest: false,
        recoverOnLongRest: true,
      ),
    );
  }

  final wizard = classLevels['srd-5.1:class:wizard'] ?? 0;
  if (wizard > 0) {
    out.add(
      const ComputedResource(
        id: 'arcane_recovery',
        namePtBr: 'Recuperação Arcana',
        maxUses: 1,
        recoverOnShortRest: false,
        recoverOnLongRest: true,
      ),
    );
  }

  if (doc.raceRef == 'srd-5.1:race:dragonborn') {
    out.add(
      const ComputedResource(
        id: 'breath_weapon',
        namePtBr: 'Arma de Sopro',
        maxUses: 1,
        recoverOnShortRest: true,
        recoverOnLongRest: true,
      ),
    );
  }

  return out;
}

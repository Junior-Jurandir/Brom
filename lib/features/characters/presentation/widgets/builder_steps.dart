import 'package:brom/core/widgets/simple_markdown_view.dart';
import 'package:brom/features/compendium/presentation/compendium_filters.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:content_model/content_model.dart' hide Alignment;
import 'package:content_model/content_model.dart' as cm show Alignment;
import 'package:dnd_rules/dnd_rules.dart';
import 'package:material_ui/material_ui.dart';

/// Standard SRD 5.1 languages offered when a race or background grants choices.
const List<String> srdLanguages = [
  'Comum',
  'Anão',
  'Élfico',
  'Gigante',
  'Gnômico',
  'Goblin',
  'Pequenino',
  'Orc',
  'Abissal',
  'Celestial',
  'Dracônico',
  'Subterrâneo',
  'Infernal',
  'Primordial',
  'Silvestre',
  'Subcomum',
];

/// Standard SRD 5.1 tool & musical instrument options for classes with tool choices.
const List<String> srdToolAndInstrumentOptions = [
  'Alaúde',
  'Flauta',
  'Lira',
  'Tambor',
  'Viola',
  'Ferramentas de Ferreiro',
  'Suprimentos de Cervejeiro',
  'Ferramentas de Pedreiro',
  'Ferramentas de Carpinteiro',
  'Suprimentos de Alquimista',
];

/// Formats a signed modifier (`+2`, `-1`, `+0`).
String formatSignedMod(int mod) => mod >= 0 ? '+$mod' : '$mod';

/// Step 1: Race, inline Subrace, inline Draconic Ancestry, and Traits preview.
class BuilderRaceStep extends StatelessWidget {
  const BuilderRaceStep({
    super.key,
    required this.races,
    required this.selectedRaceId,
    required this.selectedSubraceId,
    required this.selectedDraconicAncestryId,
    required this.unitSystem,
    required this.onSelectRace,
    required this.onSelectSubrace,
    required this.onSelectDraconicAncestry,
  });

  final List<RaceEntry> races;
  final String selectedRaceId;
  final String? selectedSubraceId;
  final String? selectedDraconicAncestryId;
  final UnitSystem unitSystem;
  final ValueChanged<RaceEntry> onSelectRace;
  final ValueChanged<SubraceEntry> onSelectSubrace;
  final ValueChanged<String> onSelectDraconicAncestry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final race in races) ...[
          Card(
            color: race.id == selectedRaceId
                ? colors.primaryContainer.withValues(alpha: 0.45)
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  leading: Icon(
                    race.id == selectedRaceId
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: race.id == selectedRaceId ? colors.primary : null,
                  ),
                  title: Text(race.name.resolve().text),
                  subtitle: Text(
                    [
                      race.size.ptBr,
                      formatDistanceFt(race.speedFt, unitSystem),
                      if (race.darkvisionFt != null)
                        l10n.builderDarkvision(race.darkvisionFt!),
                      ...race.abilityBonuses.entries.map(
                        (e) => '${e.key.shortPtBr} +${e.value}',
                      ),
                      if (race.abilityBonusChoices > 0)
                        '+1×${race.abilityBonusChoices}',
                    ].join(' · '),
                  ),
                  onTap: () => onSelectRace(race),
                ),
                if (race.id == selectedRaceId)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (race.subraces.isNotEmpty) ...[
                          const Divider(height: 16),
                          Text(
                            l10n.builderSubraceTitle,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final sub in race.subraces)
                                ChoiceChip(
                                  label: Text(
                                    [
                                      sub.name.resolve().text,
                                      ...sub.abilityBonuses.entries.map(
                                        (e) => '${e.key.shortPtBr} +${e.value}',
                                      ),
                                    ].join(' · '),
                                  ),
                                  selected: sub.id == selectedSubraceId,
                                  onSelected: (_) => onSelectSubrace(sub),
                                ),
                            ],
                          ),
                        ],
                        if (race.id == 'srd-5.1:race:dragonborn') ...[
                          const Divider(height: 16),
                          Text(
                            l10n.builderDraconicAncestryTitle,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.builderDraconicAncestryHint,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final anc in srdDraconicAncestries)
                                ChoiceChip(
                                  label: Text(
                                    '${anc.dragonPtBr} · ${anc.damageType.ptBr} (${anc.breathShapePtBr})',
                                  ),
                                  selected:
                                      anc.id == selectedDraconicAncestryId,
                                  onSelected: (_) =>
                                      onSelectDraconicAncestry(anc.id),
                                ),
                            ],
                          ),
                        ],
                        if (race.traits.isNotEmpty) ...[
                          const Divider(height: 16),
                          Text(
                            l10n.builderTraitsTitle,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 6),
                          for (final t in race.traits)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                '• ${t.name.resolve().text}: '
                                '${t.description.resolve().text}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Step 2: Class & inline Subclass (level 1 or level-unlock explanation).
class BuilderClassStep extends StatelessWidget {
  const BuilderClassStep({
    super.key,
    required this.classes,
    required this.selectedClassId,
    required this.selectedSubclassId,
    required this.onSelectClass,
    required this.onSelectSubclass,
  });

  final List<ClassEntry> classes;
  final String selectedClassId;
  final String? selectedSubclassId;
  final ValueChanged<ClassEntry> onSelectClass;
  final ValueChanged<SubclassEntry> onSelectSubclass;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.builderStepClass,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Tooltip(
              message: l10n.builderClassHelpTooltip,
              triggerMode: TooltipTriggerMode.tap,
              child: const Icon(Icons.help_outline, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final cls in classes)
          Card(
            color: cls.id == selectedClassId
                ? colors.primaryContainer.withValues(alpha: 0.45)
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  leading: Icon(
                    cls.id == selectedClassId
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: cls.id == selectedClassId ? colors.primary : null,
                  ),
                  title: Text(cls.name.resolve().text),
                  subtitle: Text(
                    '${l10n.builderHitDie(cls.hitDie)} · ${l10n.builderSavingThrowsLabel}: '
                    '${cls.savingThrows.map((a) => a.shortPtBr).join(', ')}',
                  ),
                  onTap: () => onSelectClass(cls),
                ),
                if (cls.id == selectedClassId && cls.subclasses.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(height: 16),
                        if (cls.subclassLevel == 1) ...[
                          Text(
                            l10n.builderSubclassLevel1Title,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          for (final sub in cls.subclasses)
                            Card(
                              margin: const EdgeInsets.only(bottom: 6),
                              color: sub.id == selectedSubclassId
                                  ? colors.secondaryContainer
                                  : colors.surface,
                              child: ListTile(
                                dense: true,
                                leading: Icon(
                                  sub.id == selectedSubclassId
                                      ? Icons.check_circle
                                      : Icons.circle_outlined,
                                  size: 20,
                                ),
                                title: Text(sub.name.resolve().text),
                                subtitle: Text(
                                  sub.description.resolve().text,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                onTap: () => onSelectSubclass(sub),
                              ),
                            ),
                        ] else ...[
                          Text(
                            l10n.builderSubclassLaterTitle(cls.subclassLevel),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.builderSubclassLaterBody(
                              cls.subclassLevel,
                              cls.subclasses
                                  .map((s) => s.name.resolve().text)
                                  .join(', '),
                            ),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Step 3: Ability Score generation (Point Buy / Standard Array / 4d6kh3) + Racial picks.
class BuilderAbilitiesStep extends StatelessWidget {
  const BuilderAbilitiesStep({
    super.key,
    required this.method,
    required this.freeMode,
    required this.baseAbilities,
    required this.finalAbilities,
    required this.race,
    required this.chosenRaceBonuses,
    required this.onChangeMethod,
    required this.onSetBaseScore,
    required this.onSwapStandardArray,
    required this.onRerollAll,
    required this.onToggleRaceBonus,
  });

  final AbilityGenerationMethod method;
  final bool freeMode;
  final Map<Ability, int> baseAbilities;
  final Map<Ability, int> finalAbilities;
  final RaceEntry? race;
  final List<Ability> chosenRaceBonuses;
  final ValueChanged<AbilityGenerationMethod> onChangeMethod;
  final void Function(Ability ability, int value) onSetBaseScore;
  final void Function(Ability a, Ability b) onSwapStandardArray;
  final VoidCallback onRerollAll;
  final ValueChanged<Ability> onToggleRaceBonus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final remaining = method == AbilityGenerationMethod.pointBuy
        ? pointBuyBudget - _safePointBuyCost(baseAbilities)
        : 0;
    final minScore = method == AbilityGenerationMethod.manual ? 1 : 8;
    final maxScore = method == AbilityGenerationMethod.manual ? 20 : 15;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: SegmentedButton<AbilityGenerationMethod>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: AbilityGenerationMethod.pointBuy,
                    label: Text(
                      l10n.builderMethodPointBuy,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ButtonSegment(
                    value: AbilityGenerationMethod.standardArray,
                    label: Text(
                      l10n.builderMethodStandardArray,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ButtonSegment(
                    value: AbilityGenerationMethod.rolled,
                    label: Text(
                      l10n.builderMethodRolled,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (freeMode)
                    ButtonSegment(
                      value: AbilityGenerationMethod.manual,
                      label: Text(
                        l10n.builderMethodManual,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                selected: {method},
                onSelectionChanged: (set) => onChangeMethod(set.first),
              ),
            ),
            const SizedBox(width: 8),
            Tooltip(
              message: l10n.builderAbilitiesHelpTooltip,
              triggerMode: TooltipTriggerMode.tap,
              child: const Icon(Icons.help_outline, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (method == AbilityGenerationMethod.pointBuy) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Chip(
              label: Text(l10n.builderPointsRemaining(remaining)),
              backgroundColor: remaining < 0
                  ? colors.errorContainer
                  : colors.secondaryContainer,
            ),
          ),
          if (!freeMode)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                l10n.builderPointBuyOfficialHint,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
            ),
        ],
        if (method == AbilityGenerationMethod.manual)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              l10n.builderManualModeHint,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
          ),
        if (method == AbilityGenerationMethod.rolled)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: onRerollAll,
                icon: const Icon(Icons.casino_outlined),
                label: Text(l10n.builderRerollAll),
              ),
            ),
          ),
        for (final ability in Ability.values)
          _AbilityRow(
            ability: ability,
            baseScore: baseAbilities[ability] ?? 10,
            finalScore: finalAbilities[ability] ?? 10,
            method: method,
            minScore: minScore,
            maxScore: maxScore,
            allBaseAbilities: baseAbilities,
            onStep: (delta) {
              final next = (baseAbilities[ability] ?? 8) + delta;
              if (next >= minScore && next <= maxScore) {
                onSetBaseScore(ability, next);
              }
            },
            onSwapWith: (other) => onSwapStandardArray(ability, other),
          ),
        if (race != null && race!.abilityBonusChoices > 0) ...[
          const SizedBox(height: 16),
          Text(
            l10n.builderRaceAbilityPickTitle(race!.abilityBonusChoices),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final ability in Ability.values)
                if (!race!.abilityBonusExcluded.contains(ability))
                  FilterChip(
                    label: Text('${ability.shortPtBr} +1'),
                    selected: chosenRaceBonuses.contains(ability),
                    onSelected: (_) => onToggleRaceBonus(ability),
                  ),
            ],
          ),
        ],
      ],
    );
  }

  static int _safePointBuyCost(Map<Ability, int> base) {
    try {
      return pointBuyCost(base);
    } on ArgumentError {
      return 0;
    }
  }
}

class _AbilityRow extends StatelessWidget {
  const _AbilityRow({
    required this.ability,
    required this.baseScore,
    required this.finalScore,
    required this.method,
    required this.minScore,
    required this.maxScore,
    required this.allBaseAbilities,
    required this.onStep,
    required this.onSwapWith,
  });

  final Ability ability;
  final int baseScore;
  final int finalScore;
  final AbilityGenerationMethod method;
  final int minScore;
  final int maxScore;
  final Map<Ability, int> allBaseAbilities;
  final ValueChanged<int> onStep;
  final ValueChanged<Ability> onSwapWith;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mod = abilityModifier(finalScore);
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            SizedBox(
              width: 96,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ability.ptBr,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${l10n.builderTotalPrefix}: $finalScore (${formatSignedMod(mod)})',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.primary),
                  ),
                ],
              ),
            ),
            const Spacer(),
            if (method == AbilityGenerationMethod.pointBuy ||
                method == AbilityGenerationMethod.manual) ...[
              IconButton(
                onPressed: baseScore > minScore ? () => onStep(-1) : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              SizedBox(
                width: 32,
                child: Text(
                  '$baseScore',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                onPressed: baseScore < maxScore ? () => onStep(1) : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ] else ...[
              Text(
                '$baseScore',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(width: 8),
              PopupMenuButton<Ability>(
                tooltip: ability.shortPtBr,
                icon: const Icon(Icons.swap_horiz),
                onSelected: onSwapWith,
                itemBuilder: (context) => [
                  for (final other in Ability.values)
                    if (other != ability)
                      PopupMenuItem(
                        value: other,
                        child: Text(
                          '${other.shortPtBr} (${allBaseAbilities[other] ?? 10})',
                        ),
                      ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Step 4: Background selection (SRD Acolyte + Custom Background builder).
class BuilderBackgroundStep extends StatelessWidget {
  const BuilderBackgroundStep({
    super.key,
    required this.backgrounds,
    required this.selectedBackgroundId,
    required this.customBgNameController,
    required this.customBgFeatureNameController,
    required this.customBgFeatureDescController,
    required this.customBgSkills,
    required this.customBgLanguages,
    required this.customBgTools,
    required this.onSelect,
    required this.onSelectCustom,
    required this.onToggleCustomSkill,
    required this.onToggleCustomLanguage,
    required this.onToggleCustomTool,
  });

  final List<BackgroundEntry> backgrounds;
  final String? selectedBackgroundId;
  final TextEditingController customBgNameController;
  final TextEditingController customBgFeatureNameController;
  final TextEditingController customBgFeatureDescController;
  final List<Skill> customBgSkills;
  final List<String> customBgLanguages;
  final List<String> customBgTools;
  final ValueChanged<BackgroundEntry> onSelect;
  final VoidCallback onSelectCustom;
  final ValueChanged<Skill> onToggleCustomSkill;
  final ValueChanged<String> onToggleCustomLanguage;
  final ValueChanged<String> onToggleCustomTool;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final isCustom = selectedBackgroundId == 'custom';
    final extrasCount = customBgLanguages.length + customBgTools.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: colors.surfaceContainerLow,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, size: 20, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.builderSrdBackgroundBanner,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final bg in backgrounds)
          Card(
            color: bg.id == selectedBackgroundId
                ? colors.primaryContainer.withValues(alpha: 0.45)
                : null,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onSelect(bg),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          bg.id == selectedBackgroundId
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color: bg.id == selectedBackgroundId
                              ? colors.primary
                              : null,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            bg.name.resolve().text,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${l10n.builderBackgroundSkills}: '
                      '${bg.skillProficiencies.map((s) => s.ptBr).join(', ')}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${l10n.builderBackgroundFeature}: ${bg.featureName.resolve().text}',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Card(
          color: isCustom
              ? colors.primaryContainer.withValues(alpha: 0.45)
              : null,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: onSelectCustom,
                  child: Row(
                    children: [
                      Icon(
                        isCustom
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: isCustom ? colors.primary : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.builderCustomBgTitle,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              l10n.builderCustomBgSubtitle,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (isCustom) ...[
                  const Divider(height: 20),
                  TextField(
                    controller: customBgNameController,
                    decoration: InputDecoration(
                      labelText: l10n.builderCustomBgNameLabel,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.builderCustomBgSkillsTitle(customBgSkills.length),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final skill in Skill.values)
                        FilterChip(
                          label: Text(skill.ptBr),
                          selected: customBgSkills.contains(skill),
                          onSelected: (_) => onToggleCustomSkill(skill),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.builderCustomBgExtrasTitle(extrasCount),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final lang in srdLanguages)
                        FilterChip(
                          label: Text(lang),
                          selected: customBgLanguages.contains(lang),
                          onSelected: (_) => onToggleCustomLanguage(lang),
                        ),
                      for (final tool in srdToolAndInstrumentOptions)
                        FilterChip(
                          label: Text(tool),
                          selected: customBgTools.contains(tool),
                          onSelected: (_) => onToggleCustomTool(tool),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: customBgFeatureNameController,
                    decoration: InputDecoration(
                      labelText: l10n.builderCustomBgFeatureNameLabel,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: customBgFeatureDescController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: l10n.builderCustomBgFeatureDescLabel,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Step 5: Skills, languages, tools, and High Elf cantrip choices.
class BuilderProficienciesStep extends StatelessWidget {
  const BuilderProficienciesStep({
    super.key,
    required this.cls,
    required this.race,
    required this.subrace,
    required this.background,
    required this.wizardCantrips,
    required this.classSkills,
    required this.raceSkills,
    required this.chosenLanguages,
    required this.chosenTools,
    required this.highElfCantripId,
    required this.onToggleClassSkill,
    required this.onToggleRaceSkill,
    required this.onToggleLanguage,
    required this.onToggleTool,
    required this.onSelectHighElfCantrip,
  });

  final ClassEntry? cls;
  final RaceEntry? race;
  final SubraceEntry? subrace;
  final BackgroundEntry? background;
  final List<SpellEntry> wizardCantrips;
  final List<Skill> classSkills;
  final List<Skill> raceSkills;
  final List<String> chosenLanguages;
  final List<String> chosenTools;
  final String? highElfCantripId;
  final ValueChanged<Skill> onToggleClassSkill;
  final ValueChanged<Skill> onToggleRaceSkill;
  final ValueChanged<String> onToggleLanguage;
  final ValueChanged<String> onToggleTool;
  final ValueChanged<String> onSelectHighElfCantrip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final langQuota =
        (race?.languageChoices ?? 0) +
        (subrace?.languageChoices ?? 0) +
        (background?.languageChoices ?? 0);
    final knownLangs = <String>{...?race?.languages, ...?subrace?.languages};

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (cls != null && cls!.skillChoicesCount > 0) ...[
          Text(
            l10n.builderClassSkillsTitle(
              classSkills.length,
              cls!.skillChoicesCount,
            ),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final skill in cls!.skillChoicesFrom)
                FilterChip(
                  label: Text(
                    '${skill.ptBr} (${skill.defaultAbility.shortPtBr})',
                  ),
                  selected: classSkills.contains(skill),
                  onSelected: (_) => onToggleClassSkill(skill),
                ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        if (race != null && race!.skillChoicesCount > 0) ...[
          Text(
            l10n.builderRaceSkillsTitle(
              raceSkills.length,
              race!.skillChoicesCount,
            ),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final skill
                  in (race!.skillChoicesFrom.isEmpty
                      ? Skill.values
                      : race!.skillChoicesFrom))
                FilterChip(
                  label: Text(skill.ptBr),
                  selected: raceSkills.contains(skill),
                  onSelected: (_) => onToggleRaceSkill(skill),
                ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        if (langQuota > 0) ...[
          Text(
            l10n.builderLanguagesTitle(chosenLanguages.length, langQuota),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final lang in srdLanguages)
                if (!knownLangs.contains(lang))
                  FilterChip(
                    label: Text(lang),
                    selected: chosenLanguages.contains(lang),
                    onSelected: (_) => onToggleLanguage(lang),
                  ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        if (cls != null && cls!.toolChoicesCount > 0) ...[
          Text(
            l10n.builderToolsTitle(chosenTools.length, cls!.toolChoicesCount),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tool in srdToolAndInstrumentOptions)
                FilterChip(
                  label: Text(tool),
                  selected: chosenTools.contains(tool),
                  onSelected: (_) => onToggleTool(tool),
                ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        if (subrace != null && subrace!.cantripChoices > 0) ...[
          Text(
            l10n.builderHighElfCantripTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final spell in wizardCantrips)
                ChoiceChip(
                  label: Text(spell.name.resolve().text),
                  selected: spell.id == highElfCantripId,
                  onSelected: (_) => onSelectHighElfCantrip(spell.id),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Step 6: Starting equipment choices vs Starting Gold, with kit breakdown previews.
class BuilderEquipmentStep extends StatelessWidget {
  const BuilderEquipmentStep({
    super.key,
    required this.cls,
    required this.content,
    required this.equipmentMode,
    required this.groupSelections,
    required this.onChangeMode,
    required this.onSelectGroupOption,
  });

  final ClassEntry? cls;
  final ContentIndex content;
  final String equipmentMode;
  final Map<String, int> groupSelections;
  final ValueChanged<String> onChangeMode;
  final void Function(String key, int optionIndex) onSelectGroupOption;

  String? _kitContentsSummary(
    List<EquipmentGrant> grants,
    AppLocalizations l10n,
  ) {
    final lines = <String>[];
    for (final grant in grants) {
      final item = content.itemById(grant.itemRef);
      if (item == null || item.packContents.isEmpty) continue;
      final inner = item.packContents
          .map((c) {
            final innerName =
                content.itemById(c.itemRef)?.name.resolve().text ??
                c.itemRef.split(':').last;
            return '${c.qty}× $innerName';
          })
          .join(', ');
      lines.add('${item.name.resolve().text}: $inner');
    }
    if (lines.isEmpty) return null;
    return '${l10n.builderKitContainsPrefix} ${lines.join(' | ')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final avgGold = cls?.startingGoldAverageGp ?? 100;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SegmentedButton<String>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: 'package',
              label: Text(l10n.builderEquipModePackage),
            ),
            ButtonSegment(
              value: 'gold',
              label: Text(l10n.builderEquipModeGold(avgGold)),
            ),
          ],
          selected: {equipmentMode},
          onSelectionChanged: (set) => onChangeMode(set.first),
        ),
        const SizedBox(height: 16),
        if (equipmentMode == 'package' && cls != null) ...[
          for (final group in cls!.startingEquipmentChoices) ...[
            Text(
              group.promptPtBr,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            for (var i = 0; i < group.options.length; i++)
              Builder(
                builder: (context) {
                  final opt = group.options[i];
                  final kitSummary = _kitContentsSummary(opt.items, l10n);
                  final isSelected = (groupSelections[group.key] ?? 0) == i;
                  return Card(
                    color: isSelected
                        ? colors.primaryContainer.withValues(alpha: 0.45)
                        : null,
                    child: ListTile(
                      leading: Icon(
                        isSelected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: isSelected ? colors.primary : null,
                      ),
                      title: Text(opt.labelPtBr),
                      subtitle: kitSummary == null
                          ? null
                          : Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                kitSummary,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                      onTap: () => onSelectGroupOption(group.key, i),
                    ),
                  );
                },
              ),
            const SizedBox(height: 12),
          ],
          if (cls!.startingEquipmentFixed.isNotEmpty) ...[
            Text(
              l10n.builderEquipFixedTitle,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            for (final grant in cls!.startingEquipmentFixed)
              Builder(
                builder: (context) {
                  final item = content.itemById(grant.itemRef);
                  final kitSummary = _kitContentsSummary([grant], l10n);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '• ${grant.qty}× '
                          '${item?.name.resolve().text ?? grant.itemRef}',
                        ),
                        if (kitSummary != null)
                          Padding(
                            padding: const EdgeInsets.only(left: 14, top: 2),
                            child: Text(
                              kitSummary,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ],
      ],
    );
  }
}

/// Step 7: Level-1 cantrips & 1st-circle spells with search & expandable descriptions.
class BuilderSpellsStep extends StatefulWidget {
  const BuilderSpellsStep({
    super.key,
    required this.cls,
    required this.subclass,
    required this.spellcasting,
    required this.unitSystem,
    required this.availableCantrips,
    required this.availableLevel1Spells,
    required this.chosenCantrips,
    required this.chosenSpells,
    required this.onToggleCantrip,
    required this.onToggleSpell,
  });

  final ClassEntry? cls;
  final SubclassEntry? subclass;
  final ComputedSpellcasting? spellcasting;
  final UnitSystem unitSystem;
  final List<SpellEntry> availableCantrips;
  final List<SpellEntry> availableLevel1Spells;
  final List<String> chosenCantrips;
  final List<String> chosenSpells;
  final ValueChanged<String> onToggleCantrip;
  final ValueChanged<String> onToggleSpell;

  @override
  State<BuilderSpellsStep> createState() => _BuilderSpellsStepState();
}

class _BuilderSpellsStepState extends State<BuilderSpellsStep> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _matchesQuery(SpellEntry spell) {
    final norm = normalizeForSearch(_query);
    if (norm.isEmpty) return true;
    return normalizeForSearch(spell.name.resolve().text).contains(norm) ||
        normalizeForSearch(spell.name.en ?? '').contains(norm);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    if (widget.cls == null || widget.spellcasting == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.builderSpellsNotCasterLvl1,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final sc = widget.spellcasting!;
    final alwaysPrepared =
        widget.subclass?.alwaysPreparedSpellsByLevel[1]?.toSet() ??
        const <String>{};
    final cantrips = widget.availableCantrips.where(_matchesQuery).toList();
    final level1 = widget.availableLevel1Spells.where(_matchesQuery).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: colors.surfaceContainerLow,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.auto_fix_high, size: 20, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    sc.spellsAllowed != null
                        ? l10n.builderSpellsRuleKnownBanner(
                            sc.classNamePtBr,
                            sc.cantripsAllowed,
                            sc.spellsAllowed!,
                          )
                        : l10n.builderSpellsRulePreparedBanner(
                            sc.classNamePtBr,
                            sc.cantripsAllowed,
                            sc.preparedLimit ?? 1,
                          ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _searchCtrl,
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            hintText: l10n.builderSpellsSearchHint,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() => _query = '');
                    },
                    icon: const Icon(Icons.close),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 14),
        if (sc.cantripsAllowed > 0) ...[
          Text(
            l10n.builderSpellsCantripsSection(
              widget.chosenCantrips.length,
              sc.cantripsAllowed,
            ),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final spell in cantrips)
            _ExpandableSpellPickCard(
              spell: spell,
              unitSystem: widget.unitSystem,
              selected: widget.chosenCantrips.contains(spell.id),
              locked: false,
              onToggle: () => widget.onToggleCantrip(spell.id),
            ),
          const SizedBox(height: 16),
        ],
        Text(
          l10n.builderSpellsFirstCircleSection,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        if (sc.spellsAllowed != null)
          Text(
            l10n.builderSpellsKnownLimit(
              widget.chosenSpells.length,
              sc.spellsAllowed!,
            ),
          )
        else if (sc.preparedLimit != null)
          Text(l10n.builderSpellsPreparedInfo(sc.preparedLimit!)),
        const SizedBox(height: 8),
        for (final spell in level1)
          _ExpandableSpellPickCard(
            spell: spell,
            unitSystem: widget.unitSystem,
            selected:
                alwaysPrepared.contains(spell.id) ||
                widget.chosenSpells.contains(spell.id),
            locked: alwaysPrepared.contains(spell.id),
            badgeText: alwaysPrepared.contains(spell.id)
                ? l10n.builderAlwaysPreparedTag
                : null,
            onToggle: () => widget.onToggleSpell(spell.id),
          ),
      ],
    );
  }
}

class _ExpandableSpellPickCard extends StatelessWidget {
  const _ExpandableSpellPickCard({
    required this.spell,
    required this.unitSystem,
    required this.selected,
    required this.locked,
    this.badgeText,
    required this.onToggle,
  });

  final SpellEntry spell;
  final UnitSystem unitSystem;
  final bool selected;
  final bool locked;
  final String? badgeText;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final desc = spell.description.resolve().text;
    final higher = spell.higherLevels?.resolve().text;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: selected ? colors.primaryContainer.withValues(alpha: 0.35) : null,
      child: ExpansionTile(
        leading: Checkbox(
          value: selected,
          onChanged: locked ? null : (_) => onToggle(),
        ),
        title: Text(
          badgeText != null
              ? '${spell.name.resolve().text} ($badgeText)'
              : spell.name.resolve().text,
        ),
        subtitle: Text(
          '${spell.school.ptBr} · ${spell.castingTime.formatPtBr()} · '
          '${formatSpellRangePtBr(spell.range, unitSystem)} · '
          '${spell.duration.formatPtBr()}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        children: [
          SimpleMarkdownView(data: desc),
          if (higher != null && higher.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              l10n.spellHigherLevels,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            SimpleMarkdownView(data: higher),
          ],
        ],
      ),
    );
  }
}

/// Step 8: Name, alignment, personality & backstory details.
class BuilderDetailsStep extends StatelessWidget {
  const BuilderDetailsStep({
    super.key,
    required this.nameController,
    required this.alignment,
    required this.personalityController,
    required this.idealsController,
    required this.bondsController,
    required this.flawsController,
    required this.backstoryController,
    required this.onSelectAlignment,
  });

  final TextEditingController nameController;
  final cm.Alignment? alignment;
  final TextEditingController personalityController;
  final TextEditingController idealsController;
  final TextEditingController bondsController;
  final TextEditingController flawsController;
  final TextEditingController backstoryController;
  final ValueChanged<cm.Alignment?> onSelectAlignment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: nameController,
          decoration: InputDecoration(labelText: l10n.builderNameLabel),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.builderAlignmentLabel,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final align in cm.Alignment.values)
              ChoiceChip(
                label: Text('${align.shortPtBr} · ${align.ptBr}'),
                selected: alignment == align,
                onSelected: (selected) =>
                    onSelectAlignment(selected ? align : null),
              ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: personalityController,
          maxLines: 2,
          decoration: InputDecoration(labelText: l10n.builderPersonalityLabel),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: idealsController,
          maxLines: 2,
          decoration: InputDecoration(labelText: l10n.builderIdealsLabel),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: bondsController,
          maxLines: 2,
          decoration: InputDecoration(labelText: l10n.builderBondsLabel),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: flawsController,
          maxLines: 2,
          decoration: InputDecoration(labelText: l10n.builderFlawsLabel),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: backstoryController,
          maxLines: 3,
          decoration: InputDecoration(labelText: l10n.builderBackstoryLabel),
        ),
      ],
    );
  }
}

/// Step 9: Review derived sheet & pending issues before saving.
class BuilderReviewStep extends StatelessWidget {
  const BuilderReviewStep({
    super.key,
    required this.heroName,
    required this.summary,
    required this.sheet,
    required this.unitSystem,
  });

  final String heroName;
  final String summary;
  final ComputedSheet sheet;
  final UnitSystem unitSystem;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final pending = sheet.issues
        .where((i) => i.severity != RuleSeverity.info)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  heroName,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(summary),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      label: Text('${l10n.sheetHpLabel}: ${sheet.hpMax.total}'),
                    ),
                    Chip(
                      label: Text(
                        '${l10n.sheetAcLabel}: ${sheet.armorClass.total}',
                      ),
                    ),
                    Chip(
                      label: Text(
                        '${l10n.sheetInitiativeLabel}: ${sheet.initiative.formatSigned()}',
                      ),
                    ),
                    Chip(
                      label: Text(
                        '${l10n.sheetSpeedLabel}: '
                        '${formatDistanceFt(sheet.speedFt.total, unitSystem)}',
                      ),
                    ),
                    Chip(
                      label: Text(
                        '${l10n.sheetProficiencyLabel}: +${sheet.proficiencyBonus}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    for (final ability in Ability.values)
                      Chip(
                        label: Text(
                          '${ability.shortPtBr} ${sheet.abilities[ability]} '
                          '(${formatSignedMod(sheet.abilityModifiers[ability]!)})',
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (pending.isEmpty)
          Card(
            color: colors.secondaryContainer,
            child: ListTile(
              leading: Icon(
                Icons.check_circle_outline,
                color: colors.secondary,
              ),
              title: Text(l10n.builderReviewReady),
            ),
          )
        else ...[
          Text(
            l10n.builderReviewPendingTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final issue in pending)
            Card(
              color: colors.errorContainer.withValues(alpha: 0.45),
              child: ListTile(
                leading: const Icon(Icons.warning_amber_rounded),
                title: Text(issue.messagePtBr),
              ),
            ),
        ],
      ],
    );
  }
}

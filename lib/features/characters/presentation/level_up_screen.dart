import 'package:brom/app/providers.dart';
import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:content_model/content_model.dart';
import 'package:dnd_rules/dnd_rules.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class LevelUpScreen extends ConsumerStatefulWidget {
  const LevelUpScreen({super.key, required this.characterId});

  final String characterId;

  @override
  ConsumerState<LevelUpScreen> createState() => _LevelUpScreenState();
}

class _LevelUpScreenState extends ConsumerState<LevelUpScreen> {
  final DiceRoller _roller = DiceRoller();

  String? _selectedClassRef;
  HpRollMethod _hpMethod = HpRollMethod.average;
  int? _rolledHp;
  String? _selectedSubclassId;
  final List<Ability> _asiPicks = [];
  final List<Skill> _multiclassSkills = [];
  bool _saving = false;

  void _initDefaults(CharacterDocument doc, ContentIndex content) {
    if (_selectedClassRef != null) return;
    _selectedClassRef =
        doc.levels.lastOrNull?.classRef ?? content.classes.keys.firstOrNull;
  }

  Future<void> _confirm(
    CharacterDocument doc,
    ContentIndex content,
    ClassEntry cls,
  ) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final updated = applyLevelUp(
        doc,
        content,
        classRef: cls.id,
        hpMethod: _hpMethod,
        rolledHp: _hpMethod == HpRollMethod.roll ? _rolledHp : null,
        chosenSubclassId: _selectedSubclassId,
        asiPicks: _asiPicks,
        multiclassSkills: _multiclassSkills,
        now: DateTime.now(),
      );
      final summary = buildCharacterSummary(updated, content);
      await ref
          .read(characterRepositoryProvider)
          .save(updated, summary: summary);
      if (mounted) {
        context.pop();
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final docAsync = ref.watch(characterByIdProvider(widget.characterId));
    final contentAsync = ref.watch(activeContentIndexProvider);

    return docAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, _) =>
          Scaffold(body: Center(child: Text(l10n.commonErrorLoading))),
      data: (doc) {
        if (doc == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(l10n.sheetNotFound)),
          );
        }
        return contentAsync.when(
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (_, _) =>
              Scaffold(body: Center(child: Text(l10n.commonErrorLoading))),
          data: (content) {
            _initDefaults(doc, content);
            final currentSheet = computeSheet(doc, content);
            final sortedClasses = content.classes.values.toList()
              ..sort(
                (a, b) =>
                    a.name.resolve().text.compareTo(b.name.resolve().text),
              );

            final selectedClass =
                content.classById(_selectedClassRef) ?? sortedClasses.first;
            final currentClassLvl = doc.levels
                .where((l) => l.classRef == selectedClass.id)
                .length;
            final newClassLvl = currentClassLvl + 1;
            final isNewMulticlass = currentClassLvl == 0;
            final needsSubclass =
                newClassLvl == selectedClass.subclassLevel &&
                !doc.subclasses.containsKey(selectedClass.id) &&
                selectedClass.subclasses.isNotEmpty;
            if (needsSubclass && _selectedSubclassId == null) {
              _selectedSubclassId = selectedClass.subclasses.first.id;
            }
            final hasAsi = selectedClass.asiLevels.contains(newClassLvl);
            final mcSkillsCount = isNewMulticlass
                ? selectedClass.multiclass.skillChoicesGained
                : 0;
            final unlockedFeatures =
                selectedClass.featuresByLevel[newClassLvl] ?? const [];

            final conMod = currentSheet.abilityModifiers[Ability.con] ?? 0;
            final avgGain = ((selectedClass.hitDie ~/ 2) + 1 + conMod).clamp(
              1,
              99,
            );
            final colors = Theme.of(context).colorScheme;

            return Scaffold(
              appBar: AppBar(
                title: Text(
                  l10n.levelUpTitle(doc.levels.length, doc.levels.length + 1),
                ),
              ),
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    l10n.levelUpChooseClass,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  for (final cls in sortedClasses)
                    Builder(
                      builder: (context) {
                        final clsLvl = doc.levels
                            .where((l) => l.classRef == cls.id)
                            .length;
                        final prereqIssues = clsLvl == 0
                            ? canMulticlass(
                                doc,
                                cls,
                                content,
                                finalAbilities: currentSheet.abilities,
                              )
                            : const <RuleIssue>[];
                        final blocked =
                            prereqIssues.isNotEmpty && !doc.freeMode;
                        final isSelected = cls.id == selectedClass.id;
                        return Card(
                          color: isSelected
                              ? colors.primaryContainer.withValues(alpha: 0.45)
                              : null,
                          child: ListTile(
                            enabled: !blocked,
                            leading: Icon(
                              isSelected
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: isSelected ? colors.primary : null,
                            ),
                            title: Text(cls.name.resolve().text),
                            subtitle: Text(
                              prereqIssues.isNotEmpty
                                  ? '${l10n.levelUpMulticlassPrereqWarning}: '
                                        '${prereqIssues.map((i) => i.messagePtBr).join(' ')}'
                                  : l10n.levelUpClassLevelTag(clsLvl + 1),
                            ),
                            onTap: blocked
                                ? null
                                : () => setState(() {
                                    _selectedClassRef = cls.id;
                                    _selectedSubclassId = null;
                                    _asiPicks.clear();
                                    _multiclassSkills.clear();
                                    _rolledHp = null;
                                  }),
                          ),
                        );
                      },
                    ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.levelUpHpTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: Text(l10n.levelUpHpAverageOption(avgGain)),
                          selected: _hpMethod == HpRollMethod.average,
                          onSelected: (_) =>
                              setState(() => _hpMethod = HpRollMethod.average),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChip(
                          label: Text(
                            _rolledHp == null
                                ? l10n.levelUpHpRollOption(selectedClass.hitDie)
                                : '${l10n.levelUpHpRollOption(selectedClass.hitDie)}: $_rolledHp',
                          ),
                          selected: _hpMethod == HpRollMethod.roll,
                          onSelected: (_) => setState(() {
                            _hpMethod = HpRollMethod.roll;
                            _rolledHp ??= _roller.rollDie(selectedClass.hitDie);
                          }),
                        ),
                      ),
                      if (_hpMethod == HpRollMethod.roll) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: l10n.levelUpRollDieButton,
                          onPressed: () => setState(() {
                            _rolledHp = _roller.rollDie(selectedClass.hitDie);
                          }),
                          icon: const Icon(Icons.casino_outlined),
                        ),
                      ],
                    ],
                  ),
                  if (needsSubclass) ...[
                    const SizedBox(height: 16),
                    Text(
                      l10n.levelUpSubclassTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    for (final sub in selectedClass.subclasses)
                      Card(
                        color: sub.id == _selectedSubclassId
                            ? colors.secondaryContainer
                            : null,
                        child: ListTile(
                          leading: Icon(
                            sub.id == _selectedSubclassId
                                ? Icons.check_circle
                                : Icons.circle_outlined,
                          ),
                          title: Text(sub.name.resolve().text),
                          subtitle: Text(
                            sub.description.resolve().text,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () =>
                              setState(() => _selectedSubclassId = sub.id),
                        ),
                      ),
                  ],
                  if (hasAsi) ...[
                    const SizedBox(height: 16),
                    Text(
                      '${l10n.levelUpAsiTitle} (${_asiPicks.length}/2)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final ability in Ability.values)
                          FilterChip(
                            label: Text(
                              '${ability.shortPtBr} '
                              '(${currentSheet.abilities[ability]}'
                              '${_asiPicks.where((a) => a == ability).isNotEmpty ? '+${_asiPicks.where((a) => a == ability).length}' : ''})',
                            ),
                            selected: _asiPicks.contains(ability),
                            onSelected: (_) => setState(() {
                              final countForAbility = _asiPicks
                                  .where((a) => a == ability)
                                  .length;
                              if (_asiPicks.length >= 2 &&
                                  countForAbility > 0) {
                                _asiPicks.remove(ability);
                              } else if (_asiPicks.length < 2) {
                                _asiPicks.add(ability);
                              } else {
                                _asiPicks.clear();
                                _asiPicks.add(ability);
                              }
                            }),
                          ),
                      ],
                    ),
                  ],
                  if (mcSkillsCount > 0) ...[
                    const SizedBox(height: 16),
                    Text(
                      l10n.levelUpMulticlassSkillsTitle(
                        _multiclassSkills.length,
                        mcSkillsCount,
                      ),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final skill
                            in (selectedClass
                                    .multiclass
                                    .skillChoicesFrom
                                    .isEmpty
                                ? Skill.values
                                : selectedClass.multiclass.skillChoicesFrom))
                          FilterChip(
                            label: Text(skill.ptBr),
                            selected: _multiclassSkills.contains(skill),
                            onSelected: (_) => setState(() {
                              if (_multiclassSkills.contains(skill)) {
                                _multiclassSkills.remove(skill);
                              } else if (doc.freeMode ||
                                  _multiclassSkills.length < mcSkillsCount) {
                                _multiclassSkills.add(skill);
                              }
                            }),
                          ),
                      ],
                    ),
                  ],
                  if (unlockedFeatures.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      l10n.levelUpUnlockedFeaturesTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    for (final feat in unlockedFeatures)
                      Card(
                        child: ExpansionTile(
                          title: Text(feat.name.resolve().text),
                          childrenPadding: const EdgeInsets.fromLTRB(
                            16,
                            0,
                            16,
                            12,
                          ),
                          children: [Text(feat.description.resolve().text)],
                        ),
                      ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _saving
                        ? null
                        : () => _confirm(doc, content, selectedClass),
                    icon: const Icon(Icons.upgrade),
                    label: Text(
                      l10n.levelUpConfirmButton(doc.levels.length + 1),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

import 'package:brom/app/providers.dart';
import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/features/characters/presentation/widgets/builder_steps.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:content_model/content_model.dart' hide Alignment;
import 'package:content_model/content_model.dart' as cm show Alignment;
import 'package:dnd_rules/dnd_rules.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

class CharacterBuilderScreen extends ConsumerStatefulWidget {
  const CharacterBuilderScreen({super.key});

  @override
  ConsumerState<CharacterBuilderScreen> createState() =>
      _CharacterBuilderScreenState();
}

class _CharacterBuilderScreenState
    extends ConsumerState<CharacterBuilderScreen> {
  static const int _totalSteps = 9;

  int _step = 0;
  final String _charId = const Uuid().v4();
  final DiceRoller _roller = DiceRoller();

  bool _freeMode = false;
  String? _raceRef;
  String? _subraceRef;
  String? _draconicAncestryId;
  String? _classRef;
  String? _subclassRef;
  String? _backgroundRef;

  final List<Skill> _customBgSkills = [];
  final List<String> _customBgLanguages = [];
  final List<String> _customBgTools = [];
  final TextEditingController _customBgNameCtrl = TextEditingController();
  final TextEditingController _customBgFeatureNameCtrl =
      TextEditingController();
  final TextEditingController _customBgFeatureDescCtrl =
      TextEditingController();

  AbilityGenerationMethod _abilityMethod =
      AbilityGenerationMethod.standardArray;
  Map<Ability, int> _baseAbilities = {
    Ability.str: 15,
    Ability.dex: 14,
    Ability.con: 13,
    Ability.intel: 12,
    Ability.wis: 10,
    Ability.cha: 8,
  };

  final List<Ability> _raceAbilityBonuses = [];
  final List<Skill> _classSkills = [];
  final List<Skill> _raceSkills = [];
  final List<String> _chosenLanguages = [];
  final List<String> _chosenTools = [];
  String? _highElfCantripId;

  String _equipmentMode = 'package';
  final Map<String, int> _equipmentGroups = {};

  final List<String> _chosenCantrips = [];
  final List<String> _chosenSpells = [];

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _personalityCtrl = TextEditingController();
  final TextEditingController _idealsCtrl = TextEditingController();
  final TextEditingController _bondsCtrl = TextEditingController();
  final TextEditingController _flawsCtrl = TextEditingController();
  final TextEditingController _backstoryCtrl = TextEditingController();
  cm.Alignment? _alignment;
  bool _saving = false;

  @override
  void dispose() {
    _customBgNameCtrl.dispose();
    _customBgFeatureNameCtrl.dispose();
    _customBgFeatureDescCtrl.dispose();
    _nameCtrl.dispose();
    _personalityCtrl.dispose();
    _idealsCtrl.dispose();
    _bondsCtrl.dispose();
    _flawsCtrl.dispose();
    _backstoryCtrl.dispose();
    super.dispose();
  }

  void _ensureDefaults(ContentIndex content) {
    final races = _sortedRaces(content);
    final classes = _sortedClasses(content);
    final backgrounds = _sortedBackgrounds(content);

    _raceRef ??=
        content.raceById('srd-5.1:race:human')?.id ?? races.firstOrNull?.id;
    final race = content.raceById(_raceRef);
    if (_subraceRef == null && race != null && race.subraces.isNotEmpty) {
      _subraceRef = race.subraces.first.id;
    }

    _classRef ??=
        content.classById('srd-5.1:class:fighter')?.id ??
        classes.firstOrNull?.id;
    final cls = content.classById(_classRef);
    if (_subclassRef == null &&
        cls != null &&
        cls.subclassLevel == 1 &&
        cls.subclasses.isNotEmpty) {
      _subclassRef = cls.subclasses.first.id;
    }

    _backgroundRef ??= backgrounds.firstOrNull?.id;
  }

  List<RaceEntry> _sortedRaces(ContentIndex content) =>
      content.races.values.toList()..sort(
        (a, b) => a.name.resolve().text.compareTo(b.name.resolve().text),
      );

  List<ClassEntry> _sortedClasses(ContentIndex content) =>
      content.classes.values.toList()..sort(
        (a, b) => a.name.resolve().text.compareTo(b.name.resolve().text),
      );

  List<BackgroundEntry> _sortedBackgrounds(ContentIndex content) =>
      content.backgrounds.values.toList()..sort(
        (a, b) => a.name.resolve().text.compareTo(b.name.resolve().text),
      );

  List<SpellEntry> _spellsForClass(
    ContentIndex content,
    String spellListClassId,
    int level,
  ) {
    final slug = spellListClassId.split(':').last;
    return content.spells.values
        .where(
          (s) =>
              s.level == level &&
              s.classes.any((c) => c == spellListClassId || c == slug),
        )
        .toList()
      ..sort((a, b) => a.name.resolve().text.compareTo(b.name.resolve().text));
  }

  CharacterDocument _buildDraft(ContentIndex content, {String? nameOverride}) {
    final now = DateTime.now();
    final race = content.raceById(_raceRef);
    final subrace = content.subraceById(_subraceRef);
    final cls = content.classById(_classRef);
    final bg = content.backgroundById(_backgroundRef);
    final subclass = content.subclassById(_subclassRef);

    // Split chosen languages neatly into race / subrace / background buckets.
    final raceLangLimit = race?.languageChoices ?? 0;
    final subLangLimit = subrace?.languageChoices ?? 0;
    final raceLangs = _chosenLanguages.take(raceLangLimit).toList();
    final subLangs = _chosenLanguages
        .skip(raceLangLimit)
        .take(subLangLimit)
        .toList();
    final bgLangs = _chosenLanguages
        .skip(raceLangLimit + subLangLimit)
        .toList();

    final choices = <CharacterChoice>[
      if (_raceAbilityBonuses.isNotEmpty)
        CharacterChoice(
          origin: 'race',
          key: 'ability_bonus',
          values: _raceAbilityBonuses.map((a) => a.code).toList(),
        ),
      if (_raceSkills.isNotEmpty)
        CharacterChoice(
          origin: 'race',
          key: 'skill',
          values: _raceSkills.map((s) => s.name).toList(),
        ),
      if (_draconicAncestryId != null)
        CharacterChoice(
          origin: 'race',
          key: 'draconic_ancestry',
          values: [_draconicAncestryId!],
        ),
      if (raceLangs.isNotEmpty)
        CharacterChoice(origin: 'race', key: 'language', values: raceLangs),
      if (subLangs.isNotEmpty)
        CharacterChoice(origin: 'subrace', key: 'language', values: subLangs),
      if (_highElfCantripId != null)
        CharacterChoice(
          origin: 'subrace',
          key: 'cantrip',
          values: [_highElfCantripId!],
        ),
      if (_backgroundRef == 'custom') ...[
        if (_customBgSkills.isNotEmpty)
          CharacterChoice(
            origin: 'background',
            key: 'skill',
            values: _customBgSkills.map((s) => s.name).toList(),
          ),
        if (_customBgLanguages.isNotEmpty)
          CharacterChoice(
            origin: 'background',
            key: 'language',
            values: _customBgLanguages,
          ),
        if (_customBgTools.isNotEmpty)
          CharacterChoice(
            origin: 'background',
            key: 'tool',
            values: _customBgTools,
          ),
        CharacterChoice(
          origin: 'background',
          key: 'custom_meta',
          values: [
            _customBgNameCtrl.text.trim(),
            _customBgFeatureNameCtrl.text.trim(),
            _customBgFeatureDescCtrl.text.trim(),
          ],
        ),
      ] else if (bgLangs.isNotEmpty)
        CharacterChoice(origin: 'background', key: 'language', values: bgLangs),
      if (cls != null && _classSkills.isNotEmpty)
        CharacterChoice(
          origin: cls.id,
          key: 'skill',
          values: _classSkills.map((s) => s.name).toList(),
        ),
      if (cls != null && _chosenTools.isNotEmpty)
        CharacterChoice(origin: cls.id, key: 'tool', values: _chosenTools),
      if (cls != null)
        CharacterChoice(
          origin: cls.id,
          key: 'equipment_mode',
          values: [_equipmentMode],
        ),
    ];

    final (inventory, currency) = _materializeGear(content, cls, bg);

    final spellEntries = <CharacterSpellEntry>[];
    if (cls != null && cls.spellcasting != null) {
      final isSpellbook =
          cls.spellcasting!.preparation == SpellPreparationMode.spellbook;
      final alwaysSet =
          subclass?.alwaysPreparedSpellsByLevel[1]?.toSet() ?? const <String>{};
      for (final spId in alwaysSet) {
        spellEntries.add(
          CharacterSpellEntry(
            spellRef: spId,
            classRef: cls.id,
            prepared: true,
            alwaysPrepared: true,
          ),
        );
      }
      for (final cantripId in _chosenCantrips) {
        spellEntries.add(
          CharacterSpellEntry(
            spellRef: cantripId,
            classRef: cls.id,
            prepared: true,
          ),
        );
      }
      for (final spId in _chosenSpells) {
        if (alwaysSet.contains(spId)) continue;
        spellEntries.add(
          CharacterSpellEntry(
            spellRef: spId,
            classRef: cls.id,
            prepared: !isSpellbook || spellEntries.length < 4,
            inSpellbook: isSpellbook,
          ),
        );
      }
    }

    final rawName = (nameOverride ?? _nameCtrl.text).trim();
    final draft = CharacterDocument(
      id: _charId,
      name: rawName,
      freeMode: _freeMode,
      raceRef: _raceRef ?? '',
      subraceRef: _subraceRef,
      backgroundRef: _backgroundRef,
      abilityMethod: _abilityMethod,
      baseAbilities: Map<Ability, int>.from(_baseAbilities),
      levels: [if (cls != null) ClassLevelEntry(classRef: cls.id)],
      subclasses: {
        if (cls != null && _subclassRef != null) cls.id: _subclassRef!,
      },
      choices: choices,
      spells: spellEntries,
      inventory: inventory,
      currency: currency,
      state: const CharacterState(hpCurrent: 1),
      details: CharacterDetails(
        alignment: _alignment,
        personalityTraits: _personalityCtrl.text.trim(),
        ideals: _idealsCtrl.text.trim(),
        bonds: _bondsCtrl.text.trim(),
        flaws: _flawsCtrl.text.trim(),
        backstory: _backstoryCtrl.text.trim(),
      ),
      createdAt: now,
      updatedAt: now,
    );

    final computed = computeSheet(draft, content);
    return draft.copyWith(
      state: draft.state.copyWith(hpCurrent: computed.hpMax.total),
    );
  }

  (List<InventoryItemEntry>, Currency) _materializeGear(
    ContentIndex content,
    ClassEntry? cls,
    BackgroundEntry? bg,
  ) {
    if (_equipmentMode == 'gold') {
      final gp =
          (cls?.startingGoldAverageGp ?? 100) + (bg?.startingGoldGp ?? 0);
      return (const [], Currency(gp: gp));
    }

    final grants = <EquipmentGrant>[
      ...?bg?.startingEquipment,
      ...?cls?.startingEquipmentFixed,
    ];
    if (cls != null) {
      for (final group in cls.startingEquipmentChoices) {
        final idx = (_equipmentGroups[group.key] ?? 0).clamp(
          0,
          group.options.isEmpty ? 0 : group.options.length - 1,
        );
        if (group.options.isNotEmpty) {
          grants.addAll(group.options[idx].items);
        }
      }
    }

    var equippedArmor = false;
    var equippedShield = false;
    var equippedWeapons = 0;
    final entries = <InventoryItemEntry>[];
    for (var i = 0; i < grants.length; i++) {
      final grant = grants[i];
      final item = content.itemById(grant.itemRef);
      var shouldEquip = false;
      if (item != null) {
        if (item.category == ItemCategory.armor && !equippedArmor) {
          shouldEquip = true;
          equippedArmor = true;
        } else if (item.category == ItemCategory.shield && !equippedShield) {
          shouldEquip = true;
          equippedShield = true;
        } else if (item.category == ItemCategory.weapon &&
            equippedWeapons < 2) {
          shouldEquip = true;
          equippedWeapons++;
        }
      }
      entries.add(
        InventoryItemEntry(
          id: 'start-$i',
          itemRef: grant.itemRef,
          qty: grant.qty,
          equipped: shouldEquip,
        ),
      );
    }
    return (entries, Currency(gp: bg?.startingGoldGp ?? 0));
  }

  void _selectRace(RaceEntry race) {
    setState(() {
      _raceRef = race.id;
      _subraceRef = race.subraces.firstOrNull?.id;
      _draconicAncestryId = null;
      _raceAbilityBonuses.clear();
      _raceSkills.clear();
      _chosenLanguages.clear();
      _highElfCantripId = null;
    });
  }

  void _selectClass(ClassEntry cls) {
    setState(() {
      _classRef = cls.id;
      _subclassRef = cls.subclassLevel == 1
          ? cls.subclasses.firstOrNull?.id
          : null;
      _classSkills.clear();
      _chosenTools.clear();
      _equipmentGroups.clear();
      _chosenCantrips.clear();
      _chosenSpells.clear();
    });
  }

  void _changeAbilityMethod(AbilityGenerationMethod method) {
    setState(() {
      _abilityMethod = method;
      if (method == AbilityGenerationMethod.standardArray) {
        _baseAbilities = {
          Ability.str: 15,
          Ability.dex: 14,
          Ability.con: 13,
          Ability.intel: 12,
          Ability.wis: 10,
          Ability.cha: 8,
        };
      } else if (method == AbilityGenerationMethod.pointBuy) {
        _baseAbilities = {
          for (final a in Ability.values)
            a: (_baseAbilities[a] ?? 10).clamp(8, 15),
        };
      } else if (method == AbilityGenerationMethod.rolled) {
        _rerollAbilities();
      } else if (method == AbilityGenerationMethod.manual) {
        _baseAbilities = {
          for (final a in Ability.values)
            a: (_baseAbilities[a] ?? 10).clamp(1, 20),
        };
      }
    });
  }

  void _rerollAbilities() {
    final rolls = List<int>.generate(6, (_) => _roller.roll4d6DropLowest())
      ..sort((a, b) => b.compareTo(a));
    _baseAbilities = {
      for (var i = 0; i < Ability.values.length; i++)
        Ability.values[i]: rolls[i],
    };
  }

  Future<void> _saveCharacter(ContentIndex content) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final l10n = AppLocalizations.of(context);
      final name = _nameCtrl.text.trim().isEmpty
          ? l10n.builderDefaultHeroName
          : _nameCtrl.text.trim();
      final doc = _buildDraft(content, nameOverride: name);
      final summary = buildCharacterSummary(doc, content);
      await ref.read(characterRepositoryProvider).save(doc, summary: summary);
      if (mounted) {
        context.go('/characters/${Uri.encodeComponent(doc.id)}');
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  String _stepTitle(AppLocalizations l10n, int index) {
    return switch (index) {
      0 => l10n.builderStepRace,
      1 => l10n.builderStepClass,
      2 => l10n.builderStepAbilities,
      3 => l10n.builderStepBackground,
      4 => l10n.builderStepProficiencies,
      5 => l10n.builderStepEquipment,
      6 => l10n.builderStepSpells,
      7 => l10n.builderStepDetails,
      _ => l10n.builderStepReview,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final contentAsync = ref.watch(activeContentIndexProvider);
    final unitSystem =
        ref.watch(unitSystemControllerProvider).value ?? UnitSystem.metric;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.builderTitle),
        actions: [
          Tooltip(
            message: l10n.builderFreeModeTooltip,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.builderFreeModeLabel,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                Switch(
                  value: _freeMode,
                  onChanged: (v) => setState(() {
                    _freeMode = v;
                    if (!v &&
                        _abilityMethod == AbilityGenerationMethod.manual) {
                      _abilityMethod = AbilityGenerationMethod.pointBuy;
                      _baseAbilities = {
                        for (final a in Ability.values)
                          a: (_baseAbilities[a] ?? 10).clamp(8, 15),
                      };
                    }
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
      body: contentAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.commonErrorLoading)),
        data: (content) {
          _ensureDefaults(content);
          final races = _sortedRaces(content);
          final classes = _sortedClasses(content);
          final backgrounds = _sortedBackgrounds(content);
          final race = content.raceById(_raceRef);
          final subrace = content.subraceById(_subraceRef);
          final cls = content.classById(_classRef);
          final subclass = content.subclassById(_subclassRef);
          final bg = content.backgroundById(_backgroundRef);

          final draft = _buildDraft(
            content,
            nameOverride: _nameCtrl.text.trim().isEmpty
                ? l10n.builderDefaultHeroName
                : _nameCtrl.text.trim(),
          );
          final sheet = computeSheet(draft, content);
          final colors = Theme.of(context).colorScheme;

          return Column(
            children: [
              // Step progress + live computed stats preview strip
              Container(
                width: double.infinity,
                color: colors.surfaceContainerLow,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.builderStepLabel(
                        _step + 1,
                        _totalSteps,
                        _stepTitle(l10n, _step),
                      ),
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(value: (_step + 1) / _totalSteps),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _PreviewPill(
                            label: l10n.sheetHpLabel,
                            value: '${sheet.hpMax.total}',
                          ),
                          const SizedBox(width: 8),
                          _PreviewPill(
                            label: l10n.sheetAcLabel,
                            value: '${sheet.armorClass.total}',
                          ),
                          const SizedBox(width: 8),
                          _PreviewPill(
                            label: l10n.sheetInitiativeLabel,
                            value: sheet.initiative.formatSigned(),
                          ),
                          const SizedBox(width: 8),
                          _PreviewPill(
                            label: l10n.sheetSpeedLabel,
                            value: formatDistanceFt(
                              sheet.speedFt.total,
                              unitSystem,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _PreviewPill(
                            label: l10n.sheetProficiencyLabel,
                            value: '+${sheet.proficiencyBonus}',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: switch (_step) {
                  0 => BuilderRaceStep(
                    races: races,
                    selectedRaceId: _raceRef ?? '',
                    selectedSubraceId: _subraceRef,
                    selectedDraconicAncestryId: _draconicAncestryId,
                    unitSystem: unitSystem,
                    onSelectRace: _selectRace,
                    onSelectSubrace: (sub) => setState(() {
                      _subraceRef = sub.id;
                      _highElfCantripId = null;
                    }),
                    onSelectDraconicAncestry: (id) =>
                        setState(() => _draconicAncestryId = id),
                  ),
                  1 => BuilderClassStep(
                    classes: classes,
                    selectedClassId: _classRef ?? '',
                    selectedSubclassId: _subclassRef,
                    onSelectClass: _selectClass,
                    onSelectSubclass: (sub) =>
                        setState(() => _subclassRef = sub.id),
                  ),
                  2 => BuilderAbilitiesStep(
                    method: _abilityMethod,
                    freeMode: _freeMode,
                    baseAbilities: _baseAbilities,
                    finalAbilities: sheet.abilities,
                    race: race,
                    chosenRaceBonuses: _raceAbilityBonuses,
                    onChangeMethod: _changeAbilityMethod,
                    onSetBaseScore: (ability, val) =>
                        setState(() => _baseAbilities[ability] = val),
                    onSwapStandardArray: (a, b) => setState(() {
                      final tmp = _baseAbilities[a]!;
                      _baseAbilities[a] = _baseAbilities[b]!;
                      _baseAbilities[b] = tmp;
                    }),
                    onRerollAll: () => setState(_rerollAbilities),
                    onToggleRaceBonus: (ability) => setState(() {
                      if (_raceAbilityBonuses.contains(ability)) {
                        _raceAbilityBonuses.remove(ability);
                      } else if (_freeMode ||
                          _raceAbilityBonuses.length <
                              (race?.abilityBonusChoices ?? 0)) {
                        _raceAbilityBonuses.add(ability);
                      }
                    }),
                  ),
                  3 => BuilderBackgroundStep(
                    backgrounds: backgrounds,
                    selectedBackgroundId: _backgroundRef,
                    customBgNameController: _customBgNameCtrl,
                    customBgFeatureNameController: _customBgFeatureNameCtrl,
                    customBgFeatureDescController: _customBgFeatureDescCtrl,
                    customBgSkills: _customBgSkills,
                    customBgLanguages: _customBgLanguages,
                    customBgTools: _customBgTools,
                    onSelect: (selected) => setState(() {
                      _backgroundRef = selected.id;
                      _chosenLanguages.clear();
                    }),
                    onSelectCustom: () => setState(() {
                      _backgroundRef = 'custom';
                      _chosenLanguages.clear();
                    }),
                    onToggleCustomSkill: (skill) => setState(() {
                      if (_customBgSkills.contains(skill)) {
                        _customBgSkills.remove(skill);
                      } else if (_freeMode || _customBgSkills.length < 2) {
                        _customBgSkills.add(skill);
                      }
                    }),
                    onToggleCustomLanguage: (lang) => setState(() {
                      final totalExtras =
                          _customBgLanguages.length + _customBgTools.length;
                      if (_customBgLanguages.contains(lang)) {
                        _customBgLanguages.remove(lang);
                      } else if (_freeMode || totalExtras < 2) {
                        _customBgLanguages.add(lang);
                      }
                    }),
                    onToggleCustomTool: (tool) => setState(() {
                      final totalExtras =
                          _customBgLanguages.length + _customBgTools.length;
                      if (_customBgTools.contains(tool)) {
                        _customBgTools.remove(tool);
                      } else if (_freeMode || totalExtras < 2) {
                        _customBgTools.add(tool);
                      }
                    }),
                  ),
                  4 => BuilderProficienciesStep(
                    cls: cls,
                    race: race,
                    subrace: subrace,
                    background: bg,
                    wizardCantrips: _spellsForClass(
                      content,
                      subrace?.cantripClassRef ?? 'srd-5.1:class:wizard',
                      0,
                    ),
                    classSkills: _classSkills,
                    raceSkills: _raceSkills,
                    chosenLanguages: _chosenLanguages,
                    chosenTools: _chosenTools,
                    highElfCantripId: _highElfCantripId,
                    onToggleClassSkill: (skill) => setState(() {
                      if (_classSkills.contains(skill)) {
                        _classSkills.remove(skill);
                      } else if (_freeMode ||
                          _classSkills.length < (cls?.skillChoicesCount ?? 0)) {
                        _classSkills.add(skill);
                      }
                    }),
                    onToggleRaceSkill: (skill) => setState(() {
                      if (_raceSkills.contains(skill)) {
                        _raceSkills.remove(skill);
                      } else if (_freeMode ||
                          _raceSkills.length < (race?.skillChoicesCount ?? 0)) {
                        _raceSkills.add(skill);
                      }
                    }),
                    onToggleLanguage: (lang) => setState(() {
                      final maxLangs =
                          (race?.languageChoices ?? 0) +
                          (subrace?.languageChoices ?? 0) +
                          (bg?.languageChoices ?? 0);
                      if (_chosenLanguages.contains(lang)) {
                        _chosenLanguages.remove(lang);
                      } else if (_freeMode ||
                          _chosenLanguages.length < maxLangs) {
                        _chosenLanguages.add(lang);
                      }
                    }),
                    onToggleTool: (tool) => setState(() {
                      if (_chosenTools.contains(tool)) {
                        _chosenTools.remove(tool);
                      } else if (_freeMode ||
                          _chosenTools.length < (cls?.toolChoicesCount ?? 0)) {
                        _chosenTools.add(tool);
                      }
                    }),
                    onSelectHighElfCantrip: (spId) =>
                        setState(() => _highElfCantripId = spId),
                  ),
                  5 => BuilderEquipmentStep(
                    cls: cls,
                    content: content,
                    equipmentMode: _equipmentMode,
                    groupSelections: _equipmentGroups,
                    onChangeMode: (mode) =>
                        setState(() => _equipmentMode = mode),
                    onSelectGroupOption: (key, idx) =>
                        setState(() => _equipmentGroups[key] = idx),
                  ),
                  6 => BuilderSpellsStep(
                    cls: cls,
                    subclass: subclass,
                    spellcasting: cls != null
                        ? sheet.spellcastingByClass[cls.id]
                        : null,
                    unitSystem: unitSystem,
                    availableCantrips: cls?.spellcasting != null
                        ? _spellsForClass(
                            content,
                            cls!.spellcasting!.spellListClassId,
                            0,
                          )
                        : const [],
                    availableLevel1Spells: cls?.spellcasting != null
                        ? _spellsForClass(
                            content,
                            cls!.spellcasting!.spellListClassId,
                            1,
                          )
                        : const [],
                    chosenCantrips: _chosenCantrips,
                    chosenSpells: _chosenSpells,
                    onToggleCantrip: (spId) {
                      final allowed =
                          (cls != null
                              ? sheet
                                    .spellcastingByClass[cls.id]
                                    ?.cantripsAllowed
                              : null) ??
                          0;
                      if (_chosenCantrips.contains(spId)) {
                        setState(() => _chosenCantrips.remove(spId));
                      } else if (_freeMode ||
                          _chosenCantrips.length < allowed) {
                        setState(() => _chosenCantrips.add(spId));
                      } else {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                l10n.builderSpellsLimitReached(allowed),
                              ),
                            ),
                          );
                      }
                    },
                    onToggleSpell: (spId) {
                      final allowed = cls != null
                          ? sheet.spellcastingByClass[cls.id]?.spellsAllowed
                          : null;
                      if (_chosenSpells.contains(spId)) {
                        setState(() => _chosenSpells.remove(spId));
                      } else if (_freeMode ||
                          allowed == null ||
                          _chosenSpells.length < allowed) {
                        setState(() => _chosenSpells.add(spId));
                      } else {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                l10n.builderSpellsLimitReached(allowed),
                              ),
                            ),
                          );
                      }
                    },
                  ),
                  7 => BuilderDetailsStep(
                    nameController: _nameCtrl,
                    alignment: _alignment,
                    personalityController: _personalityCtrl,
                    idealsController: _idealsCtrl,
                    bondsController: _bondsCtrl,
                    flawsController: _flawsCtrl,
                    backstoryController: _backstoryCtrl,
                    onSelectAlignment: (a) => setState(() => _alignment = a),
                  ),
                  _ => BuilderReviewStep(
                    heroName: draft.name,
                    summary: buildCharacterSummary(draft, content),
                    sheet: sheet,
                    unitSystem: unitSystem,
                  ),
                },
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Row(
                    children: [
                      if (_step > 0)
                        OutlinedButton(
                          onPressed: _saving
                              ? null
                              : () => setState(() => _step--),
                          child: Text(l10n.builderBack),
                        ),
                      const Spacer(),
                      if (_step < _totalSteps - 1)
                        FilledButton(
                          onPressed: () => setState(() => _step++),
                          child: Text(l10n.builderNext),
                        )
                      else
                        FilledButton.icon(
                          onPressed: _saving
                              ? null
                              : () => _saveCharacter(content),
                          icon: const Icon(Icons.check),
                          label: Text(l10n.builderSave),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PreviewPill extends StatelessWidget {
  const _PreviewPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label: $value',
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

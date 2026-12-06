import 'dart:convert';
import 'dart:io';

import 'package:content_model/content_model.dart';
import 'package:content_pipeline/src/html_sanitizer.dart';
import 'package:path/path.dart' as p;

/// Summary of generated character-building SRD 5.1 content.
class CharacterContentStats {
  const CharacterContentStats({
    required this.racesTotal,
    required this.racesTranslated,
    required this.classesTotal,
    required this.classesTranslated,
    required this.subclassesTotal,
    required this.subclassesTranslated,
    required this.backgroundsTotal,
    required this.backgroundsTranslated,
    required this.races,
    required this.classes,
    required this.backgrounds,
  });

  final int racesTotal;
  final int racesTranslated;
  final int classesTotal;
  final int classesTranslated;
  final int subclassesTotal;
  final int subclassesTranslated;
  final int backgroundsTotal;
  final int backgroundsTranslated;
  final List<RaceEntry> races;
  final List<ClassEntry> classes;
  final List<BackgroundEntry> backgrounds;
}

class SrdCharacterBuilder {
  const SrdCharacterBuilder._();

  static const String packId = 'srd-5.1';

  static const Map<String, String> _racePtNames = {
    'dragonborn': 'Draconato',
    'halfling': 'Pequenino',
  };

  static const Map<String, String> _subclassBabeleAliases = {
    'berserker': 'Path of the Berserker',
    'lore': 'College of Lore',
    'life': 'Life Domain',
    'land': 'Circle of the Land',
    'open hand': 'Way of the Open Hand',
    'devotion': 'Oath of Devotion',
    'draconic': 'Draconic Bloodline',
    'fiend': 'The Fiend',
    'evocation': 'School of Evocation',
  };

  static const Map<String, String> _traitPtNames = {
    'darkvision': 'Visão no Escuro',
    'dwarven-combat-training': 'Treinamento Anão em Combate',
    'tool-proficiency': 'Proficiência com Ferramenta',
    'dwarven-toughness': 'Tenacidade Anã',
    'keen-senses': 'Sentidos Aguçados',
    'elf-weapon-training': 'Treinamento Élfico com Armas',
    'high-elf-cantrip': 'Truque de Alto Elfo',
    'extra-language': 'Idioma Adicional',
    'draconic-ancestry': 'Ancestralidade Dracônica',
    'skill-versatility': 'Versatilidade em Perícia',
    'menacing': 'Ameaçador',
  };

  static const Map<String, String> _traitPtDescriptions = {
    'darkvision':
        'Você enxerga na penumbra a até 18 metros como se fosse luz plena, e na escuridão como se fosse penumbra (em tons de cinza).',
    'draconic-ancestry':
        'Você possui ancestralidade dracônica. Escolha um tipo de dragão para definir sua Arma de Sopro e sua resistência a dano.',
    'dwarven-combat-training':
        'Você tem proficiência com machado de batalha, machadinha, martelo leve e martelo de guerra.',
    'tool-proficiency':
        'Você adquire proficiência com uma ferramenta de artesão à sua escolha: ferramentas de ferreiro, suprimentos de cervejeiro ou ferramentas de pedreiro.',
    'keen-senses': 'Você tem proficiência na perícia Percepção.',
    'skill-versatility':
        'Você adquire proficiência em duas perícias à sua escolha.',
    'menacing': 'Você adquire proficiência na perícia Intimidação.',
  };

  static const Map<String, String> _featureBabeleBySlug = {
    'spellcasting-bard': 'u4nlajxetjhju31v',
    'spellcasting-cleric': 'v4gkwlhaq9vuqza7',
    'spellcasting-druid': 'i6tpm3fnk13ftc9v',
    'spellcasting-paladin': 'ihoqhsmvzlydbphx',
    'spellcasting-ranger': 'u6xv3ki3txrrd7zg',
    'spellcasting-sorcerer': 'oygrf3zjtv2t7z0y',
    'spellcasting-wizard': 'gbno5evpaqr8ivkl',
    'fighter-fighting-style': 'fbexzwnweal2kw9c',
    'paladin-fighting-style': 'ho7dvxbloyflfbhk',
    'ranger-fighting-style': 'nja3isvmyj3uprvm',
    'bard-expertise-1': 'aqlg7bwdrnm4hr9s',
    'bard-expertise-2': 'aqlg7bwdrnm4hr9s',
    'rogue-expertise-1': '3sypftqknbbvnhrh',
    'rogue-expertise-2': '3sypftqknbbvnhrh',
    'channel-divinity-1-rest': 'ypilqekgalron7ij',
    'channel-divinity-2-rest': 'ypilqekgalron7ij',
    'channel-divinity-3-rest': 'ypilqekgalron7ij',
    'channel-divinity': '8m7uophbtxoxxjso',
    'sorcerous-origin': 'sorcerous origins',
    'druid-timeless-body': 'cvdeqo0ow1wjt7wl',
    'monk-timeless-body': 'gdh8pmrkvlhanmei',
    'barbarian-extra-attack': 'xogobnfwmcahxppo',
    'monk-extra-attack': 'xogobnfwmcahxppo',
    'paladin-extra-attack': 'xogobnfwmcahxppo',
    'ranger-extra-attack': 'xogobnfwmcahxppo',
    'fighter-extra-attack-1': 'q9g1mlxulzyxjqmg',
    'fighter-extra-attack-2': 'q9g1mlxulzyxjqmg',
    'fighter-extra-attack-3': 'q9g1mlxulzyxjqmg',
  };

  static const Map<String, int> _subclassLevels = {
    'cleric': 1,
    'sorcerer': 1,
    'warlock': 1,
    'druid': 2,
    'wizard': 2,
  };

  static const Map<String, ({String dice, int avgGp})> _startingGold = {
    'barbarian': (dice: '2d4x10', avgGp: 50),
    'bard': (dice: '5d4x10', avgGp: 125),
    'cleric': (dice: '5d4x10', avgGp: 125),
    'druid': (dice: '2d4x10', avgGp: 50),
    'fighter': (dice: '5d4x10', avgGp: 125),
    'monk': (dice: '5d4', avgGp: 12),
    'paladin': (dice: '5d4x10', avgGp: 125),
    'ranger': (dice: '5d4x10', avgGp: 125),
    'rogue': (dice: '4d4x10', avgGp: 100),
    'sorcerer': (dice: '3d4x10', avgGp: 75),
    'warlock': (dice: '4d4x10', avgGp: 100),
    'wizard': (dice: '4d4x10', avgGp: 100),
  };

  static const Map<String, List<Ability>> _primaryAbilities = {
    'barbarian': [Ability.str],
    'bard': [Ability.cha],
    'cleric': [Ability.wis],
    'druid': [Ability.wis],
    'fighter': [Ability.str, Ability.dex],
    'monk': [Ability.dex, Ability.wis],
    'paladin': [Ability.str, Ability.cha],
    'ranger': [Ability.dex, Ability.wis],
    'rogue': [Ability.dex],
    'sorcerer': [Ability.cha],
    'warlock': [Ability.cha],
    'wizard': [Ability.intel],
  };

  static CharacterContentStats build({
    required String seedDir,
    required String babeleDir,
    required void Function(String) guardNot2024,
  }) {
    final racesPath = p.join(seedDir, '5e-SRD-Races.json');
    final subracesPath = p.join(seedDir, '5e-SRD-Subraces.json');
    final traitsPath = p.join(seedDir, '5e-SRD-Traits.json');
    final classesPath = p.join(seedDir, '5e-SRD-Classes.json');
    final subclassesPath = p.join(seedDir, '5e-SRD-Subclasses.json');
    final levelsPath = p.join(seedDir, '5e-SRD-Levels.json');
    final featuresPath = p.join(seedDir, '5e-SRD-Features.json');
    final bgsPath = p.join(seedDir, '5e-SRD-Backgrounds.json');

    final babeleRacesPath = p.join(babeleDir, 'dnd5e.races.json');
    final babeleClassesPath = p.join(babeleDir, 'dnd5e.classes.json');
    final babeleSubclassesPath = p.join(babeleDir, 'dnd5e.subclasses.json');
    final babeleFeaturesPath = p.join(babeleDir, 'dnd5e.classfeatures.json');
    final babeleBgsPath = p.join(babeleDir, 'dnd5e.backgrounds.json');

    for (final path in [
      babeleRacesPath,
      babeleClassesPath,
      babeleSubclassesPath,
      babeleFeaturesPath,
      babeleBgsPath,
    ]) {
      guardNot2024(path);
    }

    final babeleRaces = _readBabele(babeleRacesPath);
    final babeleClasses = _readBabele(babeleClassesPath);
    final babeleSubclasses = _readBabele(babeleSubclassesPath);
    final babeleFeatures = _readBabele(babeleFeaturesPath);
    final babeleBgs = _readBabele(babeleBgsPath);

    final traitsByIndex = {
      for (final t in _readJsonList(traitsPath)) t['index'] as String: t,
    };
    final subracesRaw = _readJsonList(subracesPath);
    final racesRaw = _readJsonList(racesPath);
    final featuresByIndex = {
      for (final f in _readJsonList(featuresPath)) f['index'] as String: f,
    };
    final levelsRaw = _readJsonList(levelsPath);
    final subclassesRaw = _readJsonList(subclassesPath);
    final classesRaw = _readJsonList(classesPath);
    final bgsRaw = _readJsonList(bgsPath);

    // 1. Build races & subraces
    var racesTranslated = 0;
    final races = <RaceEntry>[];
    for (final raw in racesRaw) {
      final slug = raw['index'] as String;
      final enName = raw['name'] as String;
      final babele = babeleRaces[enName.toLowerCase()];
      final overridePt = _racePtNames[slug];
      final ptName = overridePt ?? (babele?['name'] as String?);
      if (ptName != null && ptName.isNotEmpty) racesTranslated++;

      final raceSubraces =
          subracesRaw
              .where(
                (s) => (s['race'] as Map<String, dynamic>)['index'] == slug,
              )
              .map((s) => _buildSubrace(s, slug, traitsByIndex, babeleRaces))
              .toList()
            ..sort((a, b) => a.id.compareTo(b.id));

      final raceTraits = _extractRefList(raw['traits'])
          .map((tIndex) => _buildTrait(tIndex, traitsByIndex, babeleRaces))
          .whereType<FeatureEntry>()
          .toList();
      if (slug == 'dwarf') {
        raceTraits.add(
          FeatureEntry(
            id: '$packId:trait:dwarven-speed',
            source: packId,
            name: const LocalizedText({
              'en': 'Speed',
              'pt-BR': 'Deslocamento Anão',
            }),
            description: LocalizedText({
              'en':
                  raw['speed_desc'] as String? ??
                  'Your speed is not reduced by wearing heavy armor.',
              'pt-BR':
                  'Seu deslocamento não é reduzido por vestir armadura pesada.',
            }),
            effects: const [
              FeatureEffect(
                kind: FeatureEffectKind.heavyArmorSpeedIgnore,
                note: 'Armadura pesada não reduz deslocamento',
              ),
            ],
          ),
        );
      }

      final hasDarkvision = raceTraits.any((t) => t.id.endsWith(':darkvision'));
      final abilityBonuses = _parseAbilityBonuses(raw['ability_bonuses']);
      final abilityBonusOptions =
          raw['ability_bonus_options'] as Map<String, dynamic>?;
      final bonusChoices = abilityBonusOptions?['choose'] as int? ?? 0;

      final langOpts = raw['language_options'] as Map<String, dynamic>?;
      final profOpts =
          raw['starting_proficiency_options'] as Map<String, dynamic>?;
      final skillOpts = _parseSkillOptions(profOpts);

      final descPtHtml = babele?['description'] as String?;
      final descEn = [
        raw['age'],
        raw['alignment'],
        raw['size_description'],
        raw['language_desc'],
      ].whereType<String>().join('\n\n');

      races.add(
        RaceEntry(
          id: '$packId:race:$slug',
          source: packId,
          name: LocalizedText({
            'en': enName,
            if (ptName != null && ptName.isNotEmpty) 'pt-BR': ptName,
          }),
          description: LocalizedText({
            'en': descEn,
            if (descPtHtml != null && descPtHtml.trim().isNotEmpty)
              'pt-BR': HtmlSanitizer.toMarkdown(descPtHtml),
          }),
          size: _parseSize(raw['size'] as String? ?? 'Medium'),
          speedFt: raw['speed'] as int? ?? 30,
          darkvisionFt: hasDarkvision ? 60 : null,
          abilityBonuses: abilityBonuses,
          abilityBonusChoices: bonusChoices,
          abilityBonusExcluded: slug == 'half-elf'
              ? const [Ability.cha]
              : const [],
          languages: _extractLanguageNames(raw['languages']),
          languageChoices: langOpts?['choose'] as int? ?? 0,
          skillChoicesCount: skillOpts.count,
          skillChoicesFrom: skillOpts.skills,
          proficiencies: _extractProficiencyIds(raw['starting_proficiencies']),
          traits: raceTraits,
          subraces: raceSubraces,
        ),
      );
    }
    races.sort((a, b) => a.id.compareTo(b.id));

    // 2. Build classes & subclasses
    var classesTranslated = 0;
    var subclassesTotal = 0;
    var subclassesTranslated = 0;
    final classes = <ClassEntry>[];

    for (final raw in classesRaw) {
      final slug = raw['index'] as String;
      final enName = raw['name'] as String;
      final babele = babeleClasses[enName.toLowerCase()];
      final ptName = babele?['name'] as String?;
      if (ptName != null && ptName.isNotEmpty) classesTranslated++;

      final classLevels =
          levelsRaw
              .where(
                (l) =>
                    (l['class'] as Map<String, dynamic>)['index'] == slug &&
                    l['subclass'] == null,
              )
              .toList()
            ..sort((a, b) => (a['level'] as int).compareTo(b['level'] as int));

      final featuresByLevel = <int, List<FeatureEntry>>{};
      final asiLevels = <int>[];
      var prevAsiCount = 0;
      for (final lvlMap in classLevels) {
        final lvl = lvlMap['level'] as int;
        final asiCount =
            lvlMap['ability_score_bonuses'] as int? ?? prevAsiCount;
        if (asiCount > prevAsiCount) {
          asiLevels.add(lvl);
          prevAsiCount = asiCount;
        }
        final fList = <FeatureEntry>[];
        for (final fIndex in _extractRefList(lvlMap['features'])) {
          final built = _buildClassFeature(
            fIndex,
            lvl,
            featuresByIndex,
            babeleFeatures,
          );
          if (built != null) fList.add(built);
        }
        if (fList.isNotEmpty) {
          featuresByLevel[lvl] = fList;
        }
      }

      final classSubclasses = <SubclassEntry>[];
      for (final subRaw in subclassesRaw.where(
        (s) => (s['class'] as Map<String, dynamic>)['index'] == slug,
      )) {
        subclassesTotal++;
        final builtSub = _buildSubclass(
          subRaw,
          slug,
          levelsRaw,
          featuresByIndex,
          babeleSubclasses,
          babeleFeatures,
        );
        if ((builtSub.name.ptBr ?? '').isNotEmpty) {
          subclassesTranslated++;
        }
        classSubclasses.add(builtSub);
      }
      classSubclasses.sort((a, b) => a.id.compareTo(b.id));

      final profList = _extractProficiencyIds(raw['proficiencies']);
      final armorProfs = profList
          .where((p) => p.startsWith('armor:') || p == 'shield')
          .toList();
      final weaponProfs = profList
          .where((p) => p.startsWith('weapon:'))
          .toList();
      final toolProfs = profList.where((p) => p.startsWith('tool:')).toList();

      final savingThrows = (raw['saving_throws'] as List<Object?>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map((m) => _parseAbility(m['index'] as String))
          .whereType<Ability>()
          .toList();

      final profChoices =
          (raw['proficiency_choices'] as List<Object?>? ?? const [])
              .whereType<Map<String, dynamic>>()
              .toList();
      var skillChoicesCount = 0;
      var skillChoicesFrom = <Skill>[];
      var toolChoicesCount = 0;
      String? toolChoicesNote;
      for (final pc in profChoices) {
        final desc = pc['desc'] as String? ?? '';
        final parsed = _parseSkillOptions(pc);
        if (parsed.skills.isNotEmpty) {
          skillChoicesCount = parsed.count;
          skillChoicesFrom = parsed.skills;
        } else if (desc.toLowerCase().contains('skill')) {
          // Bard: choose any 3 skills
          skillChoicesCount = pc['choose'] as int? ?? 3;
          skillChoicesFrom = Skill.values;
        } else {
          toolChoicesCount += pc['choose'] as int? ?? 1;
          toolChoicesNote = desc;
        }
      }

      final spellcasting = _buildClassSpellcasting(slug, raw, classLevels);
      final multiclass = _buildMulticlass(
        raw['multi_classing'] as Map<String, dynamic>?,
      );
      final fixedEquip =
          (raw['starting_equipment'] as List<Object?>? ?? const [])
              .whereType<Map<String, dynamic>>()
              .map((e) {
                final eq = e['equipment'] as Map<String, dynamic>;
                return EquipmentGrant(
                  itemRef: '$packId:item:${eq['index']}',
                  qty: e['quantity'] as int? ?? 1,
                );
              })
              .toList();

      final gold = _startingGold[slug] ?? (dice: '4d4x10', avgGp: 100);
      final descPtHtml = babele?['description'] as String?;

      classes.add(
        ClassEntry(
          id: '$packId:class:$slug',
          source: packId,
          name: LocalizedText({
            'en': enName,
            if (ptName != null && ptName.isNotEmpty) 'pt-BR': ptName,
          }),
          description: LocalizedText({
            'en': enName,
            if (descPtHtml != null && descPtHtml.trim().isNotEmpty)
              'pt-BR': HtmlSanitizer.toMarkdown(descPtHtml),
          }),
          hitDie: raw['hit_die'] as int? ?? 8,
          primaryAbilities: _primaryAbilities[slug] ?? const [Ability.str],
          savingThrows: savingThrows,
          armorProficiencies: armorProfs,
          weaponProficiencies: weaponProfs,
          toolProficiencies: toolProfs,
          toolChoicesCount: toolChoicesCount,
          toolChoicesNote: toolChoicesNote,
          skillChoicesCount: skillChoicesCount,
          skillChoicesFrom: skillChoicesFrom,
          subclassLevel: _subclassLevels[slug] ?? 3,
          startingGoldDice: gold.dice,
          startingGoldAverageGp: gold.avgGp,
          startingEquipmentFixed: fixedEquip,
          startingEquipmentChoices: _startingEquipmentChoicesFor(slug),
          multiclass: multiclass,
          spellcasting: spellcasting,
          asiLevels: asiLevels.isEmpty ? const [4, 8, 12, 16, 19] : asiLevels,
          featuresByLevel: featuresByLevel,
          subclasses: classSubclasses,
        ),
      );
    }
    classes.sort((a, b) => a.id.compareTo(b.id));

    // 3. Build backgrounds
    var bgsTranslated = 0;
    final backgrounds = <BackgroundEntry>[];
    for (final raw in bgsRaw) {
      final slug = raw['index'] as String;
      final enName = raw['name'] as String;
      final babele = babeleBgs[enName.toLowerCase()];
      final ptName = babele?['name'] as String?;
      if (ptName != null && ptName.isNotEmpty) bgsTranslated++;

      final skills = <Skill>[];
      for (final sp in _extractRefList(raw['starting_proficiencies'])) {
        final skill = _parseSkillFromIndex(sp);
        if (skill != null) skills.add(skill);
      }

      final featMap = raw['feature'] as Map<String, dynamic>?;
      final featEnName = featMap?['name'] as String? ?? '';
      final featBabele = babeleBgs[featEnName.toLowerCase()];
      final featPtName = featBabele?['name'] as String?;
      final featPtDescHtml = featBabele?['description'] as String?;
      final featEnDesc = (featMap?['desc'] as List<Object?>? ?? const []).join(
        '\n\n',
      );

      final startEquip =
          (raw['starting_equipment'] as List<Object?>? ?? const [])
              .whereType<Map<String, dynamic>>()
              .map((e) {
                final eq = e['equipment'] as Map<String, dynamic>;
                return EquipmentGrant(
                  itemRef: '$packId:item:${eq['index']}',
                  qty: e['quantity'] as int? ?? 1,
                );
              })
              .toList();

      final bgDescHtml = babele?['description'] as String?;
      backgrounds.add(
        BackgroundEntry(
          id: '$packId:background:$slug',
          source: packId,
          name: LocalizedText({
            'en': enName,
            if (ptName != null && ptName.isNotEmpty) 'pt-BR': ptName,
          }),
          description: LocalizedText({
            'en': enName,
            if (bgDescHtml != null && bgDescHtml.trim().isNotEmpty)
              'pt-BR': HtmlSanitizer.toMarkdown(bgDescHtml),
          }),
          skillProficiencies: skills,
          languageChoices:
              (raw['language_options'] as Map<String, dynamic>?)?['choose']
                  as int? ??
              0,
          startingEquipment: startEquip,
          startingGoldGp: slug == 'acolyte' ? 15 : 0,
          featureName: LocalizedText({
            'en': featEnName,
            if (featPtName != null && featPtName.isNotEmpty)
              'pt-BR': featPtName,
          }),
          featureDescription: LocalizedText({
            'en': featEnDesc,
            if (featPtDescHtml != null && featPtDescHtml.trim().isNotEmpty)
              'pt-BR': HtmlSanitizer.toMarkdown(featPtDescHtml),
          }),
          personalityTraits: _extractOptionStrings(raw['personality_traits']),
          ideals: _extractOptionStrings(raw['ideals']),
          bonds: _extractOptionStrings(raw['bonds']),
          flaws: _extractOptionStrings(raw['flaws']),
        ),
      );
    }
    backgrounds.sort((a, b) => a.id.compareTo(b.id));

    return CharacterContentStats(
      racesTotal: races.length,
      racesTranslated: racesTranslated,
      classesTotal: classes.length,
      classesTranslated: classesTranslated,
      subclassesTotal: subclassesTotal,
      subclassesTranslated: subclassesTranslated,
      backgroundsTotal: backgrounds.length,
      backgroundsTranslated: bgsTranslated,
      races: races,
      classes: classes,
      backgrounds: backgrounds,
    );
  }

  static SubraceEntry _buildSubrace(
    Map<String, dynamic> raw,
    String raceSlug,
    Map<String, Map<String, dynamic>> traitsByIndex,
    Map<String, Map<String, dynamic>> babeleRaces,
  ) {
    final slug = raw['index'] as String;
    final enName = raw['name'] as String;
    final babele = babeleRaces[enName.toLowerCase()];
    final ptName = babele?['name'] as String?;
    final descPtHtml = babele?['description'] as String?;

    final traits = _extractRefList(raw['racial_traits'])
        .map((t) => _buildTrait(t, traitsByIndex, babeleRaces))
        .whereType<FeatureEntry>()
        .toList();

    final langOpts = raw['language_options'] as Map<String, dynamic>?;

    return SubraceEntry(
      id: '$packId:subrace:$slug',
      raceId: '$packId:race:$raceSlug',
      source: packId,
      name: LocalizedText({
        'en': enName,
        if (ptName != null && ptName.isNotEmpty) 'pt-BR': ptName,
      }),
      description: LocalizedText({
        'en': raw['desc'] as String? ?? enName,
        if (descPtHtml != null && descPtHtml.trim().isNotEmpty)
          'pt-BR': HtmlSanitizer.toMarkdown(descPtHtml),
      }),
      abilityBonuses: _parseAbilityBonuses(raw['ability_bonuses']),
      proficiencies: _extractProficiencyIds(raw['starting_proficiencies']),
      languages: _extractLanguageNames(raw['languages']),
      languageChoices: langOpts?['choose'] as int? ?? 0,
      cantripChoices: slug == 'high-elf' ? 1 : 0,
      cantripClassRef: slug == 'high-elf' ? '$packId:class:wizard' : null,
      traits: traits,
    );
  }

  static FeatureEntry? _buildTrait(
    String traitSlug,
    Map<String, Map<String, dynamic>> traitsByIndex,
    Map<String, Map<String, dynamic>> babeleRaces,
  ) {
    final raw = traitsByIndex[traitSlug];
    if (raw == null) return null;
    final enName = raw['name'] as String;
    final babele = babeleRaces[enName.toLowerCase()];
    final ptName = babele?['name'] as String? ?? _traitPtNames[traitSlug];
    final descEn = (raw['desc'] as List<Object?>? ?? const []).join('\n\n');
    final descPtHtml = babele?['description'] as String?;
    final ptDescResolved = (descPtHtml != null && descPtHtml.trim().isNotEmpty)
        ? HtmlSanitizer.toMarkdown(descPtHtml)
        : _traitPtDescriptions[traitSlug];

    final effects = <FeatureEffect>[
      if (traitSlug == 'darkvision')
        const FeatureEffect(
          kind: FeatureEffectKind.sense,
          target: 'darkvision',
          intValue: 60,
        ),
      if (traitSlug == 'dwarven-toughness')
        const FeatureEffect(
          kind: FeatureEffectKind.hpPerLevel,
          intValue: 1,
          note: 'Tenacidade Anã (+1 PV/nível)',
        ),
      if (traitSlug == 'dwarven-resilience')
        const FeatureEffect(
          kind: FeatureEffectKind.resistance,
          target: 'poison',
        ),
      if (traitSlug == 'hellish-resistance')
        const FeatureEffect(kind: FeatureEffectKind.resistance, target: 'fire'),
      if (traitSlug == 'keen-senses')
        const FeatureEffect(
          kind: FeatureEffectKind.proficiency,
          target: 'skill:perception',
        ),
      if (traitSlug == 'menacing')
        const FeatureEffect(
          kind: FeatureEffectKind.proficiency,
          target: 'skill:intimidation',
        ),
    ];

    return FeatureEntry(
      id: '$packId:trait:$traitSlug',
      source: packId,
      name: LocalizedText({
        'en': enName,
        if (ptName != null && ptName.isNotEmpty) 'pt-BR': ptName,
      }),
      description: LocalizedText({
        'en': descEn,
        if (ptDescResolved != null && ptDescResolved.isNotEmpty)
          'pt-BR': ptDescResolved,
      }),
      effects: effects,
    );
  }

  static FeatureEntry? _buildClassFeature(
    String featureSlug,
    int level,
    Map<String, Map<String, dynamic>> featuresByIndex,
    Map<String, Map<String, dynamic>> babeleFeatures,
  ) {
    final raw = featuresByIndex[featureSlug];
    if (raw == null) return null;
    final enName = raw['name'] as String;
    final babele = _lookupFeatureBabele(
      enName,
      babeleFeatures,
      featureSlug: featureSlug,
    );
    final ptName = babele?['name'] as String?;
    final descEn = (raw['desc'] as List<Object?>? ?? const []).join('\n\n');
    final descPtHtml = babele?['description'] as String?;

    final effects = _effectsForClassFeature(featureSlug);

    return FeatureEntry(
      id: '$packId:feature:$featureSlug',
      source: packId,
      level: level,
      name: LocalizedText({
        'en': enName,
        if (ptName != null && ptName.isNotEmpty) 'pt-BR': ptName,
      }),
      description: LocalizedText({
        'en': descEn,
        if (descPtHtml != null && descPtHtml.trim().isNotEmpty)
          'pt-BR': HtmlSanitizer.toMarkdown(descPtHtml),
      }),
      effects: effects,
    );
  }

  static List<FeatureEffect> _effectsForClassFeature(String slug) {
    return switch (slug) {
      'barbarian-unarmored-defense' => const [
        FeatureEffect(
          kind: FeatureEffectKind.acFormula,
          formula: '10 + dex + con',
          when: 'noArmor',
          allowShield: true,
          note: 'Defesa sem Armadura (Bárbaro)',
        ),
      ],
      'monk-unarmored-defense' => const [
        FeatureEffect(
          kind: FeatureEffectKind.acFormula,
          formula: '10 + dex + wis',
          when: 'noArmorNoShield',
          allowShield: false,
          note: 'Defesa sem Armadura (Monge)',
        ),
      ],
      'draconic-resilience' => const [
        FeatureEffect(
          kind: FeatureEffectKind.acFormula,
          formula: '13 + dex',
          when: 'noArmor',
          allowShield: true,
          note: 'Resiliência Dracônica',
        ),
        FeatureEffect(
          kind: FeatureEffectKind.hpPerLevel,
          intValue: 1,
          note: 'Resiliência Dracônica (+1 PV/nível)',
        ),
      ],
      'jack-of-all-trades' => const [
        FeatureEffect(
          kind: FeatureEffectKind.halfProficiency,
          note: 'Versatilidade (metade do BP em testes sem proficiência)',
        ),
      ],
      'primal-champion' => const [
        FeatureEffect(
          kind: FeatureEffectKind.abilityMaxBonus,
          target: 'str',
          intValue: 4,
          note: 'Campeão Primitivo (+4 FOR e teto 24)',
        ),
        FeatureEffect(
          kind: FeatureEffectKind.abilityMaxBonus,
          target: 'con',
          intValue: 4,
          note: 'Campeão Primitivo (+4 CON e teto 24)',
        ),
      ],
      'bonus-proficiency' => const [
        FeatureEffect(
          kind: FeatureEffectKind.proficiency,
          target: 'armor:heavy',
          note: 'Domínio da Vida: Armaduras pesadas',
        ),
      ],
      _ => const [],
    };
  }

  static SubclassEntry _buildSubclass(
    Map<String, dynamic> raw,
    String classSlug,
    List<Map<String, dynamic>> levelsRaw,
    Map<String, Map<String, dynamic>> featuresByIndex,
    Map<String, Map<String, dynamic>> babeleSubclasses,
    Map<String, Map<String, dynamic>> babeleFeatures,
  ) {
    final slug = raw['index'] as String;
    final enName = raw['name'] as String;
    final alias = _subclassBabeleAliases[enName.toLowerCase()];
    final babele =
        babeleSubclasses[enName.toLowerCase()] ??
        (alias != null ? babeleSubclasses[alias.toLowerCase()] : null);
    final ptName = babele?['name'] as String?;
    final descEn = (raw['desc'] as List<Object?>? ?? const []).join('\n\n');
    final descPtHtml = babele?['description'] as String?;

    final featuresByLevel = <int, List<FeatureEntry>>{};
    for (final lvlMap in levelsRaw.where(
      (l) => (l['subclass'] as Map<String, dynamic>?)?['index'] == slug,
    )) {
      final lvl = lvlMap['level'] as int;
      final list = <FeatureEntry>[];
      for (final fIndex in _extractRefList(lvlMap['features'])) {
        final built = _buildClassFeature(
          fIndex,
          lvl,
          featuresByIndex,
          babeleFeatures,
        );
        if (built != null) list.add(built);
      }
      if (list.isNotEmpty) featuresByLevel[lvl] = list;
    }

    final alwaysPrepared = <int, List<String>>{};
    for (final spEntry
        in (raw['spells'] as List<Object?>? ?? const [])
            .whereType<Map<String, dynamic>>()) {
      final prereqs = (spEntry['prerequisites'] as List<Object?>? ?? const [])
          .whereType<Map<String, dynamic>>();
      final spellMap = spEntry['spell'] as Map<String, dynamic>?;
      final spellSlug = spellMap?['index'] as String?;
      if (spellSlug == null) continue;
      for (final pr in prereqs) {
        if (pr['type'] == 'level') {
          final prIdx = pr['index'] as String? ?? '';
          final match = RegExp(r'-(\d+)$').firstMatch(prIdx);
          if (match != null) {
            final lvl = int.parse(match.group(1)!);
            alwaysPrepared
                .putIfAbsent(lvl, () => <String>[])
                .add('$packId:spell:$spellSlug');
          }
        }
      }
    }

    return SubclassEntry(
      id: '$packId:subclass:$slug',
      classId: '$packId:class:$classSlug',
      source: packId,
      name: LocalizedText({
        'en': enName,
        if (ptName != null && ptName.isNotEmpty) 'pt-BR': ptName,
      }),
      description: LocalizedText({
        'en': descEn,
        if (descPtHtml != null && descPtHtml.trim().isNotEmpty)
          'pt-BR': HtmlSanitizer.toMarkdown(descPtHtml),
      }),
      featuresByLevel: featuresByLevel,
      bonusProficiencies: slug == 'life' ? const ['armor:heavy'] : const [],
      alwaysPreparedSpellsByLevel: alwaysPrepared,
    );
  }

  static ClassSpellcasting? _buildClassSpellcasting(
    String classSlug,
    Map<String, dynamic> raw,
    List<Map<String, dynamic>> classLevels,
  ) {
    final scMap = raw['spellcasting'] as Map<String, dynamic>?;
    if (scMap == null) return null;
    final abilIndex =
        (scMap['spellcasting_ability'] as Map<String, dynamic>)['index']
            as String;
    final ability = _parseAbility(abilIndex);
    if (ability == null) return null;

    final progression = switch (classSlug) {
      'warlock' => SpellcastingProgression.pact,
      'paladin' || 'ranger' => SpellcastingProgression.half,
      _ => SpellcastingProgression.full,
    };
    final preparation = switch (classSlug) {
      'wizard' => SpellPreparationMode.spellbook,
      'cleric' || 'druid' || 'paladin' => SpellPreparationMode.prepared,
      _ => SpellPreparationMode.known,
    };

    final cantripsKnown = List<int>.filled(20, 0);
    final spellsKnown = List<int>.filled(20, 0);
    final pactSlots = List<int>.filled(20, 0);
    final pactSlotLevel = List<int>.filled(20, 0);

    for (final lvlMap in classLevels) {
      final lvl = lvlMap['level'] as int;
      final sc = lvlMap['spellcasting'] as Map<String, dynamic>?;
      if (lvl < 1 || lvl > 20 || sc == null) continue;
      cantripsKnown[lvl - 1] = sc['cantrips_known'] as int? ?? 0;
      spellsKnown[lvl - 1] = sc['spells_known'] as int? ?? 0;
      if (classSlug == 'warlock') {
        for (var circle = 1; circle <= 5; circle++) {
          final slots = sc['spell_slots_level_$circle'] as int? ?? 0;
          if (slots > 0) {
            pactSlots[lvl - 1] = slots;
            pactSlotLevel[lvl - 1] = circle;
          }
        }
      }
    }

    return ClassSpellcasting(
      ability: ability,
      progression: progression,
      preparation: preparation,
      cantripsKnown: cantripsKnown,
      spellsKnown: spellsKnown,
      pactSlots: pactSlots,
      pactSlotLevel: pactSlotLevel,
      spellListClassId: '$packId:class:$classSlug',
    );
  }

  static MulticlassRequirements _buildMulticlass(Map<String, dynamic>? mc) {
    if (mc == null) return const MulticlassRequirements();
    final anyOf = <Map<Ability, int>>[];

    final prereqs = mc['prerequisites'] as List<Object?>?;
    if (prereqs != null && prereqs.isNotEmpty) {
      final reqMap = <Ability, int>{};
      for (final pItem in prereqs.whereType<Map<String, dynamic>>()) {
        final abil = _parseAbility(
          (pItem['ability_score'] as Map<String, dynamic>)['index'] as String,
        );
        final minScore = pItem['minimum_score'] as int? ?? 13;
        if (abil != null) reqMap[abil] = minScore;
      }
      if (reqMap.isNotEmpty) anyOf.add(reqMap);
    }

    final prereqOpts = mc['prerequisite_options'] as Map<String, dynamic>?;
    if (prereqOpts != null) {
      final options =
          ((prereqOpts['from'] as Map<String, dynamic>?)?['options']
                      as List<Object?>? ??
                  const [])
              .whereType<Map<String, dynamic>>();
      for (final opt in options) {
        final abil = _parseAbility(
          (opt['ability_score'] as Map<String, dynamic>)['index'] as String,
        );
        final minScore = opt['minimum_score'] as int? ?? 13;
        if (abil != null) anyOf.add({abil: minScore});
      }
    }

    final profs = _extractProficiencyIds(mc['proficiencies']);
    var skillChoicesGained = 0;
    var skillChoicesFrom = <Skill>[];
    for (final pc
        in (mc['proficiency_choices'] as List<Object?>? ?? const [])
            .whereType<Map<String, dynamic>>()) {
      final parsed = _parseSkillOptions(pc);
      if (parsed.skills.isNotEmpty) {
        skillChoicesGained = parsed.count;
        skillChoicesFrom = parsed.skills;
      } else if ((pc['desc'] as String? ?? '').toLowerCase().contains(
        'skill',
      )) {
        skillChoicesGained = pc['choose'] as int? ?? 1;
        skillChoicesFrom = Skill.values;
      }
    }

    return MulticlassRequirements(
      anyOf: anyOf,
      proficienciesGained: profs,
      skillChoicesGained: skillChoicesGained,
      skillChoicesFrom: skillChoicesFrom,
    );
  }

  static List<EquipmentChoiceGroup> _startingEquipmentChoicesFor(String slug) {
    EquipmentGrant g(String itemSlug, [int qty = 1]) =>
        EquipmentGrant(itemRef: '$packId:item:$itemSlug', qty: qty);
    EquipmentChoiceOption opt(String label, List<EquipmentGrant> items) =>
        EquipmentChoiceOption(labelPtBr: label, items: items);
    EquipmentChoiceGroup grp(
      String key,
      String prompt,
      List<EquipmentChoiceOption> options,
    ) => EquipmentChoiceGroup(key: key, promptPtBr: prompt, options: options);

    return switch (slug) {
      'barbarian' => [
        grp('weapon_1', 'Arma principal', [
          opt('(a) Machado grande', [g('greataxe')]),
          opt('(b) Espada longa (arma marcial)', [g('longsword')]),
        ]),
        grp('weapon_2', 'Arma secundária', [
          opt('(a) Duas machadinhas', [g('handaxe', 2)]),
          opt('(b) Clava grande (arma simples)', [g('greatclub')]),
        ]),
      ],
      'bard' => [
        grp('weapon', 'Arma', [
          opt('(a) Rapieira', [g('rapier')]),
          opt('(b) Espada longa', [g('longsword')]),
          opt('(c) Adaga (arma simples)', [g('dagger')]),
        ]),
        grp('pack', 'Kit de equipamento', [
          opt('(a) Kit de diplomata', [g('diplomats-pack')]),
          opt('(b) Kit de artista', [g('entertainers-pack')]),
        ]),
        grp('instrument', 'Instrumento musical', [
          opt('(a) Alaúde', [g('lute')]),
          opt('(b) Flauta', [g('flute')]),
        ]),
      ],
      'cleric' => [
        grp('weapon', 'Arma', [
          opt('(a) Maça', [g('mace')]),
          opt('(b) Martelo de guerra (se proficiente)', [g('warhammer')]),
        ]),
        grp('armor', 'Armadura', [
          opt('(a) Brunea / Cota de escamas', [g('scale-mail')]),
          opt('(b) Armadura de couro', [g('leather-armor')]),
          opt('(c) Cota de malha (se proficiente)', [g('chain-mail')]),
        ]),
        grp('ranged', 'Arma à distância', [
          opt('(a) Besta leve e 20 virotes', [
            g('crossbow-light'),
            g('crossbow-bolt', 20),
          ]),
          opt('(b) Azagaia (arma simples)', [g('javelin')]),
        ]),
        grp('pack', 'Kit de equipamento', [
          opt('(a) Kit de sacerdote', [g('priests-pack')]),
          opt('(b) Kit de explorador', [g('explorers-pack')]),
        ]),
        grp('focus', 'Símbolo sagrado', [
          opt('Amuleto sagrado', [g('amulet')]),
        ]),
      ],
      'druid' => [
        grp('offhand', 'Escudo ou arma', [
          opt('(a) Escudo de madeira', [g('shield')]),
          opt('(b) Bordão (arma simples)', [g('quarterstaff')]),
        ]),
        grp('weapon', 'Arma corpo a corpo', [
          opt('(a) Cimitarra', [g('scimitar')]),
          opt('(b) Clava (arma simples)', [g('club')]),
        ]),
        grp('focus', 'Foco druídico', [
          opt('Ramo de visco', [g('sprig-of-mistletoe')]),
        ]),
      ],
      'fighter' => [
        grp('armor', 'Armadura', [
          opt('(a) Cota de malha', [g('chain-mail')]),
          opt('(b) Armadura de couro, arco longo e 20 flechas', [
            g('leather-armor'),
            g('longbow'),
            g('arrow', 20),
          ]),
        ]),
        grp('martial', 'Armas marciais', [
          opt('(a) Espada longa e escudo', [g('longsword'), g('shield')]),
          opt('(b) Espada longa e espada curta', [
            g('longsword'),
            g('shortsword'),
          ]),
        ]),
        grp('ranged', 'Arma à distância', [
          opt('(a) Besta leve e 20 virotes', [
            g('crossbow-light'),
            g('crossbow-bolt', 20),
          ]),
          opt('(b) Duas machadinhas', [g('handaxe', 2)]),
        ]),
        grp('pack', 'Kit de equipamento', [
          opt('(a) Kit de aventureiro de masmorras', [g('dungeoneers-pack')]),
          opt('(b) Kit de explorador', [g('explorers-pack')]),
        ]),
      ],
      'monk' => [
        grp('weapon', 'Arma', [
          opt('(a) Espada curta', [g('shortsword')]),
          opt('(b) Bordão (arma simples)', [g('quarterstaff')]),
        ]),
        grp('pack', 'Kit de equipamento', [
          opt('(a) Kit de aventureiro de masmorras', [g('dungeoneers-pack')]),
          opt('(b) Kit de explorador', [g('explorers-pack')]),
        ]),
      ],
      'paladin' => [
        grp('martial', 'Armas marciais', [
          opt('(a) Espada longa e escudo', [g('longsword'), g('shield')]),
          opt('(b) Espada grande e machado de batalha', [
            g('greatsword'),
            g('battleaxe'),
          ]),
        ]),
        grp('simple', 'Arma secundária', [
          opt('(a) Cinco azagaias', [g('javelin', 5)]),
          opt('(b) Maça (arma simples)', [g('mace')]),
        ]),
        grp('pack', 'Kit de equipamento', [
          opt('(a) Kit de sacerdote', [g('priests-pack')]),
          opt('(b) Kit de explorador', [g('explorers-pack')]),
        ]),
        grp('focus', 'Símbolo sagrado', [
          opt('Amuleto sagrado', [g('amulet')]),
        ]),
      ],
      'ranger' => [
        grp('armor', 'Armadura', [
          opt('(a) Cota de escamas', [g('scale-mail')]),
          opt('(b) Armadura de couro', [g('leather-armor')]),
        ]),
        grp('melee', 'Armas corpo a corpo', [
          opt('(a) Duas espadas curtas', [g('shortsword', 2)]),
          opt('(b) Duas adagas (armas simples)', [g('dagger', 2)]),
        ]),
        grp('pack', 'Kit de equipamento', [
          opt('(a) Kit de aventureiro de masmorras', [g('dungeoneers-pack')]),
          opt('(b) Kit de explorador', [g('explorers-pack')]),
        ]),
      ],
      'rogue' => [
        grp('melee', 'Arma principal', [
          opt('(a) Rapieira', [g('rapier')]),
          opt('(b) Espada curta', [g('shortsword')]),
        ]),
        grp('secondary', 'Arma secundária', [
          opt('(a) Arco curto e aljava com 20 flechas', [
            g('shortbow'),
            g('quiver'),
            g('arrow', 20),
          ]),
          opt('(b) Espada curta', [g('shortsword')]),
        ]),
        grp('pack', 'Kit de equipamento', [
          opt('(a) Kit de ladrão', [g('burglars-pack')]),
          opt('(b) Kit de aventureiro de masmorras', [g('dungeoneers-pack')]),
          opt('(c) Kit de explorador', [g('explorers-pack')]),
        ]),
      ],
      'sorcerer' => [
        grp('weapon', 'Arma', [
          opt('(a) Besta leve e 20 virotes', [
            g('crossbow-light'),
            g('crossbow-bolt', 20),
          ]),
          opt('(b) Bordão (arma simples)', [g('quarterstaff')]),
        ]),
        grp('focus', 'Foco ou bolsa de componentes', [
          opt('(a) Bolsa de componentes', [g('component-pouch')]),
          opt('(b) Cristal (foco arcano)', [g('crystal')]),
        ]),
        grp('pack', 'Kit de equipamento', [
          opt('(a) Kit de aventureiro de masmorras', [g('dungeoneers-pack')]),
          opt('(b) Kit de explorador', [g('explorers-pack')]),
        ]),
      ],
      'warlock' => [
        grp('weapon', 'Arma principal', [
          opt('(a) Besta leve e 20 virotes', [
            g('crossbow-light'),
            g('crossbow-bolt', 20),
          ]),
          opt('(b) Adaga (arma simples)', [g('dagger')]),
        ]),
        grp('focus', 'Foco ou bolsa de componentes', [
          opt('(a) Bolsa de componentes', [g('component-pouch')]),
          opt('(b) Cristal (foco arcano)', [g('crystal')]),
        ]),
        grp('pack', 'Kit de equipamento', [
          opt('(a) Kit de estudioso', [g('scholars-pack')]),
          opt('(b) Kit de aventureiro de masmorras', [g('dungeoneers-pack')]),
        ]),
        grp('simple', 'Arma simples adicional', [
          opt('Bordão', [g('quarterstaff')]),
          opt('Maça', [g('mace')]),
        ]),
      ],
      'wizard' => [
        grp('weapon', 'Arma', [
          opt('(a) Bordão', [g('quarterstaff')]),
          opt('(b) Adaga', [g('dagger')]),
        ]),
        grp('focus', 'Foco ou bolsa de componentes', [
          opt('(a) Bolsa de componentes', [g('component-pouch')]),
          opt('(b) Cristal (foco arcano)', [g('crystal')]),
        ]),
        grp('pack', 'Kit de equipamento', [
          opt('(a) Kit de estudioso', [g('scholars-pack')]),
          opt('(b) Kit de explorador', [g('explorers-pack')]),
        ]),
      ],
      _ => const [],
    };
  }

  static Map<String, dynamic>? _lookupFeatureBabele(
    String enName,
    Map<String, Map<String, dynamic>> index, {
    String? featureSlug,
  }) {
    if (featureSlug != null) {
      final mappedKey = _featureBabeleBySlug[featureSlug];
      if (mappedKey != null && index.containsKey(mappedKey)) {
        return index[mappedKey];
      }
      if (featureSlug.contains('ability-score-improvement')) {
        if (featureSlug.startsWith('fighter-') &&
            index.containsKey('spy2olon7jaacml4')) {
          return index['spy2olon7jaacml4'];
        }
        if (featureSlug.startsWith('rogue-') &&
            index.containsKey('v7mxfutagosmxzcd')) {
          return index['v7mxfutagosmxzcd'];
        }
        if (index.containsKey('s0cc2zcx0jzigam5')) {
          return index['s0cc2zcx0jzigam5'];
        }
      }
    }
    final lower = enName.toLowerCase().trim();
    if (index.containsKey(lower)) return index[lower];
    final cleaned = lower
        .replaceAll(RegExp(r'\s*\([^)]*\)'), '')
        .replaceAll(
          RegExp(
            r':\s*(cleric|wizard|bard|druid|sorcerer|warlock|paladin|ranger)$',
          ),
          '',
        )
        .trim();
    return index[cleaned];
  }

  static List<Map<String, dynamic>> _readJsonList(String path) {
    final decoded = jsonDecode(File(path).readAsStringSync()) as List<Object?>;
    return decoded
        .cast<Map<String, Object?>>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
  }

  static Map<String, Map<String, dynamic>> _readBabele(String path) {
    final decoded =
        jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;
    final entries = decoded['entries'] as Map<String, Object?>? ?? const {};
    return {
      for (final e in entries.entries)
        if (e.value is Map<String, Object?>)
          e.key.toLowerCase().trim(): Map<String, dynamic>.from(
            e.value! as Map<String, Object?>,
          ),
    };
  }

  static List<String> _extractRefList(Object? raw) {
    if (raw is! List<Object?>) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map((m) => m['index'] as String?)
        .whereType<String>()
        .toList();
  }

  static Map<Ability, int> _parseAbilityBonuses(Object? raw) {
    if (raw is! List<Object?>) return const {};
    final map = <Ability, int>{};
    for (final entry in raw.whereType<Map<String, dynamic>>()) {
      final abilMap = entry['ability_score'] as Map<String, dynamic>?;
      final abil = _parseAbility(abilMap?['index'] as String?);
      final bonus = entry['bonus'] as int?;
      if (abil != null && bonus != null) {
        map[abil] = bonus;
      }
    }
    return map;
  }

  static Ability? _parseAbility(String? code) {
    return switch (code?.toLowerCase()) {
      'str' => Ability.str,
      'dex' => Ability.dex,
      'con' => Ability.con,
      'int' => Ability.intel,
      'wis' => Ability.wis,
      'cha' => Ability.cha,
      _ => null,
    };
  }

  static CreatureSize _parseSize(String raw) {
    return CreatureSize.values.firstWhere(
      (s) => s.name == raw.toLowerCase(),
      orElse: () => CreatureSize.medium,
    );
  }

  static List<String> _extractLanguageNames(Object? raw) {
    if (raw is! List<Object?>) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map((m) => m['name'] as String?)
        .whereType<String>()
        .toList();
  }

  static List<String> _extractProficiencyIds(Object? raw) {
    if (raw is! List<Object?>) return const [];
    final out = <String>[];
    for (final item in raw.whereType<Map<String, dynamic>>()) {
      final idx = item['index'] as String?;
      if (idx == null || idx.startsWith('saving-throw-')) continue;
      if (idx == 'shields') {
        out.add('shield');
      } else if (idx.endsWith('-armor')) {
        out.add('armor:${idx.replaceAll('-armor', '')}');
      } else if (idx.endsWith('-weapons')) {
        out.add('weapon:${idx.replaceAll('-weapons', '')}');
      } else if (idx.startsWith('skill-')) {
        out.add('skill:${idx.replaceFirst('skill-', '')}');
      } else {
        out.add('weapon:$idx');
      }
    }
    return out;
  }

  static ({int count, List<Skill> skills}) _parseSkillOptions(
    Map<String, dynamic>? raw,
  ) {
    if (raw == null) return (count: 0, skills: const []);
    final choose = raw['choose'] as int? ?? 0;
    final from = raw['from'] as Map<String, dynamic>?;
    final options = (from?['options'] as List<Object?>? ?? const [])
        .whereType<Map<String, dynamic>>();
    final skills = <Skill>[];
    for (final opt in options) {
      final item = opt['item'] as Map<String, dynamic>?;
      final idx = item?['index'] as String?;
      final skill = _parseSkillFromIndex(idx);
      if (skill != null) skills.add(skill);
    }
    return (count: choose, skills: skills);
  }

  static Skill? _parseSkillFromIndex(String? idx) {
    if (idx == null || !idx.startsWith('skill-')) return null;
    final slug = idx.replaceFirst('skill-', '');
    return switch (slug) {
      'acrobatics' => Skill.acrobatics,
      'animal-handling' => Skill.animalHandling,
      'arcana' => Skill.arcana,
      'athletics' => Skill.athletics,
      'deception' => Skill.deception,
      'history' => Skill.history,
      'insight' => Skill.insight,
      'intimidation' => Skill.intimidation,
      'investigation' => Skill.investigation,
      'medicine' => Skill.medicine,
      'nature' => Skill.nature,
      'perception' => Skill.perception,
      'performance' => Skill.performance,
      'persuasion' => Skill.persuasion,
      'religion' => Skill.religion,
      'sleight-of-hand' => Skill.sleightOfHand,
      'stealth' => Skill.stealth,
      'survival' => Skill.survival,
      _ => null,
    };
  }

  static List<String> _extractOptionStrings(Object? raw) {
    if (raw is! Map<String, dynamic>) return const [];
    final from = raw['from'] as Map<String, dynamic>?;
    final options = (from?['options'] as List<Object?>? ?? const [])
        .whereType<Map<String, dynamic>>();
    return options
        .map((o) => (o['string'] ?? o['desc'])?.toString())
        .whereType<String>()
        .toList();
  }
}

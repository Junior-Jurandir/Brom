import 'dart:convert';
import 'dart:io';

import 'package:content_model/content_model.dart';
import 'package:content_pipeline/src/html_sanitizer.dart';
import 'package:content_pipeline/src/srd_character_builder.dart';
import 'package:path/path.dart' as p;

/// Summary statistics emitted after running [SrdBuilder.build].
class PipelineStats {
  const PipelineStats({
    required this.spellsTotal,
    required this.spellsTranslated,
    required this.itemsTotal,
    required this.itemsTranslated,
    required this.untranslatedItems,
    required this.characterStats,
  });

  final int spellsTotal;
  final int spellsTranslated;
  final int itemsTotal;
  final int itemsTranslated;
  final List<String> untranslatedItems;
  final CharacterContentStats characterStats;
}

/// Builds deterministic `assets/content/srd-5.1/` JSON assets from the SRD 5.1
/// seed files and the pt-BR Foundry Babele translation (strictly excluding *24.json).
class SrdBuilder {
  const SrdBuilder._();

  static const String packId = 'srd-5.1';

  /// Guardrail per AGENTS.md rule 1: never ingest 2024 rules files.
  static void assertNot2024File(String filePath) {
    final name = p.basename(filePath).toLowerCase();
    if (name.contains('24.json')) {
      throw ArgumentError.value(
        filePath,
        'filePath',
        'Files with *24.json (2024 rules) are strictly forbidden.',
      );
    }
  }

  static const Map<String, String> _itemAliases = {
    'flask or tankard': 'Flask',
    'hammer, sledge': 'Sledgehammer',
    'holy water (flask)': 'Flask of Holy Water',
    'ink (1 ounce bottle)': 'Ink Bottle',
    'jug or pitcher': 'Jug',
    'oil (flask)': 'Oil Flask',
    'rope, hempen (50 feet)': 'Hempen Rope (50 ft.)',
    'rope, silk (50 feet)': 'Silk Rope (50 ft.)',
    'playing card set': 'Playing Cards Set',
    'cotton cloth': 'Cotton',
    'gray bag of tricks': 'Bag of Tricks (Grey)',
    'rust bag of tricks': 'Bag of Tricks (Rust)',
    'tan bag of tricks': 'Bag of Tricks (Tan)',
    'carpet of flying (3 ft. × 5 ft.)': 'Carpet of Flying (3x5)',
    'carpet of flying (4 ft. × 6 ft.)': 'Carpet of Flying (4x6)',
    'carpet of flying (5 ft. × 7 ft.)': 'Carpet of Flying (5x7)',
    'carpet of flying (6 ft. × 9 ft.)': 'Carpet of Flying (6x9)',
    'horse, draft': 'Draft Horse',
    'horse, riding': 'Riding Horse',
    'potion of healing (greater)': 'Potion of Greater Healing',
    'potion of healing (superior)': 'Potion of Superior Healing',
    'potion of healing (supreme)': 'Potion of Supreme Healing',
    'armor of resistance': 'Armor of Resistance',
    'dragon scale mail': 'Dragon Scale Mail',
    'air elemental gem': 'Elemental Gem of Air',
    'earth elemental gem': 'Elemental Gem of Earth',
    'fire elemental gem': 'Elemental Gem of Fire',
    'water elemental gem': 'Elemental Gem of Water',
    'anchor feather token': 'Feather Token Anchor',
    'bird feather token': 'Feather Token Bird',
    'fan feather token': 'Feather Token Fan',
    'swan boat feather token': 'Feather Token Swan Boat',
    'tree feather token': 'Feather Token Tree',
    'whip feather token': 'Feather Token Whip',
    'bronze griffon figurine of wondrous power':
        'Figurine of Wondrous Power (Bronze Griffon)',
    'ebony fly figurine of wondrous power':
        'Figurine of Wondrous Power (Ebony Fly)',
    'golden lions figurine of wondrous power':
        'Figurine of Wondrous Power (Golden Lions)',
    'ivory goats figurine of wondrous power':
        'Figurine of Wondrous Power (Ivory Goat of Traveling)',
    'marble elephant figurine of wondrous power':
        'Figurine of Wondrous Power (Marble Elephant)',
    'obsidian steed figurine of wondrous power':
        'Figurine of Wondrous Power (Obsidian Steed)',
    'onyx dog figurine of wondrous power':
        'Figurine of Wondrous Power (Onyx Dog)',
    'serpentine owl figurine of wondrous power':
        'Figurine of Wondrous Power (Serpentine Owl)',
    'silver raven figurine of wondrous power':
        'Figurine of Wondrous Power (Silver Raven)',
    'glamoured studded leather armor': 'Glamoured Studded Leather',
    'manual of clay golems': 'Manual of Golems',
    'manual of flesh golems': 'Manual of Golems',
    'manual of iron golems': 'Manual of Golems',
    'manual of stone golems': 'Manual of Golems',
    'spell scroll (cantrip)': 'Spell Scroll Cantrip',
    'spell scroll (1st)': 'Spell Scroll 1st Level',
    'spell scroll (2nd)': 'Spell Scroll 2nd Level',
    'spell scroll (3rd)': 'Spell Scroll 3rd Level',
    'spell scroll (4th)': 'Spell Scroll 4th Level',
    'spell scroll (5th)': 'Spell Scroll 5th Level',
    'spell scroll (6th)': 'Spell Scroll 6th Level',
    'spell scroll (7th)': 'Spell Scroll 7th Level',
    'spell scroll (8th)': 'Spell Scroll 8th Level',
    'spell scroll (9th)': 'Spell Scroll 9th Level',
    'wand of the war mage, +1': 'Wand of the War Mage +1',
    'wand of the war mage, +2': 'Wand of the War Mage +2',
    'wand of the war mage, +3': 'Wand of the War Mage +3',
  };

  static Future<PipelineStats> build({required String repoRoot}) async {
    final seedDir = p.join(
      repoRoot,
      'tool',
      'content_pipeline',
      'seed',
      packId,
    );
    final babeleDir = p.join(
      repoRoot,
      'referencias',
      'decito-dnd5e-pt-br',
      'compendium',
    );
    final outDir = p.join(repoRoot, 'assets', 'content', packId);

    final spellsSeedPath = p.join(seedDir, '5e-SRD-Spells.json');
    final equipSeedPath = p.join(seedDir, '5e-SRD-Equipment.json');
    final magicSeedPath = p.join(seedDir, '5e-SRD-Magic-Items.json');
    final tradeSeedPath = p.join(seedDir, '5e-SRD-Trade-Goods.json');

    final babeleSpellsPath = p.join(babeleDir, 'dnd5e.spells.json');
    final babeleItemsPath = p.join(babeleDir, 'dnd5e.items.json');
    final babeleTradePath = p.join(babeleDir, 'dnd5e.tradegoods.json');

    for (final path in [babeleSpellsPath, babeleItemsPath, babeleTradePath]) {
      assertNot2024File(path);
    }

    final babeleSpells = _readBabeleEntries(babeleSpellsPath);
    final babeleItems = {
      ..._readBabeleEntries(babeleItemsPath),
      ..._readBabeleEntries(babeleTradePath),
    };

    final spellsSeed = _readJsonList(spellsSeedPath);
    final equipSeed = _readJsonList(equipSeedPath);
    final magicSeed = _readJsonList(magicSeedPath);
    final tradeSeed = _readJsonList(tradeSeedPath);

    var spellsTranslated = 0;
    final spells = <SpellEntry>[];
    for (final raw in spellsSeed) {
      final enName = raw['name'] as String;
      final ptEntry = _lookupBabele(enName, babeleSpells, const {});
      if (ptEntry != null) spellsTranslated++;
      spells.add(_buildSpell(raw, ptEntry));
    }
    spells.sort((a, b) => a.id.compareTo(b.id));

    var itemsTranslated = 0;
    final untranslatedItems = <String>[];
    final itemsById = <String, ItemEntry>{};

    for (final raw in equipSeed) {
      final enName = raw['name'] as String;
      final ptEntry = _lookupBabele(enName, babeleItems, _itemAliases);
      if (ptEntry != null) {
        itemsTranslated++;
      } else {
        untranslatedItems.add(enName);
      }
      final item = _buildEquipmentItem(raw, ptEntry);
      itemsById[item.id] = item;
    }

    for (final raw in magicSeed) {
      final enName = raw['name'] as String;
      final ptEntry = _lookupBabele(enName, babeleItems, _itemAliases);
      if (ptEntry != null) {
        itemsTranslated++;
      } else {
        untranslatedItems.add(enName);
      }
      final item = _buildMagicItem(raw, ptEntry);
      itemsById[item.id] = item;
    }

    for (final raw in tradeSeed) {
      final enName = raw['name'] as String;
      final ptEntry = _lookupBabele(enName, babeleItems, _itemAliases);
      if (ptEntry != null) {
        itemsTranslated++;
      } else {
        untranslatedItems.add(enName);
      }
      final item = _buildTradeGoodItem(raw, ptEntry);
      itemsById[item.id] = item;
    }

    final items = itemsById.values.toList()
      ..sort((a, b) => a.id.compareTo(b.id));

    Directory(outDir).createSync(recursive: true);

    const manifest = ContentPackManifest(
      id: packId,
      name: 'SRD 5.1 (pt-BR)',
      version: '1.2.0',
      rulesVersion: 'srd-5.1',
      authors: [
        'Wizards of the Coast (SRD 5.1 CC-BY-4.0)',
        'decito/dnd5e-pt-br',
      ],
      license: 'CC-BY-4.0',
      description:
          'System Reference Document 5.1 de D&D 5e (2014) em português.',
      languages: ['pt-BR', 'en'],
    );

    const encoder = JsonEncoder.withIndent('  ');
    File(
      p.join(outDir, 'manifest.json'),
    ).writeAsStringSync('${encoder.convert(manifest.toJson())}\n');
    File(p.join(outDir, 'spells.json')).writeAsStringSync(
      '${encoder.convert(spells.map((s) => s.toJson()).toList())}\n',
    );
    File(p.join(outDir, 'items.json')).writeAsStringSync(
      '${encoder.convert(items.map((i) => i.toJson()).toList())}\n',
    );

    final charStats = SrdCharacterBuilder.build(
      seedDir: seedDir,
      babeleDir: babeleDir,
      guardNot2024: assertNot2024File,
    );
    File(p.join(outDir, 'races.json')).writeAsStringSync(
      '${encoder.convert(charStats.races.map((r) => r.toJson()).toList())}\n',
    );
    File(p.join(outDir, 'classes.json')).writeAsStringSync(
      '${encoder.convert(charStats.classes.map((c) => c.toJson()).toList())}\n',
    );
    File(p.join(outDir, 'backgrounds.json')).writeAsStringSync(
      '${encoder.convert(charStats.backgrounds.map((b) => b.toJson()).toList())}\n',
    );

    untranslatedItems.sort();
    _writeCoverageReport(
      path: p.join(repoRoot, 'tool', 'content_pipeline', 'coverage_report.md'),
      spellsTotal: spells.length,
      spellsTranslated: spellsTranslated,
      itemsTotal: items.length,
      itemsTranslated: itemsTranslated,
      untranslatedItems: untranslatedItems,
      characterStats: charStats,
    );

    return PipelineStats(
      spellsTotal: spells.length,
      spellsTranslated: spellsTranslated,
      itemsTotal: items.length,
      itemsTranslated: itemsTranslated,
      untranslatedItems: untranslatedItems,
      characterStats: charStats,
    );
  }

  static List<Map<String, dynamic>> _readJsonList(String path) {
    final raw = File(path).readAsStringSync();
    final decoded = jsonDecode(raw) as List<Object?>;
    return decoded
        .cast<Map<String, Object?>>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
  }

  static Map<String, Map<String, dynamic>> _readBabeleEntries(String path) {
    final raw = File(path).readAsStringSync();
    final decoded = jsonDecode(raw) as Map<String, Object?>;
    final entries = decoded['entries'] as Map<String, Object?>? ?? const {};
    final map = <String, Map<String, dynamic>>{};
    for (final entry in entries.entries) {
      final value = entry.value;
      if (value is Map<String, Object?>) {
        map[entry.key.toLowerCase().trim()] = Map<String, dynamic>.from(value);
      }
    }
    return map;
  }

  static Map<String, dynamic>? _lookupBabele(
    String enName,
    Map<String, Map<String, dynamic>> index,
    Map<String, String> aliases,
  ) {
    final lower = enName.toLowerCase().trim();
    if (index.containsKey(lower)) return index[lower];

    final alias = aliases[lower];
    if (alias != null) {
      final found = index[alias.toLowerCase()];
      if (found != null) return found;
    }

    final noParen = lower.replaceAll(RegExp(r'\s*\([^)]*\)'), '').trim();
    if (index.containsKey(noParen)) return index[noParen];

    for (final candidateSource in [lower, noParen]) {
      if (candidateSource.contains(',')) {
        final parts = candidateSource.split(',');
        if (parts.length == 2) {
          final inverted = '${parts[1].trim()} ${parts[0].trim()}';
          if (index.containsKey(inverted)) return index[inverted];
        }
      }
    }
    return null;
  }

  static SpellEntry _buildSpell(
    Map<String, dynamic> raw,
    Map<String, dynamic>? pt,
  ) {
    final indexSlug = raw['index'] as String;
    final enName = raw['name'] as String;
    final ptName = pt?['name'] as String?;

    final enDescList = (raw['desc'] as List<Object?>? ?? const [])
        .map((e) => e.toString())
        .toList();
    final enDesc = enDescList.join('\n\n');
    final enHigherList = (raw['higher_level'] as List<Object?>? ?? const [])
        .map((e) => e.toString())
        .toList();
    final enHigher = enHigherList.isEmpty ? null : enHigherList.join('\n\n');

    final rawPtHtml = pt?['description'] as String?;
    String? ptDesc;
    String? ptHigher;
    if (rawPtHtml != null && rawPtHtml.trim().isNotEmpty) {
      final md = HtmlSanitizer.toMarkdown(rawPtHtml);
      final split = HtmlSanitizer.splitSpellHigherLevels(md);
      ptDesc = split.description;
      ptHigher = split.higherLevels;
    }

    final nameMap = <String, String>{'en': enName};
    if (ptName != null && ptName.trim().isNotEmpty) {
      nameMap['pt-BR'] = ptName.trim();
    }

    final descMap = <String, String>{'en': enDesc};
    if (ptDesc != null && ptDesc.isNotEmpty) {
      descMap['pt-BR'] = ptDesc;
    }

    LocalizedText? higherText;
    if (ptHigher != null || enHigher != null) {
      higherText = LocalizedText({'en': ?enHigher, 'pt-BR': ?ptHigher});
    }

    final schoolMap = raw['school'] as Map<String, dynamic>;
    final schoolSlug = (schoolMap['index'] as String).toLowerCase();
    final school = SpellSchool.values.firstWhere(
      (s) => s.name == schoolSlug,
      orElse: () => SpellSchool.evocation,
    );

    final compList = (raw['components'] as List<Object?>? ?? const [])
        .map((e) => e.toString().toUpperCase())
        .toSet();

    final classes =
        (raw['classes'] as List<Object?>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map((c) => '$packId:class:${c['index']}')
            .toList()
          ..sort();

    return SpellEntry(
      id: '$packId:spell:$indexSlug',
      source: packId,
      isCustom: false,
      name: LocalizedText(nameMap),
      level: raw['level'] as int,
      school: school,
      castingTime: _parseCastingTime(
        raw['casting_time'] as String? ?? '1 action',
      ),
      range: _parseRange(raw['range'] as String? ?? 'Self'),
      components: SpellComponents(
        v: compList.contains('V'),
        s: compList.contains('S'),
        m: compList.contains('M'),
        material: raw['material'] as String?,
      ),
      duration: _parseDuration(
        raw['duration'] as String? ?? 'Instantaneous',
        concentration: raw['concentration'] as bool? ?? false,
      ),
      ritual: raw['ritual'] as bool? ?? false,
      classes: classes,
      description: LocalizedText(descMap),
      higherLevels: higherText,
      tags: const ['SRD'],
    );
  }

  static CastingTime _parseCastingTime(String raw) {
    final lower = raw.toLowerCase().trim();
    final match = RegExp(r'^(\d+)\s+(.+)$').firstMatch(lower);
    final amount = match != null ? int.tryParse(match.group(1)!) ?? 1 : 1;
    final unitStr = match != null ? match.group(2)! : lower;

    if (unitStr.contains('bonus')) {
      return CastingTime(amount: amount, unit: CastingTimeUnit.bonusAction);
    }
    if (unitStr.contains('reaction')) {
      return CastingTime(amount: amount, unit: CastingTimeUnit.reaction);
    }
    if (unitStr.contains('minute')) {
      return CastingTime(amount: amount, unit: CastingTimeUnit.minute);
    }
    if (unitStr.contains('hour')) {
      return CastingTime(amount: amount, unit: CastingTimeUnit.hour);
    }
    if (unitStr.contains('action')) {
      return CastingTime(amount: amount, unit: CastingTimeUnit.action);
    }
    return const CastingTime(amount: 1, unit: CastingTimeUnit.special);
  }

  static SpellRange _parseRange(String raw) {
    final lower = raw.toLowerCase().trim();
    if (lower == 'self') return SpellRange(type: SpellRangeType.self, raw: raw);
    if (lower == 'touch') {
      return SpellRange(type: SpellRangeType.touch, raw: raw);
    }
    if (lower == 'sight') {
      return SpellRange(type: SpellRangeType.sight, raw: raw);
    }
    if (lower == 'unlimited') {
      return SpellRange(type: SpellRangeType.unlimited, raw: raw);
    }
    final feetMatch = RegExp(r'^(\d+)\s*(?:feet|foot|ft)$').firstMatch(lower);
    if (feetMatch != null) {
      return SpellRange(
        type: SpellRangeType.ranged,
        distanceFt: int.parse(feetMatch.group(1)!),
        raw: raw,
      );
    }
    final milesMatch = RegExp(r'^(\d+)\s*mile').firstMatch(lower);
    if (milesMatch != null) {
      return SpellRange(
        type: SpellRangeType.ranged,
        distanceFt: int.parse(milesMatch.group(1)!) * 5280,
        raw: raw,
      );
    }
    return SpellRange(type: SpellRangeType.special, raw: raw);
  }

  static SpellDuration _parseDuration(
    String raw, {
    required bool concentration,
  }) {
    final lower = raw.toLowerCase().trim();
    if (lower == 'instantaneous') {
      return SpellDuration(
        type: SpellDurationType.instant,
        concentration: concentration,
        raw: raw,
      );
    }
    if (lower.startsWith('until dispelled')) {
      return SpellDuration(
        type: SpellDurationType.untilDispelled,
        concentration: concentration,
        raw: raw,
      );
    }
    final match = RegExp(r'(\d+)\s+(round|minute|hour|day)').firstMatch(lower);
    if (match != null) {
      final amount = int.parse(match.group(1)!);
      final unit = switch (match.group(2)!) {
        'round' => DurationUnit.round,
        'minute' => DurationUnit.minute,
        'hour' => DurationUnit.hour,
        _ => DurationUnit.day,
      };
      return SpellDuration(
        type: SpellDurationType.timed,
        amount: amount,
        unit: unit,
        concentration: concentration,
        raw: raw,
      );
    }
    return SpellDuration(
      type: SpellDurationType.special,
      concentration: concentration,
      raw: raw,
    );
  }

  static ItemEntry _buildEquipmentItem(
    Map<String, dynamic> raw,
    Map<String, dynamic>? pt,
  ) {
    final slug = raw['index'] as String;
    final enName = raw['name'] as String;
    final ptName = pt?['name'] as String?;

    final catIndex =
        (raw['equipment_category'] as Map<String, dynamic>)['index'] as String;
    final gearCatIndex =
        (raw['gear_category'] as Map<String, dynamic>?)?['index'] as String?;
    final armorCat = (raw['armor_category'] as String?)?.toLowerCase();
    final vehicleCat =
        (raw['vehicle_category'] as String?)?.toLowerCase() ?? '';

    final ItemCategory category;
    if (catIndex == 'weapon') {
      category = ItemCategory.weapon;
    } else if (catIndex == 'armor') {
      category = armorCat == 'shield'
          ? ItemCategory.shield
          : ItemCategory.armor;
    } else if (catIndex == 'tools') {
      category = ItemCategory.tool;
    } else if (catIndex == 'mounts-and-vehicles') {
      category = vehicleCat.contains('mounts')
          ? ItemCategory.mount
          : ItemCategory.vehicle;
    } else {
      category = switch (gearCatIndex) {
        'ammunition' => ItemCategory.ammunition,
        'arcane-foci' || 'druidic-foci' || 'holy-symbols' => ItemCategory.focus,
        'equipment-packs' => ItemCategory.pack,
        'kits' => ItemCategory.tool,
        _ => ItemCategory.gear,
      };
    }

    WeaponData? weapon;
    if (catIndex == 'weapon' && raw['damage'] != null) {
      final dmg = raw['damage'] as Map<String, dynamic>;
      final dmgTypeIndex =
          (dmg['damage_type'] as Map<String, dynamic>)['index'] as String;
      final damageType = DamageType.values.firstWhere(
        (d) => d.name == dmgTypeIndex,
        orElse: () => DamageType.bludgeoning,
      );
      final twoHanded = raw['two_handed_damage'] as Map<String, dynamic>?;
      final rangeMap = raw['range'] as Map<String, dynamic>?;
      final props = (raw['properties'] as List<Object?>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map((e) => e['name'] as String)
          .toList();

      weapon = WeaponData(
        category:
            (raw['weapon_category'] as String?)?.toLowerCase() == 'martial'
            ? WeaponCategory.martial
            : WeaponCategory.simple,
        kind: (raw['weapon_range'] as String?)?.toLowerCase() == 'ranged'
            ? WeaponKind.ranged
            : WeaponKind.melee,
        damageDice: dmg['damage_dice'] as String? ?? '1d4',
        damageType: damageType,
        versatileDice: twoHanded?['damage_dice'] as String?,
        properties: props,
        normalRangeFt: rangeMap?['normal'] as int?,
        longRangeFt: rangeMap?['long'] as int?,
      );
    }

    ArmorData? armor;
    if (catIndex == 'armor' && raw['armor_class'] != null) {
      final acMap = raw['armor_class'] as Map<String, dynamic>;
      final dexBonus = acMap['dex_bonus'] as bool? ?? false;
      final maxBonus = acMap['max_bonus'] as int?;
      final armorType = switch (armorCat) {
        'light' => ArmorType.light,
        'medium' => ArmorType.medium,
        'heavy' => ArmorType.heavy,
        _ => ArmorType.shield,
      };
      armor = ArmorData(
        armorType: armorType,
        baseAc: acMap['base'] as int? ?? 10,
        dexCap: dexBonus ? maxBonus : 0,
        strengthReq: raw['str_minimum'] as int?,
        stealthDisadvantage: raw['stealth_disadvantage'] as bool? ?? false,
      );
    }

    final enDesc = (raw['desc'] as List<Object?>? ?? const [])
        .map((e) => e.toString())
        .join('\n\n');
    final ptDescHtml = pt?['description'] as String?;
    final ptDesc = ptDescHtml != null && ptDescHtml.trim().isNotEmpty
        ? HtmlSanitizer.toMarkdown(ptDescHtml)
        : null;

    final weightRaw = raw['weight'];
    final weightLb = weightRaw is num ? weightRaw.toDouble() : null;

    final packContents = (raw['contents'] as List<Object?>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((c) {
          final itemObj = c['item'] as Map<String, dynamic>?;
          final itemSlug = itemObj?['index'] as String?;
          if (itemSlug == null) return null;
          return EquipmentGrant(
            itemRef: '$packId:item:$itemSlug',
            qty: c['quantity'] as int? ?? 1,
          );
        })
        .whereType<EquipmentGrant>()
        .toList();

    const fallbackPackNamesPt = {
      'little-bag-of-sand': 'Saquinho de Areia',
      'string-10-feet': 'Barbante (3 metros)',
    };
    final effectivePtName = (ptName != null && ptName.trim().isNotEmpty)
        ? ptName.trim()
        : fallbackPackNamesPt[slug];

    return ItemEntry(
      id: '$packId:item:$slug',
      source: packId,
      isCustom: false,
      name: LocalizedText({'en': enName, 'pt-BR': ?effectivePtName}),
      category: category,
      costCp: _parseCostCp(raw['cost'] as Map<String, dynamic>?),
      weightLb: weightLb,
      weapon: weapon,
      armor: armor,
      packContents: packContents,
      description: LocalizedText({
        'en': enDesc.isEmpty ? enName : enDesc,
        if (ptDesc != null && ptDesc.isNotEmpty) 'pt-BR': ptDesc,
      }),
      tags: const ['SRD'],
    );
  }

  static ItemEntry _buildMagicItem(
    Map<String, dynamic> raw,
    Map<String, dynamic>? pt,
  ) {
    final slug = raw['index'] as String;
    final enName = raw['name'] as String;
    final ptName = pt?['name'] as String?;

    final catIndex =
        (raw['equipment_category'] as Map<String, dynamic>)['index'] as String;
    final category = switch (catIndex) {
      'ammunition' => ItemCategory.ammunition,
      'armor' => ItemCategory.armor,
      'potion' => ItemCategory.potion,
      'ring' => ItemCategory.ring,
      'rod' => ItemCategory.rod,
      'scroll' => ItemCategory.scroll,
      'staff' => ItemCategory.staff,
      'wand' => ItemCategory.wand,
      'weapon' => ItemCategory.weapon,
      _ => ItemCategory.wondrous,
    };

    final rarityName =
        ((raw['rarity'] as Map<String, dynamic>?)?['name'] as String?)
            ?.toLowerCase();
    final rarity = switch (rarityName) {
      'common' => ItemRarity.common,
      'uncommon' => ItemRarity.uncommon,
      'rare' => ItemRarity.rare,
      'very rare' => ItemRarity.veryRare,
      'legendary' => ItemRarity.legendary,
      'artifact' => ItemRarity.artifact,
      'varies' => ItemRarity.varies,
      _ => null,
    };

    final enDescList = (raw['desc'] as List<Object?>? ?? const [])
        .map((e) => e.toString())
        .toList();
    final enDesc = enDescList.join('\n\n');
    final requiresAttunement = enDesc.toLowerCase().contains(
      'requires attunement',
    );

    final ptDescHtml = pt?['description'] as String?;
    final ptDesc = ptDescHtml != null && ptDescHtml.trim().isNotEmpty
        ? HtmlSanitizer.toMarkdown(ptDescHtml)
        : null;

    return ItemEntry(
      id: '$packId:item:$slug',
      source: packId,
      isCustom: false,
      name: LocalizedText({
        'en': enName,
        if (ptName != null && ptName.trim().isNotEmpty) 'pt-BR': ptName.trim(),
      }),
      category: category,
      rarity: rarity,
      requiresAttunement: requiresAttunement,
      description: LocalizedText({
        'en': enDesc,
        if (ptDesc != null && ptDesc.isNotEmpty) 'pt-BR': ptDesc,
      }),
      tags: const ['SRD', 'Item Mágico'],
    );
  }

  static ItemEntry _buildTradeGoodItem(
    Map<String, dynamic> raw,
    Map<String, dynamic>? pt,
  ) {
    final slug = raw['index'] as String;
    final enName = raw['name'] as String;
    final ptName = pt?['name'] as String?;
    final ptDescHtml = pt?['description'] as String?;
    final ptDesc = ptDescHtml != null && ptDescHtml.trim().isNotEmpty
        ? HtmlSanitizer.toMarkdown(ptDescHtml)
        : null;
    final weightRaw = raw['weight'];

    return ItemEntry(
      id: '$packId:item:$slug',
      source: packId,
      isCustom: false,
      name: LocalizedText({
        'en': enName,
        if (ptName != null && ptName.trim().isNotEmpty) 'pt-BR': ptName.trim(),
      }),
      category: ItemCategory.tradeGood,
      costCp: _parseCostCp(raw['cost'] as Map<String, dynamic>?),
      weightLb: weightRaw is num ? weightRaw.toDouble() : null,
      description: LocalizedText({
        'en': enName,
        if (ptDesc != null && ptDesc.isNotEmpty) 'pt-BR': ptDesc,
      }),
      tags: const ['SRD', 'Bem Comercial'],
    );
  }

  static int? _parseCostCp(Map<String, dynamic>? cost) {
    if (cost == null) return null;
    final qty = cost['quantity'];
    final unit = (cost['unit'] as String?)?.toLowerCase();
    if (qty is! num || unit == null) return null;
    final mult = switch (unit) {
      'cp' => 1,
      'sp' => 10,
      'ep' => 50,
      'gp' => 100,
      'pp' => 1000,
      _ => 1,
    };
    return (qty * mult).round();
  }

  static void _writeCoverageReport({
    required String path,
    required int spellsTotal,
    required int spellsTranslated,
    required int itemsTotal,
    required int itemsTranslated,
    required List<String> untranslatedItems,
    required CharacterContentStats characterStats,
  }) {
    String pct(int num, int den) =>
        den == 0 ? '0.0' : (num * 100 / den).toStringAsFixed(1);

    final spellPct = pct(spellsTranslated, spellsTotal);
    final itemPct = pct(itemsTranslated, itemsTotal);
    final racePct = pct(
      characterStats.racesTranslated,
      characterStats.racesTotal,
    );
    final classPct = pct(
      characterStats.classesTranslated,
      characterStats.classesTotal,
    );
    final subclassPct = pct(
      characterStats.subclassesTranslated,
      characterStats.subclassesTotal,
    );
    final bgPct = pct(
      characterStats.backgroundsTranslated,
      characterStats.backgroundsTotal,
    );

    final buf = StringBuffer()
      ..writeln('# Relatório de Cobertura pt-BR · SRD 5.1')
      ..writeln()
      ..writeln('| Tipo | Traduzidas | Total | Cobertura |')
      ..writeln('|---|---:|---:|---:|')
      ..writeln('| Magias | $spellsTranslated | $spellsTotal | $spellPct% |')
      ..writeln('| Itens | $itemsTranslated | $itemsTotal | $itemPct% |')
      ..writeln(
        '| Raças | ${characterStats.racesTranslated} | ${characterStats.racesTotal} | $racePct% |',
      )
      ..writeln(
        '| Classes | ${characterStats.classesTranslated} | ${characterStats.classesTotal} | $classPct% |',
      )
      ..writeln(
        '| Subclasses | ${characterStats.subclassesTranslated} | ${characterStats.subclassesTotal} | $subclassPct% |',
      )
      ..writeln(
        '| Antecedentes | ${characterStats.backgroundsTranslated} | ${characterStats.backgroundsTotal} | $bgPct% |',
      )
      ..writeln()
      ..writeln('## Itens em fallback EN (${untranslatedItems.length})')
      ..writeln();
    for (final name in untranslatedItems) {
      buf.writeln('- $name');
    }
    File(path).writeAsStringSync(buf.toString());
  }
}

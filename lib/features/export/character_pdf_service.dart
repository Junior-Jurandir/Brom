import 'dart:convert';
import 'dart:isolate';

import 'package:content_model/content_model.dart';
import 'package:dnd_rules/dnd_rules.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Bundled static TTF font bytes used for offline PDF generation (`ADR 0006`).
class CharacterPdfFonts {
  const CharacterPdfFonts({
    required this.cinzelRegular,
    required this.cinzelBold,
    required this.interRegular,
    required this.interBold,
    required this.alegreyaRegular,
    required this.alegreyaItalic,
  });

  final ByteData cinzelRegular;
  final ByteData cinzelBold;
  final ByteData interRegular;
  final ByteData interBold;
  final ByteData alegreyaRegular;
  final ByteData alegreyaItalic;

  static Future<CharacterPdfFonts> loadFromBundle([AssetBundle? bundle]) async {
    final assets = bundle ?? rootBundle;
    final cinzelRegular = await assets.load('assets/fonts/Cinzel-Regular.ttf');
    final cinzelBold = await assets.load('assets/fonts/Cinzel-Bold.ttf');
    final interRegular = await assets.load('assets/fonts/Inter-Regular.ttf');
    final interBold = await assets.load('assets/fonts/Inter-Bold.ttf');
    final alegreyaRegular = await assets.load(
      'assets/fonts/Alegreya-Regular.ttf',
    );
    final alegreyaItalic = await assets.load(
      'assets/fonts/Alegreya-Italic.ttf',
    );
    return CharacterPdfFonts(
      cinzelRegular: cinzelRegular,
      cinzelBold: cinzelBold,
      interRegular: interRegular,
      interBold: interBold,
      alegreyaRegular: alegreyaRegular,
      alegreyaItalic: alegreyaItalic,
    );
  }
}

class PdfAbilityRow {
  const PdfAbilityRow({
    required this.shortName,
    required this.fullName,
    required this.score,
    required this.mod,
    required this.save,
    required this.saveProficient,
  });

  final String shortName;
  final String fullName;
  final int score;
  final int mod;
  final int save;
  final bool saveProficient;
}

class PdfSkillRow {
  const PdfSkillRow({
    required this.name,
    required this.abilityShort,
    required this.bonus,
    required this.isProficient,
    required this.isExpertise,
  });

  final String name;
  final String abilityShort;
  final int bonus;
  final bool isProficient;
  final bool isExpertise;
}

class PdfAttackRow {
  const PdfAttackRow({
    required this.name,
    required this.toHit,
    required this.damage,
  });

  final String name;
  final String toHit;
  final String damage;
}

class PdfInventoryRow {
  const PdfInventoryRow({
    required this.name,
    required this.qty,
    required this.weight,
    required this.status,
    required this.notes,
  });

  final String name;
  final int qty;
  final String weight;
  final String status;
  final String notes;
}

class PdfCasterSummary {
  const PdfCasterSummary({
    required this.className,
    required this.abilityShort,
    required this.saveDc,
    required this.attackBonus,
  });

  final String className;
  final String abilityShort;
  final int saveDc;
  final int attackBonus;
}

class PdfSpellEntryRow {
  const PdfSpellEntryRow({
    required this.name,
    required this.schoolOrMeta,
    required this.flags,
    required this.missing,
  });

  final String name;
  final String schoolOrMeta;
  final String flags;
  final bool missing;
}

/// Pure-Dart DTO containing all pre-resolved data needed to render the 2- or 3-page A4 PDF.
class CharacterPdfInput {
  const CharacterPdfInput({
    required this.name,
    required this.raceLabel,
    required this.classLabel,
    required this.backgroundLabel,
    required this.alignmentLabel,
    required this.xpLabel,
    required this.totalLevel,
    required this.proficiencyBonus,
    required this.inspiration,
    required this.passivePerception,
    required this.armorClass,
    required this.initiative,
    required this.speedLabel,
    required this.hpCurrent,
    required this.hpMax,
    required this.hpTemp,
    required this.hitDiceLabel,
    required this.deathSuccesses,
    required this.deathFailures,
    required this.abilities,
    required this.skills,
    required this.attacks,
    required this.resources,
    required this.features,
    required this.proficienciesAndLanguages,
    required this.resistancesAndSenses,
    required this.portraitBytes,
    required this.appearanceSummary,
    required this.personalityTraits,
    required this.ideals,
    required this.bonds,
    required this.flaws,
    required this.backstory,
    required this.inventory,
    required this.currencyLabel,
    required this.carryLabel,
    required this.encumbered,
    required this.notes,
    required this.casters,
    required this.spellSlots,
    required this.pactSlots,
    required this.pactSlotLevel,
    required this.spellsByCircle,
    required this.unresolvedSpells,
  });

  final String name;
  final String raceLabel;
  final String classLabel;
  final String backgroundLabel;
  final String alignmentLabel;
  final String xpLabel;
  final int totalLevel;
  final int proficiencyBonus;
  final bool inspiration;
  final int passivePerception;
  final int armorClass;
  final int initiative;
  final String speedLabel;
  final int hpCurrent;
  final int hpMax;
  final int hpTemp;
  final String hitDiceLabel;
  final int deathSuccesses;
  final int deathFailures;
  final List<PdfAbilityRow> abilities;
  final List<PdfSkillRow> skills;
  final List<PdfAttackRow> attacks;
  final List<String> resources;
  final List<String> features;
  final List<String> proficienciesAndLanguages;
  final List<String> resistancesAndSenses;
  final Uint8List? portraitBytes;
  final String appearanceSummary;
  final String personalityTraits;
  final String ideals;
  final String bonds;
  final String flaws;
  final String backstory;
  final List<PdfInventoryRow> inventory;
  final String currencyLabel;
  final String carryLabel;
  final bool encumbered;
  final String notes;
  final List<PdfCasterSummary> casters;
  final Map<int, int> spellSlots;
  final int pactSlots;
  final int pactSlotLevel;
  final Map<int, List<PdfSpellEntryRow>> spellsByCircle;
  final List<PdfSpellEntryRow> unresolvedSpells;

  bool get hasSpellSection =>
      casters.isNotEmpty ||
      spellSlots.isNotEmpty ||
      pactSlots > 0 ||
      spellsByCircle.isNotEmpty ||
      unresolvedSpells.isNotEmpty;

  factory CharacterPdfInput.fromCharacter({
    required CharacterDocument doc,
    required ComputedSheet sheet,
    required ContentIndex content,
    required UnitSystem unitSystem,
  }) {
    final race = content.raceById(doc.raceRef);
    final subrace = doc.subraceRef != null
        ? content.subraceById(doc.subraceRef)
        : null;
    final bg = doc.backgroundRef != null
        ? content.backgroundById(doc.backgroundRef)
        : null;

    final raceLabel = race != null
        ? (subrace != null
              ? '${race.name.resolve().text} (${subrace.name.resolve().text})'
              : race.name.resolve().text)
        : doc.raceRef;

    final levelsByClass = <String, int>{};
    for (final lvl in doc.levels) {
      levelsByClass[lvl.classRef] = (levelsByClass[lvl.classRef] ?? 0) + 1;
    }
    final classLabel = levelsByClass.entries
        .map((e) {
          final cls = content.classById(e.key);
          final name = cls?.name.resolve().text ?? e.key.split(':').last;
          final subRef = doc.subclasses[e.key];
          final sub = subRef != null ? content.subclassById(subRef) : null;
          return sub != null
              ? '$name (${sub.name.resolve().text}) ${e.value}'
              : '$name ${e.value}';
        })
        .join(' / ');

    final backgroundLabel = bg != null
        ? bg.name.resolve().text
        : (doc.backgroundRef == 'custom' ||
                  doc.backgroundRef == 'srd-5.1:background:custom'
              ? 'Antecedente Personalizado'
              : (doc.backgroundRef ?? '—'));

    final xpLabel = doc.progressionMode == ProgressionMode.xp
        ? '${doc.xp} XP'
        : 'Marco';

    final hitDiceLabel = sheet.hitDiceByDie.entries
        .map((e) => '${e.value}d${e.key}')
        .join(' + ');

    final abilities = [
      for (final ability in Ability.values)
        PdfAbilityRow(
          shortName: ability.shortPtBr,
          fullName: ability.ptBr,
          score: sheet.abilities[ability] ?? 10,
          mod: sheet.abilityModifiers[ability] ?? 0,
          save:
              sheet.savingThrows[ability]?.total ??
              (sheet.abilityModifiers[ability] ?? 0),
          saveProficient: sheet.savingThrowProficient[ability] ?? false,
        ),
    ];

    final skills = [
      for (final skill in Skill.values)
        if (sheet.skills[skill] != null)
          PdfSkillRow(
            name: skill.ptBr,
            abilityShort: sheet.skills[skill]!.ability.shortPtBr,
            bonus: sheet.skills[skill]!.bonus,
            isProficient:
                sheet.skills[skill]!.level != SkillProficiencyLevel.none,
            isExpertise:
                sheet.skills[skill]!.level == SkillProficiencyLevel.expertise,
          ),
    ];

    final attacks = [
      for (final atk in sheet.attacks)
        PdfAttackRow(
          name: atk.name,
          toHit: _signed(atk.toHit),
          damage:
              '${atk.damageDice}${atk.damageBonus == 0 ? '' : _signed(atk.damageBonus)} ${atk.damageType.ptBr.toLowerCase()}',
        ),
    ];

    final resources = [
      for (final res in sheet.resources)
        () {
          final spent = doc.state.resourcesSpent[res.id] ?? 0;
          final rem = (res.maxUses - spent).clamp(0, res.maxUses);
          return '${res.namePtBr}: $rem/${res.maxUses}';
        }(),
    ];

    final features = [
      for (final f in sheet.activeFeatures) f.name.resolve().text,
    ];

    final profsAndLangs = <String>[
      if (sheet.languages.isNotEmpty)
        'Idiomas: ${(sheet.languages.toList()..sort()).join(', ')}',
      if (sheet.proficiencies.isNotEmpty)
        'Proficiências: ${(sheet.proficiencies.map(_formatProfCode).toList()..sort()).join(', ')}',
    ];

    final resAndSenses = <String>[
      if (sheet.resistances.isNotEmpty)
        'Resistências: ${sheet.resistances.map((r) => r.ptBr).join(', ')}',
      if (sheet.senses.isNotEmpty)
        'Sentidos: ${sheet.senses.entries.map((e) => '${e.key} ${formatDistanceFt(e.value, unitSystem)}').join(', ')}',
      if (doc.state.conditions.isNotEmpty)
        'Condições: ${doc.state.conditions.map((c) => c.ptBr).join(', ')}',
      if (doc.state.exhaustion > 0) 'Exaustão: nível ${doc.state.exhaustion}',
    ];

    Uint8List? portraitBytes;
    if (doc.details.portraitBase64 != null &&
        doc.details.portraitBase64!.isNotEmpty) {
      try {
        portraitBytes = base64Decode(doc.details.portraitBase64!);
      } on FormatException {
        portraitBytes = null;
      }
    }

    final d = doc.details;
    final appearanceParts = <String>[
      if (d.age.trim().isNotEmpty) 'Idade: ${d.age.trim()}',
      if (d.height.trim().isNotEmpty) 'Altura: ${d.height.trim()}',
      if (d.weight.trim().isNotEmpty) 'Peso: ${d.weight.trim()}',
      if (d.eyes.trim().isNotEmpty) 'Olhos: ${d.eyes.trim()}',
      if (d.skin.trim().isNotEmpty) 'Pele: ${d.skin.trim()}',
      if (d.hair.trim().isNotEmpty) 'Cabelos: ${d.hair.trim()}',
    ];

    final inventory = [
      for (final entry in doc.inventory)
        () {
          final item = content.itemById(entry.itemRef);
          final status = <String>[
            if (item == null) 'Conteúdo ausente',
            if (entry.equipped) 'Equip.',
            if (entry.attuned) 'Sint.',
          ];
          final unitW = item?.weightLb ?? 0;
          return PdfInventoryRow(
            name: item?.name.resolve().text ?? entry.itemRef,
            qty: entry.qty,
            weight: unitW > 0
                ? formatWeightLb(unitW * entry.qty, unitSystem)
                : '—',
            status: status.isEmpty ? '—' : status.join(', '),
            notes: entry.notes.trim(),
          );
        }(),
    ];

    final c = doc.currency;
    final currencyLabel =
        '${c.pp} PL · ${c.gp} PO · ${c.ep} PE · ${c.sp} PP · ${c.cp} PC';
    final carryLabel =
        '${formatWeightLb(sheet.carriedWeightLb, unitSystem)} / '
        '${formatWeightLb(sheet.carryingCapacityLb, unitSystem)}';

    final casters = [
      for (final sc in sheet.spellcastingByClass.values)
        PdfCasterSummary(
          className: sc.classNamePtBr,
          abilityShort: sc.ability.shortPtBr,
          saveDc: sc.spellSaveDc,
          attackBonus: sc.spellAttackBonus,
        ),
    ];

    final spellsByCircle = <int, List<PdfSpellEntryRow>>{};
    final unresolvedSpells = <PdfSpellEntryRow>[];
    for (final entry in doc.spells) {
      final sp = content.spellById(entry.spellRef);
      if (sp == null) {
        unresolvedSpells.add(
          PdfSpellEntryRow(
            name: entry.spellRef,
            schoolOrMeta: entry.classRef,
            flags: 'Conteúdo ausente',
            missing: true,
          ),
        );
        continue;
      }
      final flags = <String>[
        if (entry.prepared || entry.alwaysPrepared) '[P]',
        if (sp.duration.concentration) '[C]',
        if (sp.ritual) '[R]',
      ];
      spellsByCircle
          .putIfAbsent(sp.level, () => [])
          .add(
            PdfSpellEntryRow(
              name: sp.name.resolve().text,
              schoolOrMeta:
                  '${sp.school.ptBr} · ${sp.castingTime.formatPtBr()}',
              flags: flags.join(' '),
              missing: false,
            ),
          );
    }

    return CharacterPdfInput(
      name: doc.name,
      raceLabel: raceLabel,
      classLabel: classLabel,
      backgroundLabel: backgroundLabel,
      alignmentLabel: doc.details.alignment?.ptBr ?? '—',
      xpLabel: xpLabel,
      totalLevel: sheet.totalLevel,
      proficiencyBonus: sheet.proficiencyBonus,
      inspiration: doc.state.inspiration,
      passivePerception: sheet.passivePerception,
      armorClass: sheet.armorClass.total,
      initiative: sheet.initiative.total,
      speedLabel: formatDistanceFt(sheet.speedFt.total, unitSystem),
      hpCurrent: doc.state.hpCurrent,
      hpMax: sheet.hpMax.total,
      hpTemp: doc.state.hpTemp,
      hitDiceLabel: hitDiceLabel.isEmpty ? '—' : hitDiceLabel,
      deathSuccesses: doc.state.deathSaveSuccesses,
      deathFailures: doc.state.deathSaveFailures,
      abilities: abilities,
      skills: skills,
      attacks: attacks,
      resources: resources,
      features: features,
      proficienciesAndLanguages: profsAndLangs,
      resistancesAndSenses: resAndSenses,
      portraitBytes: portraitBytes,
      appearanceSummary: appearanceParts.join(' · '),
      personalityTraits: d.personalityTraits.trim(),
      ideals: d.ideals.trim(),
      bonds: d.bonds.trim(),
      flaws: d.flaws.trim(),
      backstory: d.backstory.trim(),
      inventory: inventory,
      currencyLabel: currencyLabel,
      carryLabel: carryLabel,
      encumbered: sheet.isEncumbered,
      notes: doc.notes.trim(),
      casters: casters,
      spellSlots: sheet.spellSlots,
      pactSlots: sheet.pactSlots,
      pactSlotLevel: sheet.pactSlotLevel,
      spellsByCircle: spellsByCircle,
      unresolvedSpells: unresolvedSpells,
    );
  }
}

/// Custom 2- or 3-page A4 character sheet PDF generator (`RF-EXP-004`, `ADR 0006`).
class CharacterPdfService {
  const CharacterPdfService._();

  static const PdfColor _accent = PdfColor.fromInt(0xFF7A2E1D);
  static const PdfColor _ink = PdfColor.fromInt(0xFF231D18);
  static const PdfColor _muted = PdfColor.fromInt(0xFF665B52);
  static const PdfColor _border = PdfColor.fromInt(0xFFCBBBA9);
  static const PdfColor _tint = PdfColor.fromInt(0xFFF6EFE6);

  /// Runs generation off the UI thread on Android/native via [Isolate.run].
  static Future<Uint8List> generateOffMainThread(
    CharacterPdfInput input,
    CharacterPdfFonts fonts,
  ) {
    if (kIsWeb) {
      return generate(input, fonts);
    }
    return Isolate.run(() => generate(input, fonts));
  }

  /// Generates the PDF bytes directly from [input] and [fonts].
  static Future<Uint8List> generate(
    CharacterPdfInput input,
    CharacterPdfFonts fonts,
  ) async {
    final cinzelRegular = pw.Font.ttf(fonts.cinzelRegular);
    final cinzelBold = pw.Font.ttf(fonts.cinzelBold);
    final interRegular = pw.Font.ttf(fonts.interRegular);
    final interBold = pw.Font.ttf(fonts.interBold);
    final alegreyaRegular = pw.Font.ttf(fonts.alegreyaRegular);
    final alegreyaItalic = pw.Font.ttf(fonts.alegreyaItalic);

    final theme = pw.ThemeData.withFont(
      base: interRegular,
      bold: interBold,
      italic: alegreyaItalic,
      boldItalic: cinzelBold,
    );

    final doc = pw.Document(
      title: '${input.name} — Brom',
      author: 'Brom',
      theme: theme,
    );

    // Page 1: Main character sheet
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(22, 20, 22, 20),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            _buildHeader(input, cinzelBold, interRegular, interBold),
            pw.SizedBox(height: 8),
            pw.Expanded(
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    flex: 28,
                    child: _buildLeftColumn(input, cinzelBold, interBold),
                  ),
                  pw.SizedBox(width: 8),
                  pw.Expanded(
                    flex: 38,
                    child: _buildMiddleColumn(input, cinzelBold, interBold),
                  ),
                  pw.SizedBox(width: 8),
                  pw.Expanded(
                    flex: 34,
                    child: _buildRightColumn(
                      input,
                      cinzelBold,
                      interRegular,
                      interBold,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 6),
            _buildFooter(context, cinzelRegular),
          ],
        ),
      ),
    );

    // Page 2: Details, Portrait, Inventory & Notes
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(24, 22, 24, 26),
        footer: (context) => _buildFooter(context, cinzelRegular),
        build: (context) => _buildDetailsAndInventoryPage(
          input,
          cinzelBold,
          alegreyaRegular,
          alegreyaItalic,
        ),
      ),
    );

    // Page 3: Grimoire & Spells (only if caster / has spells)
    if (input.hasSpellSection) {
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.fromLTRB(24, 22, 24, 26),
          footer: (context) => _buildFooter(context, cinzelRegular),
          build: (context) => _buildSpellcastingPage(input, cinzelBold),
        ),
      );
    }

    return doc.save();
  }

  static pw.Widget _buildHeader(
    CharacterPdfInput input,
    pw.Font cinzelBold,
    pw.Font interRegular,
    pw.Font interBold,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: _tint,
        border: pw.Border.all(color: _accent, width: 1.2),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Expanded(
            flex: 5,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  input.name,
                  style: pw.TextStyle(
                    font: cinzelBold,
                    fontSize: 18,
                    color: _accent,
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  '${input.raceLabel} · ${input.classLabel}',
                  style: pw.TextStyle(
                    font: interBold,
                    fontSize: 9.5,
                    color: _ink,
                  ),
                ),
              ],
            ),
          ),
          pw.Expanded(
            flex: 4,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'Antecedente: ${input.backgroundLabel}',
                  style: pw.TextStyle(font: interRegular, fontSize: 8.5),
                ),
                pw.Text(
                  'Alinhamento: ${input.alignmentLabel}',
                  style: pw.TextStyle(font: interRegular, fontSize: 8.5),
                ),
                pw.Text(
                  'Nível ${input.totalLevel} · ${input.xpLabel}',
                  style: pw.TextStyle(
                    font: interBold,
                    fontSize: 8.5,
                    color: _accent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildLeftColumn(
    CharacterPdfInput input,
    pw.Font cinzelBold,
    pw.Font interBold,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        _sectionTitle('Atributos', cinzelBold),
        pw.SizedBox(height: 4),
        for (final ab in input.abilities)
          pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 4),
            padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: _border),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      ab.shortName,
                      style: pw.TextStyle(
                        font: interBold,
                        fontSize: 9,
                        color: _accent,
                      ),
                    ),
                    pw.Text(
                      ab.fullName,
                      style: const pw.TextStyle(fontSize: 7.5, color: _muted),
                    ),
                  ],
                ),
                pw.Row(
                  children: [
                    pw.Text(
                      '${ab.score}',
                      style: const pw.TextStyle(fontSize: 9, color: _muted),
                    ),
                    pw.SizedBox(width: 6),
                    pw.Container(
                      width: 28,
                      alignment: pw.Alignment.center,
                      padding: const pw.EdgeInsets.symmetric(vertical: 2),
                      decoration: const pw.BoxDecoration(
                        color: _tint,
                        borderRadius: pw.BorderRadius.all(
                          pw.Radius.circular(3),
                        ),
                      ),
                      child: pw.Text(
                        _signed(ab.mod),
                        style: pw.TextStyle(
                          font: interBold,
                          fontSize: 10.5,
                          color: _ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        pw.SizedBox(height: 4),
        _infoBadgeRow(
          'Bônus de Proficiência',
          '+${input.proficiencyBonus}',
          interBold,
        ),
        pw.SizedBox(height: 3),
        _infoBadgeRow(
          'Inspiração',
          input.inspiration ? 'Sim' : 'Não',
          interBold,
        ),
        pw.SizedBox(height: 3),
        _infoBadgeRow(
          'Percepção Passiva',
          '${input.passivePerception}',
          interBold,
        ),
        pw.SizedBox(height: 6),
        _sectionTitle('Salvaguardas', cinzelBold),
        pw.SizedBox(height: 4),
        pw.Container(
          padding: const pw.EdgeInsets.all(6),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: _border),
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
          ),
          child: pw.Column(
            children: [
              for (final ab in input.abilities)
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        '${ab.saveProficient ? '●' : '○'} ${ab.fullName}',
                        style: pw.TextStyle(
                          font: ab.saveProficient ? interBold : null,
                          fontSize: 8,
                        ),
                      ),
                      pw.Text(
                        _signed(ab.save),
                        style: pw.TextStyle(
                          font: ab.saveProficient ? interBold : null,
                          fontSize: 8.5,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildMiddleColumn(
    CharacterPdfInput input,
    pw.Font cinzelBold,
    pw.Font interBold,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        _sectionTitle('Combate', cinzelBold),
        pw.SizedBox(height: 4),
        pw.Row(
          children: [
            _statTile('CA', '${input.armorClass}', interBold),
            pw.SizedBox(width: 4),
            _statTile('Iniciativa', _signed(input.initiative), interBold),
            pw.SizedBox(width: 4),
            _statTile('Desloc.', input.speedLabel, interBold),
          ],
        ),
        pw.SizedBox(height: 4),
        pw.Container(
          padding: const pw.EdgeInsets.all(6),
          decoration: pw.BoxDecoration(
            color: _tint,
            border: pw.Border.all(color: _border),
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Pontos de Vida',
                    style: pw.TextStyle(font: interBold, fontSize: 8.5),
                  ),
                  pw.Text(
                    '${input.hpCurrent} / ${input.hpMax}'
                    '${input.hpTemp > 0 ? ' (+${input.hpTemp} temp.)' : ''}',
                    style: pw.TextStyle(
                      font: interBold,
                      fontSize: 10,
                      color: _accent,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 2),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Dados de Vida: ${input.hitDiceLabel}',
                    style: const pw.TextStyle(fontSize: 7.5, color: _muted),
                  ),
                  pw.Text(
                    'Morte: ✓${input.deathSuccesses} / ✗${input.deathFailures}',
                    style: const pw.TextStyle(fontSize: 7.5, color: _muted),
                  ),
                ],
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 6),
        _sectionTitle('Perícias', cinzelBold),
        pw.SizedBox(height: 4),
        pw.Expanded(
          child: pw.Container(
            padding: const pw.EdgeInsets.all(6),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: _border),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                for (final sk in input.skills)
                  pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(vertical: 1.2),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Expanded(
                          child: pw.Text(
                            '${sk.isExpertise ? '◆' : (sk.isProficient ? '●' : '○')} '
                            '${sk.name} (${sk.abilityShort})',
                            style: pw.TextStyle(
                              font: sk.isProficient ? interBold : null,
                              fontSize: 7.7,
                            ),
                            maxLines: 1,
                          ),
                        ),
                        pw.Text(
                          _signed(sk.bonus),
                          style: pw.TextStyle(
                            font: sk.isProficient ? interBold : null,
                            fontSize: 8,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildRightColumn(
    CharacterPdfInput input,
    pw.Font cinzelBold,
    pw.Font interRegular,
    pw.Font interBold,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        _sectionTitle('Ataques', cinzelBold),
        pw.SizedBox(height: 4),
        pw.Container(
          padding: const pw.EdgeInsets.all(6),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: _border),
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
          ),
          child: input.attacks.isEmpty
              ? pw.Text(
                  'Nenhum ataque registrado.',
                  style: pw.TextStyle(
                    font: interRegular,
                    fontSize: 8,
                    color: _muted,
                  ),
                )
              : pw.Column(
                  children: [
                    for (final atk in input.attacks.take(6))
                      pw.Padding(
                        padding: const pw.EdgeInsets.only(bottom: 3),
                        child: pw.Row(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Expanded(
                              flex: 5,
                              child: pw.Text(
                                atk.name,
                                style: pw.TextStyle(
                                  font: interBold,
                                  fontSize: 8,
                                ),
                              ),
                            ),
                            pw.SizedBox(width: 4),
                            pw.Text(
                              atk.toHit,
                              style: pw.TextStyle(
                                font: interBold,
                                fontSize: 8,
                                color: _accent,
                              ),
                            ),
                            pw.SizedBox(width: 6),
                            pw.Expanded(
                              flex: 5,
                              child: pw.Text(
                                atk.damage,
                                textAlign: pw.TextAlign.right,
                                style: const pw.TextStyle(fontSize: 7.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
        pw.SizedBox(height: 6),
        if (input.resources.isNotEmpty) ...[
          _sectionTitle('Recursos de Classe', cinzelBold),
          pw.SizedBox(height: 4),
          _bulletBox(input.resources, fontSize: 7.8),
          pw.SizedBox(height: 6),
        ],
        _sectionTitle('Características e Traços', cinzelBold),
        pw.SizedBox(height: 4),
        pw.Expanded(
          child: _bulletBox(
            input.features.take(18).toList(),
            emptyText: 'Nenhuma característica.',
            fontSize: 7.6,
          ),
        ),
        if (input.proficienciesAndLanguages.isNotEmpty ||
            input.resistancesAndSenses.isNotEmpty) ...[
          pw.SizedBox(height: 6),
          _sectionTitle('Proficiências e Sentidos', cinzelBold),
          pw.SizedBox(height: 4),
          _bulletBox([
            ...input.proficienciesAndLanguages,
            ...input.resistancesAndSenses,
          ], fontSize: 7.4),
        ],
      ],
    );
  }

  static List<pw.Widget> _buildDetailsAndInventoryPage(
    CharacterPdfInput input,
    pw.Font cinzelBold,
    pw.Font alegreyaRegular,
    pw.Font alegreyaItalic,
  ) {
    pw.MemoryImage? portrait;
    if (input.portraitBytes != null && input.portraitBytes!.isNotEmpty) {
      try {
        portrait = pw.MemoryImage(input.portraitBytes!);
      } on Object {
        portrait = null;
      }
    }

    return [
      pw.Text(
        '${input.name} — Detalhes e Inventário',
        style: pw.TextStyle(font: cinzelBold, fontSize: 14, color: _accent),
      ),
      pw.Divider(color: _border),
      pw.SizedBox(height: 4),
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (portrait != null) ...[
            pw.Container(
              width: 96,
              height: 112,
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: _border),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
              ),
              child: pw.ClipRRect(
                horizontalRadius: 4,
                verticalRadius: 4,
                child: pw.Image(portrait, fit: pw.BoxFit.cover),
              ),
            ),
            pw.SizedBox(width: 12),
          ],
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (input.appearanceSummary.isNotEmpty) ...[
                  pw.Text(
                    input.appearanceSummary,
                    style: const pw.TextStyle(fontSize: 8.5, color: _muted),
                  ),
                  pw.SizedBox(height: 6),
                ],
                _detailBlock(
                  'Traços de Personalidade',
                  input.personalityTraits,
                ),
                _detailBlock('Ideais', input.ideals),
                _detailBlock('Vínculos', input.bonds),
                _detailBlock('Defeitos', input.flaws),
              ],
            ),
          ),
        ],
      ),
      if (input.backstory.isNotEmpty) ...[
        pw.SizedBox(height: 6),
        _sectionTitle('História', cinzelBold),
        pw.SizedBox(height: 3),
        pw.Text(
          input.backstory,
          style: pw.TextStyle(font: alegreyaRegular, fontSize: 9.5),
        ),
      ],
      pw.SizedBox(height: 10),
      _sectionTitle('Inventário', cinzelBold),
      pw.SizedBox(height: 4),
      pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: pw.BoxDecoration(
          color: _tint,
          border: pw.Border.all(color: _border),
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Moedas: ${input.currencyLabel}',
              style: const pw.TextStyle(fontSize: 8.5),
            ),
            pw.Text(
              'Carga: ${input.carryLabel}${input.encumbered ? ' (Sobrecarregado)' : ''}',
              style: pw.TextStyle(
                fontSize: 8.5,
                color: input.encumbered ? _accent : _ink,
              ),
            ),
          ],
        ),
      ),
      pw.SizedBox(height: 6),
      if (input.inventory.isEmpty)
        pw.Text(
          'Inventário vazio.',
          style: pw.TextStyle(font: alegreyaItalic, fontSize: 9, color: _muted),
        )
      else
        pw.TableHelper.fromTextArray(
          headerStyle: const pw.TextStyle(
            fontWeight: pw.FontWeight.bold,
            fontSize: 8.5,
            color: _ink,
          ),
          cellStyle: const pw.TextStyle(fontSize: 8),
          headerDecoration: const pw.BoxDecoration(color: _tint),
          border: pw.TableBorder.all(color: _border, width: 0.5),
          cellPadding: const pw.EdgeInsets.symmetric(
            horizontal: 5,
            vertical: 3,
          ),
          headers: const ['Item', 'Qtd.', 'Peso', 'Status', 'Notas'],
          data: [
            for (final row in input.inventory)
              [
                row.name,
                '${row.qty}',
                row.weight,
                row.status,
                row.notes.isEmpty ? '—' : row.notes,
              ],
          ],
        ),
      if (input.notes.isNotEmpty) ...[
        pw.SizedBox(height: 10),
        _sectionTitle('Notas Livres', cinzelBold),
        pw.SizedBox(height: 4),
        pw.Text(
          input.notes,
          style: pw.TextStyle(font: alegreyaRegular, fontSize: 9.5),
        ),
      ],
    ];
  }

  static List<pw.Widget> _buildSpellcastingPage(
    CharacterPdfInput input,
    pw.Font cinzelBold,
  ) {
    final circles = input.spellsByCircle.keys.toList()..sort();
    return [
      pw.Text(
        '${input.name} — Grimório e Magias',
        style: pw.TextStyle(font: cinzelBold, fontSize: 14, color: _accent),
      ),
      pw.Divider(color: _border),
      pw.SizedBox(height: 4),
      if (input.casters.isNotEmpty) ...[
        pw.Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final c in input.casters)
              pw.Container(
                padding: const pw.EdgeInsets.all(7),
                decoration: pw.BoxDecoration(
                  color: _tint,
                  border: pw.Border.all(color: _border),
                  borderRadius: const pw.BorderRadius.all(
                    pw.Radius.circular(4),
                  ),
                ),
                child: pw.Text(
                  '${c.className} (${c.abilityShort}) · CD ${c.saveDc} · Ataque ${_signed(c.attackBonus)}',
                  style: const pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 8.5,
                  ),
                ),
              ),
          ],
        ),
        pw.SizedBox(height: 8),
      ],
      if (input.spellSlots.isNotEmpty || input.pactSlots > 0) ...[
        _sectionTitle('Espaços de Magia', cinzelBold),
        pw.SizedBox(height: 4),
        pw.Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final entry in input.spellSlots.entries)
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: _border),
                  borderRadius: const pw.BorderRadius.all(
                    pw.Radius.circular(3),
                  ),
                ),
                child: pw.Text(
                  '${entry.key}º Círculo: ${'□ ' * entry.value}',
                  style: const pw.TextStyle(fontSize: 8.5),
                ),
              ),
            if (input.pactSlots > 0)
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: _accent),
                  borderRadius: const pw.BorderRadius.all(
                    pw.Radius.circular(3),
                  ),
                ),
                child: pw.Text(
                  'Pacto (${input.pactSlotLevel}º): ${'□ ' * input.pactSlots}',
                  style: const pw.TextStyle(fontSize: 8.5),
                ),
              ),
          ],
        ),
        pw.SizedBox(height: 8),
      ],
      for (final circle in circles) ...[
        _sectionTitle(circle == 0 ? 'Truques' : '$circleº Círculo', cinzelBold),
        pw.SizedBox(height: 3),
        for (final sp in input.spellsByCircle[circle]!)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 2.5),
            child: pw.Row(
              children: [
                pw.Expanded(
                  flex: 4,
                  child: pw.Text(
                    sp.name,
                    style: const pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 8.5,
                    ),
                  ),
                ),
                pw.Expanded(
                  flex: 4,
                  child: pw.Text(
                    sp.schoolOrMeta,
                    style: const pw.TextStyle(fontSize: 8, color: _muted),
                  ),
                ),
                pw.Expanded(
                  flex: 2,
                  child: pw.Text(
                    sp.flags,
                    textAlign: pw.TextAlign.right,
                    style: const pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 8,
                      color: _accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
        pw.SizedBox(height: 6),
      ],
      if (input.unresolvedSpells.isNotEmpty) ...[
        _sectionTitle('Magias com Conteúdo Ausente', cinzelBold),
        pw.SizedBox(height: 3),
        for (final sp in input.unresolvedSpells)
          pw.Text(
            '• ${sp.name} [${sp.flags}]',
            style: const pw.TextStyle(fontSize: 8, color: _muted),
          ),
      ],
    ];
  }

  static pw.Widget _sectionTitle(String text, pw.Font cinzelBold) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 2),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: _accent, width: 0.8)),
      ),
      child: pw.Text(
        text,
        style: pw.TextStyle(font: cinzelBold, fontSize: 9.5, color: _accent),
      ),
    );
  }

  static pw.Widget _statTile(String label, String value, pw.Font bold) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 4),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: _border),
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
        ),
        child: pw.Column(
          children: [
            pw.Text(
              value,
              style: pw.TextStyle(font: bold, fontSize: 10.5, color: _ink),
            ),
            pw.Text(
              label,
              style: const pw.TextStyle(fontSize: 7.2, color: _muted),
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _infoBadgeRow(String label, String value, pw.Font bold) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
      decoration: pw.BoxDecoration(
        color: _tint,
        border: pw.Border.all(color: _border),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(3)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 7.8)),
          pw.Text(
            value,
            style: pw.TextStyle(font: bold, fontSize: 8.5, color: _accent),
          ),
        ],
      ),
    );
  }

  static pw.Widget _bulletBox(
    List<String> lines, {
    String emptyText = '—',
    double fontSize = 7.8,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(6),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _border),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      child: lines.isEmpty
          ? pw.Text(
              emptyText,
              style: pw.TextStyle(fontSize: fontSize, color: _muted),
            )
          : pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                for (final line in lines)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 1.8),
                    child: pw.Text(
                      '• $line',
                      style: pw.TextStyle(fontSize: fontSize),
                    ),
                  ),
              ],
            ),
    );
  }

  static pw.Widget _detailBlock(String label, String value) {
    if (value.isEmpty) return pw.SizedBox();
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.RichText(
        text: pw.TextSpan(
          children: [
            pw.TextSpan(
              text: '$label: ',
              style: const pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 8.5,
              ),
            ),
            pw.TextSpan(text: value, style: const pw.TextStyle(fontSize: 8.5)),
          ],
        ),
      ),
    );
  }

  static pw.Widget _buildFooter(pw.Context context, pw.Font cinzelRegular) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 4),
      decoration: const pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: _border, width: 0.5)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Gerado por Brom · Regras D&D 5e SRD 5.1 (CC-BY-4.0)',
            style: pw.TextStyle(
              font: cinzelRegular,
              fontSize: 7.5,
              color: _muted,
            ),
          ),
          pw.Text(
            'Página ${context.pageNumber} de ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 7.5, color: _muted),
          ),
        ],
      ),
    );
  }
}

String _signed(int value) => value >= 0 ? '+$value' : '$value';

String _formatProfCode(String raw) {
  final idx = raw.indexOf(':');
  if (idx < 0) return raw;
  return raw.substring(idx + 1);
}

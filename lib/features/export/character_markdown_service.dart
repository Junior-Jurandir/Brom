import 'package:content_model/content_model.dart';
import 'package:dnd_rules/dnd_rules.dart';

/// Exports a human-readable Markdown sheet matching `docs/tecnico/05-exportacao-importacao.md` §2 (`RF-EXP-003`).
String exportCharacterMarkdown(
  CharacterDocument doc,
  ComputedSheet sheet,
  ContentIndex content, {
  UnitSystem unitSystem = UnitSystem.metric,
}) {
  final out = StringBuffer();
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
      : 'Conteúdo ausente (${doc.raceRef})';

  final levelsByClass = <String, int>{};
  for (final lvl in doc.levels) {
    levelsByClass[lvl.classRef] = (levelsByClass[lvl.classRef] ?? 0) + 1;
  }
  final classLabel = levelsByClass.entries
      .map((e) {
        final cls = content.classById(e.key);
        final name = cls?.name.resolve().text ?? e.key;
        final subRef = doc.subclasses[e.key];
        final sub = subRef != null ? content.subclassById(subRef) : null;
        if (sub != null) {
          return '$name (${sub.name.resolve().text}) ${e.value}';
        }
        return '$name ${e.value}';
      })
      .join(' / ');

  final bgLabel = bg != null
      ? bg.name.resolve().text
      : (doc.backgroundRef == 'custom' ||
                doc.backgroundRef == 'srd-5.1:background:custom'
            ? 'Antecedente Personalizado'
            : (doc.backgroundRef ?? 'Nenhum'));

  out.writeln('# ${doc.name}');
  final subtitleParts = <String>[
    '**$raceLabel · $classLabel**',
    'Antecedente: $bgLabel',
    if (doc.details.alignment != null) doc.details.alignment!.ptBr,
    '`${doc.rules}`',
  ];
  out.writeln(subtitleParts.join(' · '));
  out.writeln();

  final hpTempSuffix = doc.state.hpTemp > 0
      ? ' (+${doc.state.hpTemp} temp.)'
      : '';
  final hitDiceStr = sheet.hitDiceByDie.entries
      .map((e) => '${e.value}d${e.key}')
      .join(' + ');
  final xpLine = doc.progressionMode == ProgressionMode.xp
      ? ' · **XP:** ${doc.xp}'
      : ' · **Progressão:** Marco';

  out.writeln(
    '- **CA:** ${sheet.armorClass.total} | '
    '**PV:** ${doc.state.hpCurrent}/${sheet.hpMax.total}$hpTempSuffix | '
    '**Iniciativa:** ${_signed(sheet.initiative.total)} | '
    '**Deslocamento:** ${formatDistanceFt(sheet.speedFt.total, unitSystem)} | '
    '**BP:** +${sheet.proficiencyBonus}',
  );
  out.writeln(
    '- **Percepção Passiva:** ${sheet.passivePerception} | '
    '**Dados de Vida:** $hitDiceStr$xpLine',
  );
  out.writeln();

  out.writeln('## Atributos e Salvaguardas');
  out.writeln('| Atributo | Valor | Mod. | Salvaguarda |');
  out.writeln('|---|---:|---:|---:|');
  for (final ability in Ability.values) {
    final score = sheet.abilities[ability] ?? 10;
    final mod = sheet.abilityModifiers[ability] ?? 0;
    final save = sheet.savingThrows[ability]?.total ?? mod;
    final prof = sheet.savingThrowProficient[ability] ?? false;
    final nameCell = prof ? '**${ability.shortPtBr}**' : ability.shortPtBr;
    final saveCell = prof ? '**${_signed(save)}**' : _signed(save);
    out.writeln('| $nameCell | $score | ${_signed(mod)} | $saveCell |');
  }
  out.writeln();

  out.writeln('## Perícias');
  final skillChunks = <String>[];
  for (final skill in Skill.values) {
    final cs = sheet.skills[skill];
    if (cs == null) continue;
    final bonus = _signed(cs.bonus);
    final formatted = switch (cs.level) {
      SkillProficiencyLevel.expertise => '**${skill.ptBr} $bonus** (E)',
      SkillProficiencyLevel.proficient => '**${skill.ptBr} $bonus**',
      _ => '${skill.ptBr} $bonus',
    };
    skillChunks.add(formatted);
  }
  out.writeln(skillChunks.join(' · '));
  out.writeln();

  if (sheet.attacks.isNotEmpty) {
    out.writeln('## Ataques');
    for (final atk in sheet.attacks) {
      final bonusStr = atk.damageBonus == 0 ? '' : _signed(atk.damageBonus);
      out.writeln(
        '- **${atk.name}:** ${_signed(atk.toHit)} para acertar, '
        '${atk.damageDice}$bonusStr ${atk.damageType.ptBr.toLowerCase()}',
      );
    }
    out.writeln();
  }

  if (sheet.spellcastingByClass.isNotEmpty || doc.spells.isNotEmpty) {
    final casters = sheet.spellcastingByClass.values.map(
      (sc) =>
          '${sc.classNamePtBr} — ${sc.ability.shortPtBr} · CD ${sc.spellSaveDc} · Ataque ${_signed(sc.spellAttackBonus)}',
    );
    out.writeln(
      casters.isNotEmpty
          ? '## Conjuração (${casters.join('; ')})'
          : '## Conjuração',
    );
    if (sheet.spellSlots.isNotEmpty) {
      final slots = sheet.spellSlots.entries
          .map((e) => '${e.key}º (${e.value})')
          .join(' · ');
      out.writeln('- **Espaços de Magia:** $slots');
    }
    if (sheet.pactSlots > 0) {
      out.writeln(
        '- **Magia de Pacto:** ${sheet.pactSlots} espaço(s) de ${sheet.pactSlotLevel}º círculo',
      );
    }

    final resolvedByCircle = <int, List<String>>{};
    final unresolved = <String>[];
    for (final entry in doc.spells) {
      final sp = content.spellById(entry.spellRef);
      if (sp == null) {
        unresolved.add('*${entry.spellRef}* (Conteúdo ausente)');
        continue;
      }
      final flags = <String>[
        if (entry.prepared || entry.alwaysPrepared) 'P',
        if (sp.duration.concentration) 'C',
        if (sp.ritual) 'R',
      ];
      final suffix = flags.isEmpty ? '' : ' (${flags.join(', ')})';
      resolvedByCircle
          .putIfAbsent(sp.level, () => [])
          .add('*${sp.name.resolve().text}*$suffix');
    }
    final circles = resolvedByCircle.keys.toList()..sort();
    for (final circle in circles) {
      final label = circle == 0 ? 'Truques' : '$circleº Círculo';
      out.writeln('- **$label:** ${resolvedByCircle[circle]!.join(', ')}');
    }
    if (unresolved.isNotEmpty) {
      out.writeln('- **Conteúdo ausente:** ${unresolved.join(', ')}');
    }
    out.writeln();
  }

  if (sheet.resources.isNotEmpty || sheet.activeFeatures.isNotEmpty) {
    out.writeln('## Características e Recursos');
    for (final res in sheet.resources) {
      final spent = doc.state.resourcesSpent[res.id] ?? 0;
      final remaining = (res.maxUses - spent).clamp(0, res.maxUses);
      out.writeln('- **${res.namePtBr}:** $remaining/${res.maxUses} usos');
    }
    for (final feat in sheet.activeFeatures) {
      out.writeln('- ${feat.name.resolve().text}');
    }
    out.writeln();
  }

  out.writeln('## Inventário e Moedas');
  final c = doc.currency;
  out.writeln(
    '- **Moedas:** ${c.pp} PL · ${c.gp} PO · ${c.ep} PE · ${c.sp} PP · ${c.cp} PC',
  );
  out.writeln(
    '- **Carga:** ${formatWeightLb(sheet.carriedWeightLb, unitSystem)} / '
    '${formatWeightLb(sheet.carryingCapacityLb, unitSystem)}',
  );
  if (doc.inventory.isEmpty) {
    out.writeln('- *Inventário vazio.*');
  } else {
    for (final entry in doc.inventory) {
      final item = content.itemById(entry.itemRef);
      final name = item?.name.resolve().text ?? entry.itemRef;
      final tags = <String>[
        if (item == null) 'Conteúdo ausente',
        if (entry.equipped) 'Equipado',
        if (entry.attuned) 'Sintonizado',
      ];
      final tagText = tags.isEmpty ? '' : ' [${tags.join(', ')}]';
      final noteText = entry.notes.trim().isEmpty ? '' : ' — ${entry.notes}';
      final qtyText = entry.qty > 1 ? '${entry.qty}× ' : '';
      out.writeln('- $qtyText$name$tagText$noteText');
    }
  }

  final hasDetails =
      doc.details.personalityTraits.trim().isNotEmpty ||
      doc.details.ideals.trim().isNotEmpty ||
      doc.details.bonds.trim().isNotEmpty ||
      doc.details.flaws.trim().isNotEmpty ||
      doc.details.backstory.trim().isNotEmpty ||
      doc.notes.trim().isNotEmpty;
  if (hasDetails) {
    out.writeln();
    out.writeln('## Detalhes e Notas');
    if (doc.details.personalityTraits.trim().isNotEmpty) {
      out.writeln(
        '- **Traços de personalidade:** ${doc.details.personalityTraits.trim()}',
      );
    }
    if (doc.details.ideals.trim().isNotEmpty) {
      out.writeln('- **Ideais:** ${doc.details.ideals.trim()}');
    }
    if (doc.details.bonds.trim().isNotEmpty) {
      out.writeln('- **Vínculos:** ${doc.details.bonds.trim()}');
    }
    if (doc.details.flaws.trim().isNotEmpty) {
      out.writeln('- **Defeitos:** ${doc.details.flaws.trim()}');
    }
    if (doc.details.backstory.trim().isNotEmpty) {
      out.writeln();
      out.writeln(doc.details.backstory.trim());
    }
    if (doc.notes.trim().isNotEmpty) {
      out.writeln();
      out.writeln('### Notas');
      out.writeln(doc.notes.trim());
    }
  }

  return out.toString().trimRight();
}

String _signed(int value) => value >= 0 ? '+$value' : '$value';

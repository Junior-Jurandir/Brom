import 'dart:async';

import 'package:brom/app/providers.dart';
import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/features/characters/presentation/widgets/builder_steps.dart';
import 'package:brom/features/characters/presentation/widgets/stat_breakdown_sheet.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:content_model/content_model.dart';
import 'package:dnd_rules/dnd_rules.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class CharacterSheetScreen extends ConsumerWidget {
  const CharacterSheetScreen({super.key, required this.characterId});

  final String characterId;

  Future<void> _saveDoc(
    WidgetRef ref,
    CharacterDocument doc,
    ContentIndex content,
  ) async {
    final summary = buildCharacterSummary(doc, content);
    await ref.read(characterRepositoryProvider).save(doc, summary: summary);
  }

  Future<void> _promptHpChange(
    BuildContext context,
    WidgetRef ref,
    CharacterDocument doc,
    ComputedSheet sheet,
    ContentIndex content, {
    required bool isDamage,
  }) async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController();
    final amount = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isDamage ? l10n.sheetDamageAction : l10n.sheetHealAction),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.sheetAmountPrompt),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(context).pop(int.tryParse(ctrl.text.trim())),
            child: Text(l10n.commonConfirm),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (amount == null || amount <= 0) return;

    final now = DateTime.now();
    final updated = isDamage
        ? applyDamage(doc, amount, sheet, now: now).document
        : applyHealing(doc, amount, sheet, now: now);
    await _saveDoc(ref, updated, content);
  }

  Future<void> _runShortRest(
    BuildContext context,
    WidgetRef ref,
    CharacterDocument doc,
    ComputedSheet sheet,
    ContentIndex content,
  ) async {
    final l10n = AppLocalizations.of(context);
    final toSpend = <int, int>{};
    for (final die in sheet.hitDiceByDie.keys) {
      toSpend[die] = 0;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          title: Text(l10n.sheetShortRestTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.sheetShortRestBody),
              const SizedBox(height: 12),
              for (final entry in sheet.hitDiceByDie.entries) ...[
                Builder(
                  builder: (context) {
                    final total = entry.value;
                    final spent = doc.state.hitDiceSpent['d${entry.key}'] ?? 0;
                    final avail = (total - spent).clamp(0, total);
                    final sel = toSpend[entry.key] ?? 0;
                    return Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${l10n.sheetSpendHitDieLabel(entry.key)}\n'
                            '${l10n.sheetHitDiceAvailable(avail, total)}',
                          ),
                        ),
                        IconButton(
                          onPressed: sel > 0
                              ? () => setModalState(
                                  () => toSpend[entry.key] = sel - 1,
                                )
                              : null,
                          icon: const Icon(Icons.remove),
                        ),
                        Text('$sel'),
                        IconButton(
                          onPressed: sel < avail
                              ? () => setModalState(
                                  () => toSpend[entry.key] = sel + 1,
                                )
                              : null,
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.commonConfirm),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;
    final updated = shortRest(
      doc,
      sheet,
      content,
      hitDiceToSpendByDie: toSpend,
      now: DateTime.now(),
    );
    await _saveDoc(ref, updated, content);
  }

  Future<void> _runLongRest(
    BuildContext context,
    WidgetRef ref,
    CharacterDocument doc,
    ComputedSheet sheet,
    ContentIndex content,
  ) async {
    final l10n = AppLocalizations.of(context);
    final updated = longRest(doc, sheet, now: DateTime.now());
    await _saveDoc(ref, updated, content);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.sheetLongRestCompleted)));
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    CharacterDocument doc,
  ) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.charactersDeleteTitle),
        content: Text(l10n.charactersDeleteBody(doc.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(characterRepositoryProvider).delete(doc.id);
      if (context.mounted) {
        context.go('/characters');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final docAsync = ref.watch(characterByIdProvider(characterId));
    final contentAsync = ref.watch(activeContentIndexProvider);
    final unitSystem =
        ref.watch(unitSystemControllerProvider).value ?? UnitSystem.metric;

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
            final sheet = computeSheet(doc, content);
            final summary = buildCharacterSummary(doc, content);
            final colors = Theme.of(context).colorScheme;

            return DefaultTabController(
              length: 5,
              child: Scaffold(
                appBar: AppBar(
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(doc.name, overflow: TextOverflow.ellipsis),
                      Text(
                        summary,
                        style: Theme.of(context).textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  actions: [
                    PopupMenuButton<String>(
                      onSelected: (action) async {
                        if (action == 'duplicate') {
                          final copy = await ref
                              .read(characterRepositoryProvider)
                              .duplicate(doc.id);
                          if (copy != null && context.mounted) {
                            context.pushReplacement(
                              '/characters/${Uri.encodeComponent(copy.id)}',
                            );
                          }
                        } else if (action == 'delete') {
                          await _confirmDelete(context, ref, doc);
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'duplicate',
                          child: Text(l10n.charactersDuplicate),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(l10n.commonDelete),
                        ),
                      ],
                    ),
                  ],
                ),
                body: Column(
                  children: [
                    // HP + Rests + Ability scores + Core StatChips header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                      child: Column(
                        children: [
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${l10n.sheetHpLabel}: '
                                          '${doc.state.hpCurrent} / ${sheet.hpMax.total}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                      ),
                                      if (doc.state.hpTemp > 0)
                                        Chip(
                                          label: Text(
                                            l10n.sheetTempHpLabel(
                                              doc.state.hpTemp,
                                            ),
                                          ),
                                        ),
                                      IconButton(
                                        tooltip: l10n.sheetBreakdownTitle,
                                        onPressed: () => showStatBreakdownSheet(
                                          context,
                                          title: l10n.sheetHpLabel,
                                          breakdown: sheet.hpMax,
                                        ),
                                        icon: const Icon(
                                          Icons.info_outline,
                                          size: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                  LinearProgressIndicator(
                                    value: sheet.hpMax.total == 0
                                        ? 0
                                        : (doc.state.hpCurrent /
                                                  sheet.hpMax.total)
                                              .clamp(0.0, 1.0),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      ActionChip(
                                        avatar: const Icon(
                                          Icons.remove,
                                          size: 16,
                                        ),
                                        label: Text(l10n.sheetDamageAction),
                                        onPressed: () => _promptHpChange(
                                          context,
                                          ref,
                                          doc,
                                          sheet,
                                          content,
                                          isDamage: true,
                                        ),
                                      ),
                                      ActionChip(
                                        avatar: const Icon(Icons.add, size: 16),
                                        label: Text(l10n.sheetHealAction),
                                        onPressed: () => _promptHpChange(
                                          context,
                                          ref,
                                          doc,
                                          sheet,
                                          content,
                                          isDamage: false,
                                        ),
                                      ),
                                      ActionChip(
                                        avatar: const Icon(
                                          Icons.hourglass_bottom,
                                          size: 16,
                                        ),
                                        label: Text(l10n.sheetShortRestAction),
                                        onPressed: () => _runShortRest(
                                          context,
                                          ref,
                                          doc,
                                          sheet,
                                          content,
                                        ),
                                      ),
                                      ActionChip(
                                        avatar: const Icon(
                                          Icons.nights_stay_outlined,
                                          size: 16,
                                        ),
                                        label: Text(l10n.sheetLongRestAction),
                                        onPressed: () => _runLongRest(
                                          context,
                                          ref,
                                          doc,
                                          sheet,
                                          content,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _StatChip(
                                  label: l10n.sheetAcLabel,
                                  value: '${sheet.armorClass.total}',
                                  onTap: () => showStatBreakdownSheet(
                                    context,
                                    title: l10n.sheetAcLabel,
                                    breakdown: sheet.armorClass,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                _StatChip(
                                  label: l10n.sheetInitiativeLabel,
                                  value: sheet.initiative.formatSigned(),
                                  onTap: () => showStatBreakdownSheet(
                                    context,
                                    title: l10n.sheetInitiativeLabel,
                                    breakdown: sheet.initiative,
                                    formattedTotal: sheet.initiative
                                        .formatSigned(),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                _StatChip(
                                  label: l10n.sheetSpeedLabel,
                                  value: formatDistanceFt(
                                    sheet.speedFt.total,
                                    unitSystem,
                                  ),
                                  onTap: () => showStatBreakdownSheet(
                                    context,
                                    title: l10n.sheetSpeedLabel,
                                    breakdown: sheet.speedFt,
                                    formattedTotal: formatDistanceFt(
                                      sheet.speedFt.total,
                                      unitSystem,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                _StatChip(
                                  label: l10n.sheetProficiencyLabel,
                                  value: '+${sheet.proficiencyBonus}',
                                  onTap: () => showStatBreakdownSheet(
                                    context,
                                    title: l10n.sheetProficiencyLabel,
                                    breakdown: StatBreakdown(
                                      total: sheet.proficiencyBonus,
                                      parts: [
                                        BreakdownPart(
                                          label: l10n.charactersLevelBadge(
                                            sheet.totalLevel,
                                          ),
                                          value: sheet.proficiencyBonus,
                                        ),
                                      ],
                                    ),
                                    formattedTotal:
                                        '+${sheet.proficiencyBonus}',
                                  ),
                                ),
                                const SizedBox(width: 6),
                                _StatChip(
                                  label: l10n.sheetPassivePerceptionLabel,
                                  value: '${sheet.passivePerception}',
                                  onTap: () {
                                    final perc =
                                        sheet.skills[Skill.perception]!;
                                    unawaited(
                                      showStatBreakdownSheet(
                                        context,
                                        title: l10n.sheetPassivePerceptionLabel,
                                        breakdown: StatBreakdown(
                                          total: sheet.passivePerception,
                                          parts: [
                                            const BreakdownPart(
                                              label: 'Base',
                                              value: 10,
                                            ),
                                            ...perc.breakdown.parts,
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (final ability in Ability.values)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(10),
                                      onTap: () => showStatBreakdownSheet(
                                        context,
                                        title: ability.ptBr,
                                        breakdown:
                                            sheet.abilityBreakdowns[ability]!,
                                      ),
                                      child: Container(
                                        width: 58,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 6,
                                          horizontal: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: colors.surfaceContainerHigh,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              ability.shortPtBr,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelSmall,
                                            ),
                                            Text(
                                              formatSignedMod(
                                                sheet
                                                    .abilityModifiers[ability]!,
                                              ),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: colors.primary,
                                                  ),
                                            ),
                                            Text(
                                              '${sheet.abilities[ability]}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    TabBar(
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      tabs: [
                        Tab(text: l10n.sheetTabCombat),
                        Tab(text: l10n.sheetTabSkills),
                        Tab(text: l10n.sheetTabSpells),
                        Tab(text: l10n.sheetTabInventory),
                        Tab(text: l10n.sheetTabDetails),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _CombatTab(sheet: sheet),
                          _SkillsTab(sheet: sheet),
                          _SpellsTab(
                            doc: doc,
                            sheet: sheet,
                            content: content,
                            onSave: (next) => _saveDoc(ref, next, content),
                          ),
                          _InventoryTab(
                            doc: doc,
                            sheet: sheet,
                            content: content,
                            unitSystem: unitSystem,
                            onSave: (next) => _saveDoc(ref, next, content),
                          ),
                          _DetailsTab(doc: doc, sheet: sheet),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: colors.outlineVariant),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(label, style: Theme.of(context).textTheme.labelSmall),
            Text(
              value,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class _CombatTab extends StatelessWidget {
  const _CombatTab({required this.sheet});

  final ComputedSheet sheet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l10n.sheetSavingThrowsSection,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final ability in Ability.values)
              ActionChip(
                avatar: Icon(
                  (sheet.savingThrowProficient[ability] ?? false)
                      ? Icons.circle
                      : Icons.circle_outlined,
                  size: 14,
                ),
                label: Text(
                  '${ability.shortPtBr} '
                  '${sheet.savingThrows[ability]!.formatSigned()}',
                ),
                onPressed: () => showStatBreakdownSheet(
                  context,
                  title: ability.ptBr,
                  breakdown: sheet.savingThrows[ability]!,
                  formattedTotal: sheet.savingThrows[ability]!.formatSigned(),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          l10n.sheetAttacksSection,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        for (final atk in sheet.attacks)
          Card(
            child: ListTile(
              title: Text(atk.name),
              subtitle: Text(
                '${atk.damageDice}'
                '${atk.damageBonus >= 0 ? '+${atk.damageBonus}' : '${atk.damageBonus}'} '
                '${atk.damageType.ptBr}',
              ),
              trailing: Text(
                formatSignedMod(atk.toHit),
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        if (sheet.resistances.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            l10n.sheetResistancesSection,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final r in sheet.resistances) Chip(label: Text(r.ptBr)),
            ],
          ),
        ],
        if (sheet.senses.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            l10n.sheetSensesSection,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final s in sheet.senses.entries)
            Text('• ${s.key}: ${s.value} pés'),
        ],
        const SizedBox(height: 16),
        Text(
          l10n.sheetFeaturesSection,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        for (final feat in sheet.activeFeatures)
          Card(
            child: ExpansionTile(
              title: Text(feat.name.resolve().text),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              children: [Text(feat.description.resolve().text)],
            ),
          ),
      ],
    );
  }
}

class _SkillsTab extends StatelessWidget {
  const _SkillsTab({required this.sheet});

  final ComputedSheet sheet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sorted = Skill.values.toList()
      ..sort((a, b) => a.ptBr.compareTo(b.ptBr));

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: sorted.length,
      itemBuilder: (context, index) {
        final skill = sorted[index];
        final cs = sheet.skills[skill]!;
        final icon = switch (cs.level) {
          SkillProficiencyLevel.expertise => Icons.stars,
          SkillProficiencyLevel.proficient => Icons.circle,
          SkillProficiencyLevel.half ||
          SkillProficiencyLevel.halfUp => Icons.contrast,
          SkillProficiencyLevel.none => Icons.circle_outlined,
        };
        return ListTile(
          leading: Icon(icon, size: 18),
          title: Text('${skill.ptBr} (${skill.defaultAbility.shortPtBr})'),
          subtitle: Text('${l10n.sheetSkillPassivePrefix}: ${cs.passive}'),
          trailing: Text(
            cs.breakdown.formatSigned(),
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          onTap: () => showStatBreakdownSheet(
            context,
            title: skill.ptBr,
            breakdown: cs.breakdown,
            formattedTotal: cs.breakdown.formatSigned(),
          ),
        );
      },
    );
  }
}

class _SpellsTab extends StatelessWidget {
  const _SpellsTab({
    required this.doc,
    required this.sheet,
    required this.content,
    required this.onSave,
  });

  final CharacterDocument doc;
  final ComputedSheet sheet;
  final ContentIndex content;
  final Future<void> Function(CharacterDocument) onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    // Collect spells plus any racial cantrip (e.g. High Elf).
    final entries = [...doc.spells];
    for (final c in doc.choices) {
      if (c.origin == 'subrace' && c.key == 'cantrip') {
        for (final spId in c.values) {
          if (!entries.any((e) => e.spellRef == spId)) {
            entries.add(
              CharacterSpellEntry(
                spellRef: spId,
                classRef: 'subrace',
                prepared: true,
                alwaysPrepared: true,
              ),
            );
          }
        }
      }
    }

    if (sheet.spellcastingByClass.isEmpty && entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l10n.sheetNoSpellsYet),
        ),
      );
    }

    final byLevel = <int, List<SpellEntry>>{};
    for (final e in entries) {
      final sp = content.spellById(e.spellRef);
      if (sp == null) continue;
      byLevel.putIfAbsent(sp.level, () => []).add(sp);
    }
    final circles = byLevel.keys.toList()..sort();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final sc in sheet.spellcastingByClass.values)
          Card(
            child: ListTile(
              title: Text('${sc.classNamePtBr} (${sc.ability.shortPtBr})'),
              subtitle: Text(
                '${l10n.sheetSpellDcLabel}: ${sc.spellSaveDc} · '
                '${l10n.sheetSpellAttackLabel}: ${formatSignedMod(sc.spellAttackBonus)}',
              ),
            ),
          ),
        if (sheet.spellSlots.isNotEmpty || sheet.pactSlots > 0) ...[
          const SizedBox(height: 12),
          Text(
            l10n.sheetSpellSlotsSection,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final slotEntry in sheet.spellSlots.entries)
                ActionChip(
                  label: Text(
                    '${l10n.sheetSpellCircleTitle(slotEntry.key)}: '
                    '${slotEntry.value - (doc.state.slotsSpent[slotEntry.key] ?? 0)}'
                    '/${slotEntry.value}',
                  ),
                  onPressed: () {
                    final next = spendSpellSlot(
                      doc,
                      sheet,
                      slotEntry.key,
                      now: DateTime.now(),
                    );
                    if (next != null) unawaited(onSave(next));
                  },
                ),
              if (sheet.pactSlots > 0)
                ActionChip(
                  label: Text(
                    '${l10n.sheetPactSlotsLabel(sheet.pactSlotLevel)}: '
                    '${sheet.pactSlots - doc.state.pactSlotsSpent}/${sheet.pactSlots}',
                  ),
                  onPressed: () {
                    final next = spendSpellSlot(
                      doc,
                      sheet,
                      sheet.pactSlotLevel,
                      preferPact: true,
                      now: DateTime.now(),
                    );
                    if (next != null) unawaited(onSave(next));
                  },
                ),
            ],
          ),
        ],
        for (final circle in circles) ...[
          const SizedBox(height: 14),
          Text(
            circle == 0
                ? l10n.sheetCantripsTitle
                : l10n.sheetSpellCircleTitle(circle),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          for (final spell in byLevel[circle]!)
            Card(
              child: ListTile(
                title: Text(spell.name.resolve().text),
                subtitle: Text(
                  '${spell.school.ptBr} · ${spell.castingTime.formatPtBr()}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(
                  '/compendium/spells/${Uri.encodeComponent(spell.id)}',
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _InventoryTab extends StatelessWidget {
  const _InventoryTab({
    required this.doc,
    required this.sheet,
    required this.content,
    required this.unitSystem,
    required this.onSave,
  });

  final CharacterDocument doc;
  final ComputedSheet sheet;
  final ContentIndex content;
  final UnitSystem unitSystem;
  final Future<void> Function(CharacterDocument) onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final c = doc.currency;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${c.pp} PL · ${c.gp} PO · ${c.ep} PE · ${c.sp} PP · ${c.cp} PC',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.sheetCarryWeightLabel(
                    formatWeightLb(sheet.carriedWeightLb, unitSystem),
                    formatWeightLb(sheet.carryingCapacityLb, unitSystem),
                  ),
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: sheet.carryingCapacityLb <= 0
                      ? 1
                      : (sheet.carriedWeightLb / sheet.carryingCapacityLb)
                            .clamp(0.0, 1.0),
                  color: sheet.isEncumbered ? colors.error : null,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(
                      label: Text(
                        l10n.sheetAttunementLabel(
                          sheet.attunedCount,
                          sheet.attunedLimit,
                        ),
                      ),
                    ),
                    if (sheet.isEncumbered)
                      Chip(
                        backgroundColor: colors.errorContainer,
                        label: Text(l10n.sheetEncumberedLabel),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (doc.inventory.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(child: Text(l10n.sheetNoItemsYet)),
          )
        else
          for (var i = 0; i < doc.inventory.length; i++)
            Builder(
              builder: (context) {
                final entry = doc.inventory[i];
                final item = content.itemById(entry.itemRef);
                final name = item?.name.resolve().text ?? entry.itemRef;
                final titleText = entry.qty > 1 ? '${entry.qty}× $name' : name;
                final isPack = item != null && item.packContents.isNotEmpty;

                if (isPack) {
                  return Card(
                    child: ExpansionTile(
                      leading: const Icon(Icons.backpack_outlined),
                      title: Text(titleText),
                      subtitle: Text(
                        l10n.sheetKitItemsCount(item.packContents.length),
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      children: [
                        for (final grant in item.packContents)
                          Builder(
                            builder: (context) {
                              final subItem = content.itemById(grant.itemRef);
                              final subName =
                                  subItem?.name.resolve().text ??
                                  grant.itemRef.split(':').last;
                              return ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                title: Text('${grant.qty}× $subName'),
                                subtitle: subItem?.weightLb != null
                                    ? Text(
                                        formatWeightLb(
                                          subItem!.weightLb! * grant.qty,
                                          unitSystem,
                                        ),
                                      )
                                    : null,
                                trailing: const Icon(
                                  Icons.chevron_right,
                                  size: 18,
                                ),
                                onTap: () => context.push(
                                  '/compendium/items/${Uri.encodeComponent(grant.itemRef)}',
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  );
                }

                return Card(
                  child: ListTile(
                    title: Text(titleText),
                    subtitle: Text(item?.category.ptBr ?? ''),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (item?.requiresAttunement ?? false)
                          FilterChip(
                            label: Text(l10n.sheetAttunedLabel),
                            selected: entry.attuned,
                            onSelected: (v) {
                              final nextList = List<InventoryItemEntry>.from(
                                doc.inventory,
                              );
                              nextList[i] = entry.copyWith(attuned: v);
                              unawaited(
                                onSave(
                                  doc.copyWith(
                                    inventory: nextList,
                                    updatedAt: DateTime.now(),
                                  ),
                                ),
                              );
                            },
                          ),
                        const SizedBox(width: 4),
                        FilterChip(
                          label: Text(l10n.sheetEquippedLabel),
                          selected: entry.equipped,
                          onSelected: (v) {
                            final nextList = List<InventoryItemEntry>.from(
                              doc.inventory,
                            );
                            nextList[i] = entry.copyWith(equipped: v);
                            unawaited(
                              onSave(
                                doc.copyWith(
                                  inventory: nextList,
                                  updatedAt: DateTime.now(),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      ],
    );
  }
}

class _DetailsTab extends StatelessWidget {
  const _DetailsTab({required this.doc, required this.sheet});

  final CharacterDocument doc;
  final ComputedSheet sheet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final d = doc.details;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (d.alignment != null) ...[
          Text(
            '${l10n.builderAlignmentLabel}: ${d.alignment!.ptBr}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 12),
        ],
        if (sheet.languages.isNotEmpty) ...[
          Text(
            l10n.sheetLanguagesSection,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(sheet.languages.join(', ')),
          const SizedBox(height: 12),
        ],
        if (sheet.proficiencies.isNotEmpty) ...[
          Text(
            l10n.sheetProficienciesSection,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(sheet.proficiencies.join(', ')),
          const SizedBox(height: 12),
        ],
        if (d.personalityTraits.isNotEmpty)
          _DetailBlock(
            title: l10n.builderPersonalityLabel,
            body: d.personalityTraits,
          ),
        if (d.ideals.isNotEmpty)
          _DetailBlock(title: l10n.builderIdealsLabel, body: d.ideals),
        if (d.bonds.isNotEmpty)
          _DetailBlock(title: l10n.builderBondsLabel, body: d.bonds),
        if (d.flaws.isNotEmpty)
          _DetailBlock(title: l10n.builderFlawsLabel, body: d.flaws),
        if (d.backstory.isNotEmpty)
          _DetailBlock(title: l10n.builderBackstoryLabel, body: d.backstory),
      ],
    );
  }
}

class _DetailBlock extends StatelessWidget {
  const _DetailBlock({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(body),
            ],
          ),
        ),
      ),
    );
  }
}

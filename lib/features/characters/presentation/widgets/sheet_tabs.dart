import 'dart:async';
import 'dart:convert';

import 'package:brom/features/characters/presentation/widgets/builder_steps.dart';
import 'package:brom/features/characters/presentation/widgets/dice_roller_sheet.dart';
import 'package:brom/features/characters/presentation/widgets/stat_breakdown_sheet.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:content_model/content_model.dart' hide Alignment;
import 'package:dnd_rules/dnd_rules.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

class CombatTab extends StatelessWidget {
  const CombatTab({
    super.key,
    required this.doc,
    required this.sheet,
    required this.onSave,
  });

  final CharacterDocument doc;
  final ComputedSheet sheet;
  final Future<void> Function(CharacterDocument) onSave;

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
                onPressed: () => showDiceRollSheet(
                  context,
                  title: '${l10n.sheetSavingThrowsSection}: ${ability.ptBr}',
                  modifier: sheet.savingThrows[ability]!.total,
                  breakdown: sheet.savingThrows[ability]!,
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
              onTap: () => showDiceRollSheet(
                context,
                title: atk.name,
                modifier: atk.toHit,
                damageDice: atk.damageDice,
                damageBonus: atk.damageBonus,
                damageType: atk.damageType,
              ),
            ),
          ),
        if (sheet.resources.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            l10n.sheetResourcesSection,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final res in sheet.resources)
            Builder(
              builder: (context) {
                final spent = doc.state.resourcesSpent[res.id] ?? 0;
                final remaining = (res.maxUses - spent).clamp(0, res.maxUses);
                return Card(
                  child: ListTile(
                    title: Text(res.namePtBr),
                    subtitle: Text('$remaining / ${res.maxUses}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: remaining > 0
                              ? () => unawaited(
                                  onSave(
                                    spendResource(
                                      doc,
                                      res.id,
                                      res.maxUses,
                                      now: DateTime.now(),
                                    ),
                                  ),
                                )
                              : null,
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        IconButton(
                          onPressed: spent > 0
                              ? () => unawaited(
                                  onSave(
                                    restoreResource(
                                      doc,
                                      res.id,
                                      now: DateTime.now(),
                                    ),
                                  ),
                                )
                              : null,
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
        const SizedBox(height: 16),
        Text(
          l10n.sheetConditionsSection,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(l10n.sheetExhaustionLabel(doc.state.exhaustion)),
            ),
            IconButton(
              onPressed: doc.state.exhaustion > 0
                  ? () => unawaited(
                      onSave(
                        setExhaustion(
                          doc,
                          doc.state.exhaustion - 1,
                          now: DateTime.now(),
                        ),
                      ),
                    )
                  : null,
              icon: const Icon(Icons.remove),
            ),
            IconButton(
              onPressed: doc.state.exhaustion < 6
                  ? () => unawaited(
                      onSave(
                        setExhaustion(
                          doc,
                          doc.state.exhaustion + 1,
                          now: DateTime.now(),
                        ),
                      ),
                    )
                  : null,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final cond in Condition.values)
              if (cond != Condition.exhaustion)
                FilterChip(
                  label: Text(cond.ptBr),
                  selected: doc.state.conditions.contains(cond),
                  onSelected: (_) => unawaited(
                    onSave(toggleCondition(doc, cond, now: DateTime.now())),
                  ),
                ),
          ],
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

class SkillsTab extends StatelessWidget {
  const SkillsTab({super.key, required this.sheet});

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
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                cs.breakdown.formatSigned(),
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              IconButton(
                tooltip: l10n.sheetBreakdownTitle,
                onPressed: () => showStatBreakdownSheet(
                  context,
                  title: skill.ptBr,
                  breakdown: cs.breakdown,
                  formattedTotal: cs.breakdown.formatSigned(),
                ),
                icon: const Icon(Icons.info_outline, size: 18),
              ),
            ],
          ),
          onTap: () => showDiceRollSheet(
            context,
            title: skill.ptBr,
            modifier: cs.bonus,
            breakdown: cs.breakdown,
          ),
        );
      },
    );
  }
}

class SpellsTab extends StatelessWidget {
  const SpellsTab({
    super.key,
    required this.doc,
    required this.sheet,
    required this.content,
    required this.onSave,
  });

  final CharacterDocument doc;
  final ComputedSheet sheet;
  final ContentIndex content;
  final Future<void> Function(CharacterDocument) onSave;

  Future<void> _openLinkSpellSheet(BuildContext context) async {
    final castingClasses = sheet.spellcastingByClass.keys
        .map((id) => content.classById(id))
        .whereType<ClassEntry>()
        .toList();
    if (castingClasses.isEmpty && !doc.freeMode) return;
    final availableClasses = castingClasses.isNotEmpty
        ? castingClasses
        : (content.classes.values
              .where((c) => c.spellcasting != null)
              .toList());
    if (availableClasses.isEmpty) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (modalContext) {
        var selectedClass = availableClasses.first;
        var query = '';
        var currentDoc = doc;

        return StatefulBuilder(
          builder: (context, setModalState) {
            final l10n = AppLocalizations.of(context);
            final eligible = eligibleSpellsForClass(
              doc: currentDoc,
              forClass: selectedClass,
              content: content,
              ignoreRules: currentDoc.freeMode,
            );
            final norm = normalizeForSearch(query);
            final filtered = norm.isEmpty
                ? eligible
                : eligible
                      .where(
                        (s) =>
                            normalizeForSearch(s.name.resolve().text)
                                .contains(norm) ||
                            normalizeForSearch(s.name.en ?? '').contains(norm),
                      )
                      .toList();

            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.78,
              maxChildSize: 0.95,
              builder: (context, scrollCtrl) => Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.sheetLinkSpellTitle(
                            selectedClass.name.resolve().text,
                          ),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        if (availableClasses.length > 1) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final cls in availableClasses)
                                ChoiceChip(
                                  label: Text(cls.name.resolve().text),
                                  selected: cls.id == selectedClass.id,
                                  onSelected: (_) => setModalState(() {
                                    selectedClass = cls;
                                  }),
                                ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 8),
                        TextField(
                          onChanged: (v) => setModalState(() => query = v),
                          decoration: InputDecoration(
                            hintText: l10n.builderSpellsSearchHint,
                            prefixIcon: const Icon(Icons.search),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollCtrl,
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final sp = filtered[index];
                        final isLinked = currentDoc.spells.any(
                          (e) =>
                              e.spellRef == sp.id &&
                              e.classRef == selectedClass.id,
                        );
                        final isAlways = currentDoc.spells.any(
                          (e) =>
                              e.spellRef == sp.id &&
                              e.classRef == selectedClass.id &&
                              e.alwaysPrepared,
                        );
                        return CheckboxListTile(
                          value: isLinked,
                          enabled: !isAlways,
                          title: Text(sp.name.resolve().text),
                          subtitle: Text(
                            sp.level == 0
                                ? l10n.spellCantrip
                                : l10n.spellCircleLabel(sp.level),
                          ),
                          onChanged: (_) async {
                            final now = DateTime.now();
                            final next = isLinked
                                ? unlinkSpellFromCharacter(
                                    currentDoc,
                                    sp.id,
                                    selectedClass.id,
                                    now: now,
                                  )
                                : linkSpellToCharacter(
                                    currentDoc,
                                    sp,
                                    selectedClass,
                                    now: now,
                                  );
                            setModalState(() => currentDoc = next);
                            await onSave(next);
                          },
                        );
                      },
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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

    final byLevel = <int, List<CharacterSpellEntry>>{};
    final unresolved = <CharacterSpellEntry>[];
    for (final e in entries) {
      final sp = content.spellById(e.spellRef);
      if (sp == null) {
        unresolved.add(e);
        continue;
      }
      byLevel.putIfAbsent(sp.level, () => []).add(e);
    }
    final circles = byLevel.keys.toList()..sort();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (sheet.spellcastingByClass.isNotEmpty || doc.freeMode)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.tonalIcon(
                onPressed: () => _openLinkSpellSheet(context),
                icon: const Icon(Icons.add),
                label: Text(l10n.sheetLinkSpellAction),
              ),
            ),
          ),
        for (final sc in sheet.spellcastingByClass.values)
          Builder(
            builder: (context) {
              final prepUsed = doc.spells.where((s) {
                if (s.classRef != sc.classId ||
                    !s.prepared ||
                    s.alwaysPrepared) {
                  return false;
                }
                final sp = content.spellById(s.spellRef);
                return sp != null && sp.level > 0;
              }).length;
              return Card(
                child: ListTile(
                  title: Text('${sc.classNamePtBr} (${sc.ability.shortPtBr})'),
                  subtitle: Text(
                    '${l10n.sheetSpellDcLabel}: ${sc.spellSaveDc} · '
                    '${l10n.sheetSpellAttackLabel}: ${formatSignedMod(sc.spellAttackBonus)}'
                    '${sc.preparedLimit != null ? ' · ${l10n.sheetPreparedCounter(prepUsed, sc.preparedLimit!)}' : ''}',
                  ),
                ),
              );
            },
          ),
        if (sheet.spellSlots.isNotEmpty || sheet.pactSlots > 0) ...[
          const SizedBox(height: 12),
          Text(
            l10n.sheetSpellSlotsSection,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final slotEntry in sheet.spellSlots.entries)
            Builder(
              builder: (context) {
                final spent = doc.state.slotsSpent[slotEntry.key] ?? 0;
                final remaining = slotEntry.value - spent;
                return Card(
                  child: ListTile(
                    title: Text(l10n.sheetSpellCircleTitle(slotEntry.key)),
                    subtitle: Text('$remaining / ${slotEntry.value}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: remaining > 0
                              ? () {
                                  final next = spendSpellSlot(
                                    doc,
                                    sheet,
                                    slotEntry.key,
                                    now: DateTime.now(),
                                  );
                                  if (next != null) unawaited(onSave(next));
                                }
                              : null,
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        IconButton(
                          onPressed: spent > 0
                              ? () => unawaited(
                                  onSave(
                                    restoreSpellSlot(
                                      doc,
                                      slotEntry.key,
                                      now: DateTime.now(),
                                    ),
                                  ),
                                )
                              : null,
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          if (sheet.pactSlots > 0)
            Card(
              child: ListTile(
                title: Text(l10n.sheetPactSlotsLabel(sheet.pactSlotLevel)),
                subtitle: Text(
                  '${sheet.pactSlots - doc.state.pactSlotsSpent} / ${sheet.pactSlots}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: doc.state.pactSlotsSpent < sheet.pactSlots
                          ? () {
                              final next = spendSpellSlot(
                                doc,
                                sheet,
                                sheet.pactSlotLevel,
                                preferPact: true,
                                now: DateTime.now(),
                              );
                              if (next != null) unawaited(onSave(next));
                            }
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    IconButton(
                      onPressed: doc.state.pactSlotsSpent > 0
                          ? () => unawaited(
                              onSave(
                                restoreSpellSlot(
                                  doc,
                                  sheet.pactSlotLevel,
                                  isPact: true,
                                  now: DateTime.now(),
                                ),
                              ),
                            )
                          : null,
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ),
            ),
        ],
        if (circles.isEmpty && unresolved.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(child: Text(l10n.sheetNoSpellsYet)),
          )
        else ...[
          for (final circle in circles) ...[
            const SizedBox(height: 14),
            Text(
              circle == 0
                  ? l10n.sheetCantripsTitle
                  : l10n.sheetSpellCircleTitle(circle),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            for (final charSpell in byLevel[circle]!)
              Builder(
                builder: (context) {
                  final spell = content.spellById(charSpell.spellRef)!;
                  final sc = sheet.spellcastingByClass[charSpell.classRef];
                  final canTogglePrep =
                      circle > 0 &&
                      !charSpell.alwaysPrepared &&
                      sc != null &&
                      (sc.isPrepared || sc.isSpellbook);
                  final tags = <String>[
                    spell.school.ptBr,
                    if (sc != null) sc.classNamePtBr,
                    if (charSpell.inSpellbook) l10n.sheetSpellInSpellbookLabel,
                    if (charSpell.alwaysPrepared) l10n.builderAlwaysPreparedTag,
                  ];
                  return Card(
                    child: ListTile(
                      leading: canTogglePrep
                          ? Checkbox(
                              value: charSpell.prepared,
                              onChanged: (_) => unawaited(
                                onSave(
                                  toggleSpellPrepared(
                                    doc,
                                    charSpell.spellRef,
                                    charSpell.classRef,
                                    now: DateTime.now(),
                                  ),
                                ),
                              ),
                            )
                          : null,
                      title: Text(spell.name.resolve().text),
                      subtitle: Text(tags.join(' · ')),
                      trailing:
                          !charSpell.alwaysPrepared &&
                              charSpell.classRef != 'subrace'
                          ? IconButton(
                              tooltip: l10n.commonDelete,
                              onPressed: () => unawaited(
                                onSave(
                                  unlinkSpellFromCharacter(
                                    doc,
                                    charSpell.spellRef,
                                    charSpell.classRef,
                                    now: DateTime.now(),
                                  ),
                                ),
                              ),
                              icon: const Icon(Icons.close, size: 18),
                            )
                          : const Icon(Icons.chevron_right),
                      onTap: () => context.push(
                        '/compendium/spells/${Uri.encodeComponent(spell.id)}',
                      ),
                    ),
                  );
                },
              ),
          ],
          if (unresolved.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              l10n.exportMissingContentBadge,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            for (final missing in unresolved)
              Card(
                child: ListTile(
                  title: Text(missing.spellRef),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Chip(
                        label: Text(l10n.exportMissingContentBadge),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ),
                  trailing: IconButton(
                    tooltip: l10n.commonDelete,
                    onPressed: () => unawaited(
                      onSave(
                        unlinkSpellFromCharacter(
                          doc,
                          missing.spellRef,
                          missing.classRef,
                          now: DateTime.now(),
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.close, size: 18),
                  ),
                ),
              ),
          ],
        ],
      ],
    );
  }
}

class InventoryTab extends StatelessWidget {
  const InventoryTab({
    super.key,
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

  Future<void> _openAddItemSheet(BuildContext context) async {
    final sortedItems = content.items.values.toList()
      ..sort((a, b) => a.name.resolve().text.compareTo(b.name.resolve().text));
    var query = '';
    var qty = 1;
    final noteCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (modalContext) => StatefulBuilder(
        builder: (context, setModalState) {
          final l10n = AppLocalizations.of(context);
          final norm = normalizeForSearch(query);
          final filtered = norm.isEmpty
              ? sortedItems
              : sortedItems
                    .where(
                      (i) =>
                          normalizeForSearch(i.name.resolve().text)
                              .contains(norm) ||
                          normalizeForSearch(i.name.en ?? '').contains(norm),
                    )
                    .toList();

          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.78,
            maxChildSize: 0.95,
            builder: (context, scrollCtrl) => Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.sheetAddItemTitle,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              onChanged: (v) => setModalState(() => query = v),
                              decoration: InputDecoration(
                                hintText: l10n.compendiumSearchItemsHint,
                                prefixIcon: const Icon(Icons.search),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: qty > 1
                                ? () => setModalState(() => qty--)
                                : null,
                            icon: const Icon(Icons.remove),
                          ),
                          Text('$qty'),
                          IconButton(
                            onPressed: () => setModalState(() => qty++),
                            icon: const Icon(Icons.add),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: noteCtrl,
                        decoration: InputDecoration(
                          hintText: l10n.sheetItemNotesHint,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: scrollCtrl,
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return ListTile(
                        title: Text(item.name.resolve().text),
                        subtitle: Text(item.category.ptBr),
                        trailing: const Icon(Icons.add_circle_outline),
                        onTap: () async {
                          final updated = addItemToInventory(
                            doc,
                            item.id,
                            entryId: const Uuid().v4(),
                            qty: qty,
                            notes: noteCtrl.text,
                            now: DateTime.now(),
                          );
                          await onSave(updated);
                          if (modalContext.mounted) {
                            Navigator.of(modalContext).pop();
                          }
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
    noteCtrl.dispose();
  }

  Future<void> _editCurrency(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final c = doc.currency;
    final ppCtrl = TextEditingController(text: '${c.pp}');
    final gpCtrl = TextEditingController(text: '${c.gp}');
    final epCtrl = TextEditingController(text: '${c.ep}');
    final spCtrl = TextEditingController(text: '${c.sp}');
    final cpCtrl = TextEditingController(text: '${c.cp}');

    Currency readCtrls() => Currency(
      pp: int.tryParse(ppCtrl.text.trim()) ?? 0,
      gp: int.tryParse(gpCtrl.text.trim()) ?? 0,
      ep: int.tryParse(epCtrl.text.trim()) ?? 0,
      sp: int.tryParse(spCtrl.text.trim()) ?? 0,
      cp: int.tryParse(cpCtrl.text.trim()) ?? 0,
    );

    final result = await showDialog<Currency>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.sheetEditCurrencyTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ppCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'PL (Platina)'),
              ),
              TextField(
                controller: gpCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'PO (Ouro)'),
              ),
              TextField(
                controller: epCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'PE (Electro)'),
              ),
              TextField(
                controller: spCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'PP (Prata)'),
              ),
              TextField(
                controller: cpCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'PC (Cobre)'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  final consolidated = consolidateCurrency(readCtrls());
                  ppCtrl.text = '${consolidated.pp}';
                  gpCtrl.text = '${consolidated.gp}';
                  epCtrl.text = '${consolidated.ep}';
                  spCtrl.text = '${consolidated.sp}';
                  cpCtrl.text = '${consolidated.cp}';
                },
                child: Text(l10n.sheetConsolidateCoinsAction),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(readCtrls()),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    ppCtrl.dispose();
    gpCtrl.dispose();
    epCtrl.dispose();
    spCtrl.dispose();
    cpCtrl.dispose();

    if (result != null) {
      await onSave(doc.copyWith(currency: result, updatedAt: DateTime.now()));
    }
  }

  Future<void> _editItemNote(
    BuildContext context,
    InventoryItemEntry entry,
  ) async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController(text: entry.notes);
    final nextNote = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.sheetEditItemNoteTitle),
        content: TextField(
          controller: ctrl,
          maxLines: 2,
          decoration: InputDecoration(hintText: l10n.sheetItemNotesHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(ctrl.text.trim()),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (nextNote != null) {
      await onSave(
        updateInventoryEntry(
          doc,
          entry.id,
          notes: nextNote,
          now: DateTime.now(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final c = doc.currency;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _editCurrency(context),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${c.pp} PL · ${c.gp} PO · ${c.ep} PE · ${c.sp} PP · ${c.cp} PC',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      const Icon(Icons.edit_outlined, size: 18),
                    ],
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
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.tonalIcon(
            onPressed: () => _openAddItemSheet(context),
            icon: const Icon(Icons.add),
            label: Text(l10n.sheetAddItemAction),
          ),
        ),
        const SizedBox(height: 10),
        if (doc.inventory.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(child: Text(l10n.sheetNoItemsYet)),
          )
        else
          for (final entry in doc.inventory)
            Builder(
              builder: (context) {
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
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () => unawaited(
                              onSave(
                                removeInventoryEntry(
                                  doc,
                                  entry.id,
                                  now: DateTime.now(),
                                ),
                              ),
                            ),
                            icon: const Icon(Icons.delete_outline, size: 18),
                            label: Text(l10n.commonDelete),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: item != null
                                    ? () => context.push(
                                        '/compendium/items/${Uri.encodeComponent(item.id)}',
                                      )
                                    : null,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      titleText,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                    Text(
                                      [
                                        if (item != null) item.category.ptBr,
                                        if (entry.notes.isNotEmpty) entry.notes,
                                      ].join(' · '),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: entry.qty > 1
                                  ? () => unawaited(
                                      onSave(
                                        updateInventoryEntry(
                                          doc,
                                          entry.id,
                                          qty: entry.qty - 1,
                                          now: DateTime.now(),
                                        ),
                                      ),
                                    )
                                  : null,
                              icon: const Icon(Icons.remove, size: 18),
                            ),
                            IconButton(
                              onPressed: () => unawaited(
                                onSave(
                                  updateInventoryEntry(
                                    doc,
                                    entry.id,
                                    qty: entry.qty + 1,
                                    now: DateTime.now(),
                                  ),
                                ),
                              ),
                              icon: const Icon(Icons.add, size: 18),
                            ),
                            IconButton(
                              onPressed: () => _editItemNote(context, entry),
                              icon: const Icon(
                                Icons.note_alt_outlined,
                                size: 18,
                              ),
                            ),
                            IconButton(
                              onPressed: () => unawaited(
                                onSave(
                                  removeInventoryEntry(
                                    doc,
                                    entry.id,
                                    now: DateTime.now(),
                                  ),
                                ),
                              ),
                              icon: const Icon(Icons.delete_outline, size: 18),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 6,
                          children: [
                            if (item == null)
                              Chip(
                                label: Text(l10n.exportMissingContentBadge),
                                visualDensity: VisualDensity.compact,
                              ),
                            if (item?.requiresAttunement ?? false)
                              FilterChip(
                                label: Text(l10n.sheetAttunedLabel),
                                selected: entry.attuned,
                                onSelected: (v) {
                                  if (v &&
                                      !doc.freeMode &&
                                      sheet.attunedCount >=
                                          sheet.attunedLimit) {
                                    ScaffoldMessenger.of(context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            l10n.sheetAttunementLimitSnackbar,
                                          ),
                                        ),
                                      );
                                    return;
                                  }
                                  unawaited(
                                    onSave(
                                      updateInventoryEntry(
                                        doc,
                                        entry.id,
                                        attuned: v,
                                        now: DateTime.now(),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            FilterChip(
                              label: Text(l10n.sheetEquippedLabel),
                              selected: entry.equipped,
                              onSelected: (v) => unawaited(
                                onSave(
                                  updateInventoryEntry(
                                    doc,
                                    entry.id,
                                    equipped: v,
                                    now: DateTime.now(),
                                  ),
                                ),
                              ),
                            ),
                          ],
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

class DetailsTab extends StatefulWidget {
  const DetailsTab({
    super.key,
    required this.doc,
    required this.sheet,
    required this.onSave,
  });

  final CharacterDocument doc;
  final ComputedSheet sheet;
  final Future<void> Function(CharacterDocument) onSave;

  @override
  State<DetailsTab> createState() => _DetailsTabState();
}

class _DetailsTabState extends State<DetailsTab> {
  late final TextEditingController _notesCtrl;

  @override
  void initState() {
    super.initState();
    _notesCtrl = TextEditingController(text: widget.doc.notes);
  }

  @override
  void didUpdateWidget(covariant DetailsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.doc.notes != widget.doc.notes &&
        _notesCtrl.text != widget.doc.notes) {
      _notesCtrl.text = widget.doc.notes;
    }
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPortrait() async {
    final picked = await FilePicker.pickFile(type: FileType.image);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    final b64 = base64Encode(bytes);
    await widget.onSave(
      widget.doc.copyWith(
        details: widget.doc.details.copyWith(portraitBase64: b64),
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final d = widget.doc.details;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _pickPortrait,
              icon: const Icon(Icons.portrait_outlined),
              label: Text(l10n.sheetPortraitAction),
            ),
            if (d.portraitBase64 != null)
              TextButton.icon(
                onPressed: () => unawaited(
                  widget.onSave(
                    widget.doc.copyWith(
                      details: d.copyWith(portraitBase64: null),
                      updatedAt: DateTime.now(),
                    ),
                  ),
                ),
                icon: const Icon(Icons.close),
                label: Text(l10n.sheetPortraitClearAction),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          l10n.sheetNotesSection,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _notesCtrl,
          maxLines: 4,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.tonal(
            onPressed: () async {
              await widget.onSave(
                widget.doc.copyWith(
                  notes: _notesCtrl.text.trim(),
                  updatedAt: DateTime.now(),
                ),
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.sheetNotesSavedSnackbar)),
                );
              }
            },
            child: Text(l10n.commonSave),
          ),
        ),
        const SizedBox(height: 16),
        if (d.alignment != null) ...[
          Text(
            '${l10n.builderAlignmentLabel}: ${d.alignment!.ptBr}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 12),
        ],
        if (widget.sheet.languages.isNotEmpty) ...[
          Text(
            l10n.sheetLanguagesSection,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(widget.sheet.languages.join(', ')),
          const SizedBox(height: 12),
        ],
        if (widget.sheet.proficiencies.isNotEmpty) ...[
          Text(
            l10n.sheetProficienciesSection,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(widget.sheet.proficiencies.join(', ')),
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

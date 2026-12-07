import 'dart:async';

import 'package:brom/app/providers.dart';
import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/features/characters/presentation/widgets/builder_steps.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:content_model/content_model.dart' hide Alignment;
import 'package:dnd_rules/dnd_rules.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

/// Read-only sheet viewer for another player's character snapshot inside a campaign (`RF-CAM-003`).
class ReferenceCharacterScreen extends ConsumerWidget {
  const ReferenceCharacterScreen({
    super.key,
    required this.campaignId,
    required this.characterId,
  });

  final String campaignId;
  final String characterId;

  Future<void> _saveEditableCopy(
    BuildContext context,
    WidgetRef ref,
    CharacterDocument snapshot,
    ContentIndex content,
  ) async {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final copy = snapshot.copyWith(
      id: const Uuid().v4(),
      name: '${snapshot.name} (Cópia)',
      createdAt: now,
      updatedAt: now,
    );
    await ref
        .read(characterRepositoryProvider)
        .save(copy, summary: buildCharacterSummary(copy, content));
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.campaignRefCopySaved)));
      unawaited(context.push('/characters/${Uri.encodeComponent(copy.id)}'));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final campAsync = ref.watch(campaignByIdProvider(campaignId));
    final contentAsync = ref.watch(activeContentIndexProvider);
    final unitSystem =
        ref.watch(unitSystemControllerProvider).value ?? UnitSystem.metric;

    return campAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, _) =>
          Scaffold(body: Center(child: Text(l10n.commonErrorLoading))),
      data: (campaign) {
        final snapshot = campaign?.referenceCharacters
            .where((c) => c.id == characterId)
            .firstOrNull;
        if (snapshot == null) {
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
            final sheet = computeSheet(snapshot, content);
            final summary = buildCharacterSummary(snapshot, content);
            final colors = Theme.of(context).colorScheme;

            return DefaultTabController(
              length: 4,
              child: Scaffold(
                appBar: AppBar(
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(snapshot.name, overflow: TextOverflow.ellipsis),
                      Text(
                        summary,
                        style: Theme.of(context).textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  actions: [
                    IconButton(
                      tooltip: l10n.campaignRefSaveCopyAction,
                      onPressed: () =>
                          _saveEditableCopy(context, ref, snapshot, content),
                      icon: const Icon(Icons.copy_all_outlined),
                    ),
                  ],
                  bottom: TabBar(
                    isScrollable: true,
                    tabs: [
                      Tab(text: l10n.sheetTabCombat),
                      Tab(text: l10n.sheetTabSkills),
                      Tab(text: l10n.sheetTabSpells),
                      Tab(text: l10n.sheetTabInventory),
                    ],
                  ),
                ),
                body: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      color: colors.secondaryContainer,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.visibility_outlined,
                            size: 18,
                            color: colors.onSecondaryContainer,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.campaignRefReadOnlyBanner,
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    color: colors.onSecondaryContainer,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _ReadOnlyCombatTab(
                            doc: snapshot,
                            sheet: sheet,
                            unitSystem: unitSystem,
                          ),
                          _ReadOnlySkillsTab(sheet: sheet),
                          _ReadOnlySpellsTab(
                            doc: snapshot,
                            sheet: sheet,
                            content: content,
                          ),
                          _ReadOnlyInventoryTab(
                            doc: snapshot,
                            sheet: sheet,
                            content: content,
                            unitSystem: unitSystem,
                          ),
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

class _ReadOnlyCombatTab extends StatelessWidget {
  const _ReadOnlyCombatTab({
    required this.doc,
    required this.sheet,
    required this.unitSystem,
  });

  final CharacterDocument doc;
  final ComputedSheet sheet;
  final UnitSystem unitSystem;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(
              label: Text(
                '${l10n.sheetHpLabel}: ${doc.state.hpCurrent}/${sheet.hpMax.total}',
              ),
            ),
            Chip(
              label: Text('${l10n.sheetAcLabel}: ${sheet.armorClass.total}'),
            ),
            Chip(
              label: Text(
                '${l10n.sheetInitiativeLabel}: ${formatSignedMod(sheet.initiative.total)}',
              ),
            ),
            Chip(
              label: Text(
                '${l10n.sheetSpeedLabel}: ${formatDistanceFt(sheet.speedFt.total, unitSystem)}',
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
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final ab in Ability.values)
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: Column(
                    children: [
                      Text(ab.shortPtBr),
                      Text(
                        formatSignedMod(sheet.abilityModifiers[ab] ?? 0),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text('${sheet.abilities[ab] ?? 10}'),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          l10n.sheetAttacksSection,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        for (final atk in sheet.attacks)
          Card(
            child: ListTile(
              title: Text(atk.name),
              subtitle: Text(
                '${atk.damageDice}${atk.damageBonus == 0 ? '' : formatSignedMod(atk.damageBonus)} '
                '${atk.damageType.ptBr.toLowerCase()}',
              ),
              trailing: Text(formatSignedMod(atk.toHit)),
            ),
          ),
        const SizedBox(height: 12),
        Text(
          l10n.sheetFeaturesSection,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        for (final f in sheet.activeFeatures)
          Card(child: ListTile(title: Text(f.name.resolve().text))),
      ],
    );
  }
}

class _ReadOnlySkillsTab extends StatelessWidget {
  const _ReadOnlySkillsTab({required this.sheet});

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
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final ab in Ability.values)
              Chip(
                label: Text(
                  '${ab.shortPtBr} ${formatSignedMod(sheet.savingThrows[ab]?.total ?? 0)}',
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          l10n.sheetTabSkills,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        for (final skill in Skill.values)
          if (sheet.skills[skill] != null)
            Card(
              child: ListTile(
                dense: true,
                title: Text(
                  '${skill.ptBr} (${sheet.skills[skill]!.ability.shortPtBr})',
                ),
                trailing: Text(formatSignedMod(sheet.skills[skill]!.bonus)),
              ),
            ),
      ],
    );
  }
}

class _ReadOnlySpellsTab extends StatelessWidget {
  const _ReadOnlySpellsTab({
    required this.doc,
    required this.sheet,
    required this.content,
  });

  final CharacterDocument doc;
  final ComputedSheet sheet;
  final ContentIndex content;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (doc.spells.isEmpty && sheet.spellcastingByClass.isEmpty) {
      return Center(child: Text(l10n.sheetNoSpellsYet));
    }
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
        for (final entry in doc.spells)
          Builder(
            builder: (context) {
              final sp = content.spellById(entry.spellRef);
              return Card(
                child: ListTile(
                  title: Text(sp?.name.resolve().text ?? entry.spellRef),
                  subtitle: Text(
                    sp != null
                        ? (sp.level == 0
                              ? l10n.sheetCantripsTitle
                              : l10n.sheetSpellCircleTitle(sp.level))
                        : l10n.exportMissingContentBadge,
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _ReadOnlyInventoryTab extends StatelessWidget {
  const _ReadOnlyInventoryTab({
    required this.doc,
    required this.sheet,
    required this.content,
    required this.unitSystem,
  });

  final CharacterDocument doc;
  final ComputedSheet sheet;
  final ContentIndex content;
  final UnitSystem unitSystem;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = doc.currency;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            title: Text(
              l10n.sheetCarryWeightLabel(
                formatWeightLb(sheet.carriedWeightLb, unitSystem),
                formatWeightLb(sheet.carryingCapacityLb, unitSystem),
              ),
            ),
            subtitle: Text(
              '${c.pp} PL · ${c.gp} PO · ${c.ep} PE · ${c.sp} PP · ${c.cp} PC',
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (doc.inventory.isEmpty)
          Center(child: Text(l10n.sheetNoItemsYet))
        else
          for (final entry in doc.inventory)
            Builder(
              builder: (context) {
                final item = content.itemById(entry.itemRef);
                return Card(
                  child: ListTile(
                    title: Text(
                      '${entry.qty > 1 ? '${entry.qty}× ' : ''}'
                      '${item?.name.resolve().text ?? entry.itemRef}',
                    ),
                    subtitle: item == null
                        ? Text(l10n.exportMissingContentBadge)
                        : (entry.notes.isNotEmpty ? Text(entry.notes) : null),
                  ),
                );
              },
            ),
      ],
    );
  }
}

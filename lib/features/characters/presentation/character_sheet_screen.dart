import 'dart:async';
import 'dart:convert';

import 'package:brom/app/providers.dart';
import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/features/characters/presentation/widgets/builder_steps.dart';
import 'package:brom/features/characters/presentation/widgets/dice_roller_sheet.dart';
import 'package:brom/features/characters/presentation/widgets/sheet_tabs.dart';
import 'package:brom/features/characters/presentation/widgets/stat_breakdown_sheet.dart';
import 'package:brom/features/export/presentation/character_export_sheet.dart';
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
    required String mode, // 'damage', 'heal', 'temp'
  }) async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController();
    final title = switch (mode) {
      'damage' => l10n.sheetDamageAction,
      'temp' => l10n.sheetTempHpAction,
      _ => l10n.sheetHealAction,
    };
    final amount = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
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
    final updated = switch (mode) {
      'damage' => applyDamage(doc, amount, sheet, now: now).document,
      'temp' => addTempHp(doc, amount, now: now),
      _ => applyHealing(doc, amount, sheet, now: now),
    };
    await _saveDoc(ref, updated, content);
  }

  Future<void> _promptAddXp(
    BuildContext context,
    WidgetRef ref,
    CharacterDocument doc,
    ContentIndex content,
  ) async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController();
    final xpDelta = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.sheetAddXpAction),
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
    if (xpDelta == null || xpDelta == 0) return;
    final nextXp = (doc.xp + xpDelta).clamp(0, 9999999);
    await _saveDoc(
      ref,
      doc.copyWith(xp: nextXp, updatedAt: DateTime.now()),
      content,
    );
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
              for (final entry in sheet.hitDiceByDie.entries)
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

  Future<void> _confirmUndoLevel(
    BuildContext context,
    WidgetRef ref,
    CharacterDocument doc,
    ContentIndex content,
  ) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.sheetUndoLevelTitle),
        content: Text(l10n.sheetUndoLevelBody),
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
    );
    if (ok == true) {
      final undone = undoLastLevel(doc, content, now: DateTime.now());
      if (undone != null) {
        await _saveDoc(ref, undone, content);
      }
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
            final nextXp = xpForNextLevel(sheet.totalLevel);
            final canLevelUpByXp =
                doc.progressionMode == ProgressionMode.milestone ||
                (nextXp != null && doc.xp >= nextXp);
            final encodedId = Uri.encodeComponent(doc.id);

            return DefaultTabController(
              length: 5,
              child: Scaffold(
                appBar: AppBar(
                  title: Row(
                    children: [
                      if (doc.details.portraitBase64 != null) ...[
                        CircleAvatar(
                          radius: 16,
                          backgroundImage: MemoryImage(
                            base64Decode(doc.details.portraitBase64!),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Column(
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
                      ),
                    ],
                  ),
                  actions: [
                    IconButton(
                      tooltip: l10n.diceRollerTitle,
                      onPressed: () => showFreeDiceRollerSheet(context),
                      icon: const Icon(Icons.casino_outlined),
                    ),
                    IconButton(
                      tooltip: l10n.exportSheetTitle,
                      onPressed: () => showCharacterExportSheet(
                        context: context,
                        ref: ref,
                        doc: doc,
                        sheet: sheet,
                        content: content,
                        unitSystem: unitSystem,
                      ),
                      icon: const Icon(Icons.share_outlined),
                    ),
                    if (sheet.totalLevel < 20)
                      IconButton(
                        tooltip: l10n.sheetLevelUpAction,
                        onPressed: () =>
                            context.push('/characters/$encodedId/level-up'),
                        icon: const Icon(Icons.upgrade),
                      ),
                    PopupMenuButton<String>(
                      onSelected: (action) async {
                        if (action == 'export') {
                          await showCharacterExportSheet(
                            context: context,
                            ref: ref,
                            doc: doc,
                            sheet: sheet,
                            content: content,
                            unitSystem: unitSystem,
                          );
                        } else if (action == 'ask_brom') {
                          if (context.mounted) {
                            await context.push(
                              '/brom/advisor/new?characterId=$encodedId',
                            );
                          }
                        } else if (action == 'level_up') {
                          if (context.mounted) {
                            await context.push(
                              '/characters/$encodedId/level-up',
                            );
                          }
                        } else if (action == 'undo_level') {
                          await _confirmUndoLevel(context, ref, doc, content);
                        } else if (action == 'toggle_free') {
                          await _saveDoc(
                            ref,
                            doc.copyWith(
                              freeMode: !doc.freeMode,
                              updatedAt: DateTime.now(),
                            ),
                            content,
                          );
                        } else if (action == 'duplicate') {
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
                          value: 'ask_brom',
                          child: Text(l10n.bromAdvisorAskShortcut),
                        ),
                        PopupMenuItem(
                          value: 'export',
                          child: Text(l10n.exportSheetTitle),
                        ),
                        if (sheet.totalLevel < 20)
                          PopupMenuItem(
                            value: 'level_up',
                            child: Text(l10n.sheetLevelUpAction),
                          ),
                        if (doc.levels.length > 1)
                          PopupMenuItem(
                            value: 'undo_level',
                            child: Text(l10n.sheetUndoLevelAction),
                          ),
                        PopupMenuItem(
                          value: 'toggle_free',
                          child: Text(
                            '${l10n.builderFreeModeLabel}: '
                            '${doc.freeMode ? l10n.commonYes : l10n.commonNo}',
                          ),
                        ),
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
                                      if (doc.freeMode)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            right: 4,
                                          ),
                                          child: Chip(
                                            label: Text(
                                              l10n.builderFreeModeLabel,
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
                                  if (doc.state.hpCurrent == 0) ...[
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Text(
                                          '${l10n.sheetDeathSavesTitle}: ',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium,
                                        ),
                                        ActionChip(
                                          label: Text(
                                            '${l10n.sheetDeathSuccesses} '
                                            '${doc.state.deathSaveSuccesses}/3',
                                          ),
                                          onPressed: () => unawaited(
                                            _saveDoc(
                                              ref,
                                              setDeathSaves(
                                                doc,
                                                successes:
                                                    (doc
                                                            .state
                                                            .deathSaveSuccesses +
                                                        1) %
                                                    4,
                                                now: DateTime.now(),
                                              ),
                                              content,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        ActionChip(
                                          label: Text(
                                            '${l10n.sheetDeathFailures} '
                                            '${doc.state.deathSaveFailures}/3',
                                          ),
                                          onPressed: () => unawaited(
                                            _saveDoc(
                                              ref,
                                              setDeathSaves(
                                                doc,
                                                failures:
                                                    (doc
                                                            .state
                                                            .deathSaveFailures +
                                                        1) %
                                                    4,
                                                now: DateTime.now(),
                                              ),
                                              content,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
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
                                          mode: 'damage',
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
                                          mode: 'heal',
                                        ),
                                      ),
                                      ActionChip(
                                        label: Text(l10n.sheetTempHpAction),
                                        onPressed: () => _promptHpChange(
                                          context,
                                          ref,
                                          doc,
                                          sheet,
                                          content,
                                          mode: 'temp',
                                        ),
                                      ),
                                      FilterChip(
                                        label: Text(l10n.sheetInspirationLabel),
                                        selected: doc.state.inspiration,
                                        onSelected: (_) => unawaited(
                                          _saveDoc(
                                            ref,
                                            toggleInspiration(
                                              doc,
                                              now: DateTime.now(),
                                            ),
                                            content,
                                          ),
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
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          doc.progressionMode ==
                                                  ProgressionMode.xp
                                              ? l10n.sheetXpLabel(
                                                  doc.xp,
                                                  nextXp?.toString() ?? 'MAX',
                                                )
                                              : l10n.sheetMilestoneLabel,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ),
                                      if (doc.progressionMode ==
                                          ProgressionMode.xp)
                                        TextButton(
                                          onPressed: () => _promptAddXp(
                                            context,
                                            ref,
                                            doc,
                                            content,
                                          ),
                                          child: Text(l10n.sheetAddXpAction),
                                        ),
                                      IconButton(
                                        tooltip:
                                            l10n.sheetProgressionToggleTooltip,
                                        onPressed: () => unawaited(
                                          _saveDoc(
                                            ref,
                                            doc.copyWith(
                                              progressionMode:
                                                  doc.progressionMode ==
                                                      ProgressionMode.xp
                                                  ? ProgressionMode.milestone
                                                  : ProgressionMode.xp,
                                              updatedAt: DateTime.now(),
                                            ),
                                            content,
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.swap_horiz,
                                          size: 18,
                                        ),
                                      ),
                                      if (sheet.totalLevel < 20)
                                        ActionChip(
                                          backgroundColor: canLevelUpByXp
                                              ? colors.secondaryContainer
                                              : null,
                                          avatar: const Icon(
                                            Icons.upgrade,
                                            size: 16,
                                          ),
                                          label: Text(l10n.sheetLevelUpAction),
                                          onPressed: () => context.push(
                                            '/characters/$encodedId/level-up',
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
                                  onTap: () => showDiceRollSheet(
                                    context,
                                    title: l10n.sheetInitiativeLabel,
                                    modifier: sheet.initiative.total,
                                    breakdown: sheet.initiative,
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
                          CombatTab(
                            doc: doc,
                            sheet: sheet,
                            onSave: (next) => _saveDoc(ref, next, content),
                          ),
                          SkillsTab(sheet: sheet),
                          SpellsTab(
                            doc: doc,
                            sheet: sheet,
                            content: content,
                            onSave: (next) => _saveDoc(ref, next, content),
                          ),
                          InventoryTab(
                            doc: doc,
                            sheet: sheet,
                            content: content,
                            unitSystem: unitSystem,
                            onSave: (next) => _saveDoc(ref, next, content),
                          ),
                          DetailsTab(
                            doc: doc,
                            sheet: sheet,
                            onSave: (next) => _saveDoc(ref, next, content),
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

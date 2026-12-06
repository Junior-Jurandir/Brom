import 'dart:async';

import 'package:brom/features/characters/presentation/widgets/stat_breakdown_sheet.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:content_model/content_model.dart';
import 'package:dnd_rules/dnd_rules.dart';
import 'package:material_ui/material_ui.dart';

enum _RollMode { normal, advantage, disadvantage }

/// Opens an interactive d20 roll modal (with Normal/Advantage/Disadvantage,
/// critical detection, optional damage roll, and stat breakdown shortcut).
Future<void> showDiceRollSheet(
  BuildContext context, {
  required String title,
  required int modifier,
  String? damageDice,
  int damageBonus = 0,
  DamageType? damageType,
  StatBreakdown? breakdown,
  DiceRoller? roller,
}) {
  final dice = roller ?? DiceRoller();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      var mode = _RollMode.normal;
      D20RollResult result = dice.rollD20();
      List<int>? damageRolls;
      int? damageTotal;

      void rollAll() {
        result = dice.rollD20(
          advantage: mode == _RollMode.advantage,
          disadvantage: mode == _RollMode.disadvantage,
        );
        if (damageDice != null && damageDice.isNotEmpty) {
          final parsed = _parseDice(damageDice);
          final count = result.isNatural20 ? parsed.$1 * 2 : parsed.$1;
          final rolls = dice.roll(count, parsed.$2);
          damageRolls = rolls;
          damageTotal = rolls.fold<int>(0, (a, b) => a + b) + damageBonus;
        }
      }

      rollAll();

      return StatefulBuilder(
        builder: (context, setModalState) {
          final l10n = AppLocalizations.of(context);
          final colors = Theme.of(context).colorScheme;
          final total = result.chosen + modifier;
          final modStr = modifier >= 0 ? '+$modifier' : '$modifier';

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  SegmentedButton<_RollMode>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: _RollMode.normal,
                        label: Text(l10n.diceModeNormal),
                      ),
                      ButtonSegment(
                        value: _RollMode.advantage,
                        label: Text(l10n.diceModeAdvantage),
                      ),
                      ButtonSegment(
                        value: _RollMode.disadvantage,
                        label: Text(l10n.diceModeDisadvantage),
                      ),
                    ],
                    selected: {mode},
                    onSelectionChanged: (set) {
                      setModalState(() {
                        mode = set.first;
                        rollAll();
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  Card(
                    color: result.isNatural20
                        ? colors.secondaryContainer
                        : result.isNatural1
                        ? colors.errorContainer
                        : colors.surfaceContainerHigh,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          if (result.isNatural20)
                            Text(
                              l10n.diceCritLabel,
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(
                                    color: colors.secondary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          if (result.isNatural1)
                            Text(
                              l10n.diceFumbleLabel,
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(
                                    color: colors.error,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          Text(
                            '$total',
                            style: Theme.of(context).textTheme.displaySmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${l10n.diceNaturalRoll}: ${result.rolls.join(' / ')} '
                            '(escolhido ${result.chosen}) $modStr',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          if (damageDice != null && damageTotal != null) ...[
                            const Divider(height: 20),
                            Text(
                              '${l10n.diceRollDamage}: $damageTotal '
                              '${damageType?.ptBr ?? ''}',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '[$damageDice: ${(damageRolls ?? const []).join(' + ')}] '
                              '${damageBonus >= 0 ? '+$damageBonus' : '$damageBonus'}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      if (breakdown != null) ...[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.of(sheetContext).pop();
                              unawaited(
                                showStatBreakdownSheet(
                                  context,
                                  title: title,
                                  breakdown: breakdown,
                                  formattedTotal: breakdown.formatSigned(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.info_outline),
                            label: Text(l10n.diceViewBreakdown),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => setModalState(rollAll),
                          icon: const Icon(Icons.casino_outlined),
                          label: Text(l10n.diceRollAgain),
                        ),
                      ),
                    ],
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

/// Opens a general-purpose multi-die roller modal (`d4`..`d100`).
Future<void> showFreeDiceRollerSheet(
  BuildContext context, {
  DiceRoller? roller,
}) {
  final dice = roller ?? DiceRoller();
  const sidesOptions = [4, 6, 8, 10, 12, 20, 100];

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      var sides = 20;
      var count = 1;
      var modifier = 0;
      List<int> lastRolls = dice.roll(count, sides);

      void rollNow() {
        lastRolls = dice.roll(count, sides);
      }

      return StatefulBuilder(
        builder: (context, setModalState) {
          final l10n = AppLocalizations.of(context);
          final sum = lastRolls.fold<int>(0, (a, b) => a + b) + modifier;

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.diceRollerTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final s in sidesOptions)
                        ChoiceChip(
                          label: Text('d$s'),
                          selected: sides == s,
                          onSelected: (_) => setModalState(() {
                            sides = s;
                            rollNow();
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Text('${l10n.diceCountLabel}: '),
                            IconButton(
                              onPressed: count > 1
                                  ? () => setModalState(() {
                                      count--;
                                      rollNow();
                                    })
                                  : null,
                              icon: const Icon(Icons.remove),
                            ),
                            Text('$count'),
                            IconButton(
                              onPressed: count < 20
                                  ? () => setModalState(() {
                                      count++;
                                      rollNow();
                                    })
                                  : null,
                              icon: const Icon(Icons.add),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Row(
                          children: [
                            Text('${l10n.diceModifierLabel}: '),
                            IconButton(
                              onPressed: () => setModalState(() {
                                modifier--;
                              }),
                              icon: const Icon(Icons.remove),
                            ),
                            Text(modifier >= 0 ? '+$modifier' : '$modifier'),
                            IconButton(
                              onPressed: () => setModalState(() {
                                modifier++;
                              }),
                              icon: const Icon(Icons.add),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          Text(
                            l10n.diceTotalResult(sum),
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${count}d$sides: [${lastRolls.join(' + ')}] '
                            '${modifier >= 0 ? '+$modifier' : '$modifier'}',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => setModalState(rollNow),
                    icon: const Icon(Icons.casino_outlined),
                    label: Text(l10n.diceFreeRollButton),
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

(int, int) _parseDice(String raw) {
  final trimmed = raw.trim().toLowerCase();
  if (trimmed == '1') return (1, 1);
  final match = RegExp(r'^(\d+)d(\d+)$').firstMatch(trimmed);
  if (match != null) {
    return (int.parse(match.group(1)!), int.parse(match.group(2)!));
  }
  return (1, 4);
}

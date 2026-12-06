import 'package:brom/app/providers.dart';
import 'package:brom/core/widgets/simple_markdown_view.dart';
import 'package:brom/core/widgets/source_badge.dart';
import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/data/content/content_repository.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:content_model/content_model.dart';
import 'package:dnd_rules/dnd_rules.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

class ItemDetailScreen extends ConsumerWidget {
  const ItemDetailScreen({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.watch(contentRepositoryProvider);
    final favorites = ref.watch(favoriteIdsProvider).value ?? const <String>{};
    final units =
        ref.watch(unitSystemControllerProvider).value ?? UnitSystem.metric;

    return FutureBuilder<ItemEntry?>(
      future: repo.getItemById(itemId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final item = snapshot.data;
        if (item == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(l10n.itemNotFound)),
          );
        }

        final name = item.name.resolve();
        final desc = item.description.resolve();
        final isFav = favorites.contains(item.id);
        final canEdit = item.source == ContentRepository.myContentPackId;

        return Scaffold(
          appBar: AppBar(
            title: Text(name.text),
            actions: [
              IconButton(
                tooltip: l10n.itemFavoriteTooltip,
                onPressed: () => repo.toggleFavorite(item.id),
                icon: Icon(isFav ? Icons.star : Icons.star_outline),
              ),
              if (canEdit) ...[
                IconButton(
                  tooltip: l10n.commonEdit,
                  onPressed: () => context.push(
                    '/compendium/items/${Uri.encodeComponent(item.id)}/edit',
                  ),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: l10n.commonDelete,
                  onPressed: () => _confirmDelete(context, ref, item),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    item.rarity != null
                        ? '${item.category.ptBr} · ${item.rarity!.ptBr}'
                        : item.category.ptBr,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (item.isCustom ||
                      item.source == ContentRepository.myContentPackId)
                    SourceBadge(
                      label: l10n.badgeCustomItem,
                      kind: SourceBadgeKind.custom,
                    )
                  else if (item.source == ContentRepository.srdPackId)
                    SourceBadge(label: l10n.badgeSrd, kind: SourceBadgeKind.srd)
                  else
                    SourceBadge(
                      label: item.source,
                      kind: SourceBadgeKind.externalPack,
                    ),
                  if (name.isFallback || desc.isFallback)
                    SourceBadge(
                      label: l10n.badgeEnglishFallback,
                      kind: SourceBadgeKind.englishFallback,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _MetaRow(
                        label: l10n.itemCategoryLabel,
                        value: item.category.ptBr,
                      ),
                      if (item.rarity != null)
                        _MetaRow(
                          label: l10n.itemRarityLabel,
                          value: item.rarity!.ptBr,
                        ),
                      if (item.costCp != null)
                        _MetaRow(
                          label: l10n.itemCostLabel,
                          value: formatCostCp(item.costCp!),
                        ),
                      if (item.weightLb != null)
                        _MetaRow(
                          label: l10n.itemWeightLabel,
                          value: formatWeightLb(item.weightLb!, units),
                        ),
                      if (item.requiresAttunement)
                        _MetaRow(
                          label: l10n.itemAttunementLabel,
                          value:
                              item.attunementRequirement ??
                              l10n.itemAttunementRequired,
                        ),
                    ],
                  ),
                ),
              ),
              if (item.weapon != null) ...[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.itemWeaponSection,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        _MetaRow(
                          label: l10n.itemWeaponDamage,
                          value:
                              '${item.weapon!.damageDice} ${item.weapon!.damageType.ptBr}'
                              '${item.weapon!.versatileDice != null ? ' (${item.weapon!.versatileDice})' : ''}',
                        ),
                        if (item.weapon!.properties.isNotEmpty)
                          _MetaRow(
                            label: l10n.itemWeaponProperties,
                            value: item.weapon!.properties.join(', '),
                          ),
                        if (item.weapon!.normalRangeFt != null)
                          _MetaRow(
                            label: l10n.itemWeaponRange,
                            value: item.weapon!.longRangeFt != null
                                ? '${formatDistanceFt(item.weapon!.normalRangeFt!, units)} / ${formatDistanceFt(item.weapon!.longRangeFt!, units)}'
                                : formatDistanceFt(
                                    item.weapon!.normalRangeFt!,
                                    units,
                                  ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              if (item.armor != null) ...[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.itemArmorSection,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        _MetaRow(
                          label: l10n.itemArmorBaseAc,
                          value:
                              '${item.armor!.baseAc} (${item.armor!.armorType.ptBr})',
                        ),
                        if (item.armor!.strengthReq != null &&
                            item.armor!.strengthReq! > 0)
                          _MetaRow(
                            label: l10n.itemArmorStrengthReq,
                            value: '${item.armor!.strengthReq}',
                          ),
                        if (item.armor!.stealthDisadvantage)
                          _MetaRow(
                            label: l10n.itemArmorStealthDisadvantage,
                            value: l10n.commonYes,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              if (item.magicBonus != null) ...[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.itemMagicBonusSection,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        if (item.magicBonus!.ac != null)
                          _MetaRow(
                            label: l10n.itemArmorBaseAc,
                            value: '+${item.magicBonus!.ac}',
                          ),
                        if (item.magicBonus!.attack != null)
                          _MetaRow(
                            label: l10n.itemEditorMagicAttack,
                            value: '+${item.magicBonus!.attack}',
                          ),
                        if (item.magicBonus!.damage != null)
                          _MetaRow(
                            label: l10n.itemEditorMagicDamage,
                            value: '+${item.magicBonus!.damage}',
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SimpleMarkdownView(data: desc.text),
              if (item.packContents.isNotEmpty) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.itemPackContentsSection,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        for (final grant in item.packContents)
                          Builder(
                            builder: (context) {
                              final subItem = ref
                                  .watch(activeContentIndexProvider)
                                  .value
                                  ?.itemById(grant.itemRef);
                              final subName =
                                  subItem?.name.resolve().text ??
                                  grant.itemRef.split(':').last;
                              return ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                title: Text('${grant.qty}× $subName'),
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
                  ),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton.tonalIcon(
                onPressed: () => _openAddToInventorySheet(context, ref, item),
                icon: const Icon(Icons.backpack_outlined),
                label: Text(l10n.compendiumAddToInventoryCta),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  final copy = await repo.duplicateItemAsCustom(item);
                  if (context.mounted) {
                    context.pushReplacement(
                      '/compendium/items/${Uri.encodeComponent(copy.id)}/edit',
                    );
                  }
                },
                icon: const Icon(Icons.copy_outlined),
                label: Text(l10n.itemDuplicateCustom),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    ItemEntry item,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.itemDeleteTitle),
        content: Text(l10n.itemDeleteBody(item.name.resolve().text)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(contentRepositoryProvider).deleteCustomItem(item.id);
      if (context.mounted) context.pop();
    }
  }

  Future<void> _openAddToInventorySheet(
    BuildContext context,
    WidgetRef ref,
    ItemEntry item,
  ) async {
    final l10n = AppLocalizations.of(context);
    final chars = ref.read(charactersProvider).value ?? const [];
    final content = ref.read(activeContentIndexProvider).value;
    if (chars.isEmpty || content == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.compendiumNoCharactersHint)),
        );
      }
      return;
    }

    var qty = 1;
    final noteCtrl = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (modalContext) => StatefulBuilder(
        builder: (context, setModalState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              4,
              16,
              20 + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.compendiumAddToInventoryCta,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('${l10n.sheetAmountPrompt}: '),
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
                TextField(
                  controller: noteCtrl,
                  decoration: InputDecoration(
                    hintText: l10n.sheetItemNotesHint,
                  ),
                ),
                const SizedBox(height: 8),
                for (final summary in chars)
                  ListTile(
                    title: Text(summary.name),
                    subtitle: Text(summary.summary),
                    trailing: const Icon(Icons.add_circle_outline),
                    onTap: () async {
                      final charRepo = ref.read(characterRepositoryProvider);
                      final doc = await charRepo.getById(summary.id);
                      if (doc == null) return;
                      final updated = addItemToInventory(
                        doc,
                        item.id,
                        entryId: const Uuid().v4(),
                        qty: qty,
                        notes: noteCtrl.text,
                        now: DateTime.now(),
                      );
                      await charRepo.save(
                        updated,
                        summary: buildCharacterSummary(updated, content),
                      );
                      if (modalContext.mounted) {
                        Navigator.of(modalContext).pop();
                      }
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              l10n.compendiumAddedItemSnackbar(doc.name),
                            ),
                          ),
                        );
                      }
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    noteCtrl.dispose();
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              '$label:',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

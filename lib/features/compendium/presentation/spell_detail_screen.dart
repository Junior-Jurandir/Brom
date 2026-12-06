import 'package:brom/app/providers.dart';
import 'package:brom/core/widgets/simple_markdown_view.dart';
import 'package:brom/core/widgets/source_badge.dart';
import 'package:brom/data/content/content_repository.dart';
import 'package:brom/features/compendium/presentation/compendium_filters.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:content_model/content_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SpellDetailScreen extends ConsumerWidget {
  const SpellDetailScreen({super.key, required this.spellId});

  final String spellId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.watch(contentRepositoryProvider);
    final favorites = ref.watch(favoriteIdsProvider).value ?? const <String>{};
    final units =
        ref.watch(unitSystemControllerProvider).value ?? UnitSystem.metric;

    return FutureBuilder<SpellEntry?>(
      future: repo.getSpellById(spellId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final spell = snapshot.data;
        if (spell == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(l10n.spellNotFound)),
          );
        }

        final name = spell.name.resolve();
        final desc = spell.description.resolve();
        final higher = spell.higherLevels?.resolve();
        final isFav = favorites.contains(spell.id);
        final canEdit = spell.source == ContentRepository.myContentPackId;
        final classesLabel = spell.classes
            .map((c) => srdClassLabelsPtBr[c] ?? c)
            .join(', ');
        final componentsFull =
            spell.components.material != null &&
                spell.components.material!.isNotEmpty
            ? '${spell.components.formatShort()} (${spell.components.material})'
            : spell.components.formatShort();

        return Scaffold(
          appBar: AppBar(
            title: Text(name.text),
            actions: [
              IconButton(
                tooltip: l10n.spellFavoriteTooltip,
                onPressed: () => repo.toggleFavorite(spell.id),
                icon: Icon(isFav ? Icons.star : Icons.star_outline),
              ),
              if (canEdit) ...[
                IconButton(
                  tooltip: l10n.commonEdit,
                  onPressed: () => context.push(
                    '/compendium/spells/${Uri.encodeComponent(spell.id)}/edit',
                  ),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: l10n.commonDelete,
                  onPressed: () => _confirmDelete(context, ref, spell),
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
                    '${formatSpellLevelPtBr(spell.level, l10n)} · ${spell.school.ptBr}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (spell.isCustom ||
                      spell.source == ContentRepository.myContentPackId)
                    SourceBadge(
                      label: l10n.badgeCustomSpell,
                      kind: SourceBadgeKind.custom,
                    )
                  else if (spell.source == ContentRepository.srdPackId)
                    SourceBadge(label: l10n.badgeSrd, kind: SourceBadgeKind.srd)
                  else
                    SourceBadge(
                      label: spell.source,
                      kind: SourceBadgeKind.externalPack,
                    ),
                  if (name.isFallback || desc.isFallback)
                    SourceBadge(
                      label: l10n.badgeEnglishFallback,
                      kind: SourceBadgeKind.englishFallback,
                    ),
                  if (spell.ritual)
                    Chip(label: Text(l10n.compendiumFilterRitualOnly)),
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
                        label: l10n.spellCastingTime,
                        value: spell.castingTime.formatPtBr(),
                      ),
                      _MetaRow(
                        label: l10n.spellRange,
                        value: formatSpellRangePtBr(spell.range, units),
                      ),
                      _MetaRow(
                        label: l10n.spellComponents,
                        value: componentsFull,
                      ),
                      _MetaRow(
                        label: l10n.spellDuration,
                        value: spell.duration.formatPtBr(),
                      ),
                      if (classesLabel.isNotEmpty)
                        _MetaRow(label: l10n.spellClasses, value: classesLabel),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SimpleMarkdownView(data: desc.text),
              if (higher != null && higher.text.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  l10n.spellHigherLevels,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                SimpleMarkdownView(data: higher.text),
              ],
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () async {
                  final copy = await repo.duplicateSpellAsCustom(spell);
                  if (context.mounted) {
                    context.pushReplacement(
                      '/compendium/spells/${Uri.encodeComponent(copy.id)}/edit',
                    );
                  }
                },
                icon: const Icon(Icons.copy_outlined),
                label: Text(l10n.spellDuplicateCustom),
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
    SpellEntry spell,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.spellDeleteTitle),
        content: Text(l10n.spellDeleteBody(spell.name.resolve().text)),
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
      await ref.read(contentRepositoryProvider).deleteCustomSpell(spell.id);
      if (context.mounted) context.pop();
    }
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
            width: 140,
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

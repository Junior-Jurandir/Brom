import 'package:brom/app/providers.dart';
import 'package:brom/core/widgets/source_badge.dart';
import 'package:brom/data/content/content_repository.dart';
import 'package:brom/features/compendium/presentation/compendium_filters.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:content_model/content_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class CompendiumScreen extends ConsumerStatefulWidget {
  const CompendiumScreen({super.key});

  @override
  ConsumerState<CompendiumScreen> createState() => _CompendiumScreenState();
}

class _CompendiumScreenState extends ConsumerState<CompendiumScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _spellSearchController = TextEditingController();
  final TextEditingController _itemSearchController = TextEditingController();

  SpellFilterState _spellFilters = const SpellFilterState();
  ItemFilterState _itemFilters = const ItemFilterState();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _spellSearchController.dispose();
    _itemSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isSpellsTab = _tabController.index == 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.compendiumTitle),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.compendiumTabSpells),
            Tab(text: l10n.compendiumTabItems),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (isSpellsTab) {
            context.push('/compendium/spells/new');
          } else {
            context.push('/compendium/items/new');
          }
        },
        icon: const Icon(Icons.add),
        label: Text(
          isSpellsTab ? l10n.compendiumNewSpell : l10n.compendiumNewItem,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _SpellsTab(
            searchController: _spellSearchController,
            filters: _spellFilters,
            onFiltersChanged: (next) => setState(() => _spellFilters = next),
          ),
          _ItemsTab(
            searchController: _itemSearchController,
            filters: _itemFilters,
            onFiltersChanged: (next) => setState(() => _itemFilters = next),
          ),
        ],
      ),
    );
  }
}

class _SpellsTab extends ConsumerWidget {
  const _SpellsTab({
    required this.searchController,
    required this.filters,
    required this.onFiltersChanged,
  });

  final TextEditingController searchController;
  final SpellFilterState filters;
  final ValueChanged<SpellFilterState> onFiltersChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spellsAsync = ref.watch(activeSpellsProvider);
    final favorites = ref.watch(favoriteIdsProvider).value ?? const <String>{};
    final packs =
        ref.watch(contentPacksProvider).value ?? const <ContentPackInfo>[];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: l10n.compendiumSearchSpellsHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: filters.query.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        searchController.clear();
                        onFiltersChanged(filters.copyWith(query: ''));
                      },
                      icon: const Icon(Icons.clear),
                    )
                  : null,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (value) =>
                onFiltersChanged(filters.copyWith(query: value)),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              ActionChip(
                avatar: const Icon(Icons.tune, size: 18),
                label: Text(l10n.compendiumFiltersButton),
                onPressed: () => _openSpellFilterSheet(context, packs),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text(l10n.compendiumFilterFavoritesOnly),
                selected: filters.favoritesOnly,
                onSelected: (v) =>
                    onFiltersChanged(filters.copyWith(favoritesOnly: v)),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text(l10n.compendiumFilterCustomOnly),
                selected: filters.customOnly,
                onSelected: (v) =>
                    onFiltersChanged(filters.copyWith(customOnly: v)),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text(l10n.compendiumFilterRitualOnly),
                selected: filters.ritualOnly,
                onSelected: (v) =>
                    onFiltersChanged(filters.copyWith(ritualOnly: v)),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text(l10n.compendiumFilterConcentrationOnly),
                selected: filters.concentrationOnly,
                onSelected: (v) =>
                    onFiltersChanged(filters.copyWith(concentrationOnly: v)),
              ),
              if (filters.hasActiveFilters) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () =>
                      onFiltersChanged(SpellFilterState(query: filters.query)),
                  child: Text(l10n.commonClearFilters),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: spellsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(child: Text(l10n.commonErrorLoading)),
            data: (spells) {
              final filtered = filters.apply(spells, favorites);
              if (filtered.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.compendiumEmptyResults,
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final spell = filtered[index];
                  final resolvedName = spell.name.resolve();
                  final isFav = favorites.contains(spell.id);
                  final levelText = formatSpellLevelPtBr(spell.level, l10n);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(resolvedName.text),
                      subtitle: Text(
                        '$levelText · ${spell.school.ptBr}'
                        '${spell.duration.concentration ? ' · C' : ''}'
                        '${spell.ritual ? ' · R' : ''}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isFav)
                            Icon(
                              Icons.star,
                              size: 18,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                          if (isFav) const SizedBox(width: 6),
                          _buildOriginBadge(
                            l10n,
                            spell.source,
                            spell.isCustom,
                            isSpell: true,
                          ),
                        ],
                      ),
                      onTap: () => context.push(
                        '/compendium/spells/${Uri.encodeComponent(spell.id)}',
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _openSpellFilterSheet(
    BuildContext context,
    List<ContentPackInfo> packs,
  ) async {
    final l10n = AppLocalizations.of(context);
    var draft = filters;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setModalState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.compendiumFiltersButton,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int?>(
                    initialValue: draft.level,
                    decoration: InputDecoration(
                      labelText: l10n.compendiumFilterCircle,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem<int?>(
                        value: null,
                        child: Text(l10n.commonAll),
                      ),
                      for (var lvl = 0; lvl <= 9; lvl++)
                        DropdownMenuItem<int?>(
                          value: lvl,
                          child: Text(formatSpellLevelPtBr(lvl, l10n)),
                        ),
                    ],
                    onChanged: (v) => setModalState(
                      () => draft = draft.copyWith(level: () => v),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<SpellSchool?>(
                    initialValue: draft.school,
                    decoration: InputDecoration(
                      labelText: l10n.compendiumFilterSchool,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem<SpellSchool?>(
                        value: null,
                        child: Text(l10n.commonAll),
                      ),
                      for (final school in SpellSchool.values)
                        DropdownMenuItem<SpellSchool?>(
                          value: school,
                          child: Text(school.ptBr),
                        ),
                    ],
                    onChanged: (v) => setModalState(
                      () => draft = draft.copyWith(school: () => v),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    initialValue: draft.classId,
                    decoration: InputDecoration(
                      labelText: l10n.compendiumFilterClass,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(l10n.commonAll),
                      ),
                      for (final entry in srdClassLabelsPtBr.entries)
                        DropdownMenuItem<String?>(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                    ],
                    onChanged: (v) => setModalState(
                      () => draft = draft.copyWith(classId: () => v),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    initialValue: draft.sourceId,
                    decoration: InputDecoration(
                      labelText: l10n.compendiumFilterSource,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(l10n.commonAll),
                      ),
                      for (final p in packs.where((p) => p.enabled))
                        DropdownMenuItem<String?>(
                          value: p.id,
                          child: Text(p.name),
                        ),
                    ],
                    onChanged: (v) => setModalState(
                      () => draft = draft.copyWith(sourceId: () => v),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          onFiltersChanged(
                            SpellFilterState(query: filters.query),
                          );
                          Navigator.of(sheetContext).pop();
                        },
                        child: Text(l10n.commonClearFilters),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () {
                          onFiltersChanged(draft);
                          Navigator.of(sheetContext).pop();
                        },
                        child: Text(l10n.commonConfirm),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemsTab extends ConsumerWidget {
  const _ItemsTab({
    required this.searchController,
    required this.filters,
    required this.onFiltersChanged,
  });

  final TextEditingController searchController;
  final ItemFilterState filters;
  final ValueChanged<ItemFilterState> onFiltersChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final itemsAsync = ref.watch(activeItemsProvider);
    final favorites = ref.watch(favoriteIdsProvider).value ?? const <String>{};
    final packs =
        ref.watch(contentPacksProvider).value ?? const <ContentPackInfo>[];
    final units =
        ref.watch(unitSystemControllerProvider).value ?? UnitSystem.metric;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: l10n.compendiumSearchItemsHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: filters.query.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        searchController.clear();
                        onFiltersChanged(filters.copyWith(query: ''));
                      },
                      icon: const Icon(Icons.clear),
                    )
                  : null,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (value) =>
                onFiltersChanged(filters.copyWith(query: value)),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              ActionChip(
                avatar: const Icon(Icons.tune, size: 18),
                label: Text(l10n.compendiumFiltersButton),
                onPressed: () => _openItemFilterSheet(context, packs),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text(l10n.compendiumFilterFavoritesOnly),
                selected: filters.favoritesOnly,
                onSelected: (v) =>
                    onFiltersChanged(filters.copyWith(favoritesOnly: v)),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text(l10n.compendiumFilterCustomOnly),
                selected: filters.customOnly,
                onSelected: (v) =>
                    onFiltersChanged(filters.copyWith(customOnly: v)),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text(l10n.compendiumFilterAttunementOnly),
                selected: filters.attunementOnly,
                onSelected: (v) =>
                    onFiltersChanged(filters.copyWith(attunementOnly: v)),
              ),
              if (filters.hasActiveFilters) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () =>
                      onFiltersChanged(ItemFilterState(query: filters.query)),
                  child: Text(l10n.commonClearFilters),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: itemsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(child: Text(l10n.commonErrorLoading)),
            data: (items) {
              final filtered = filters.apply(items, favorites);
              if (filtered.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.compendiumEmptyResults,
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final item = filtered[index];
                  final resolvedName = item.name.resolve();
                  final isFav = favorites.contains(item.id);
                  final subParts = <String>[
                    item.category.ptBr,
                    if (item.rarity != null) item.rarity!.ptBr,
                    if (item.costCp != null) formatCostCp(item.costCp!),
                    if (item.weightLb != null && item.weightLb! > 0)
                      formatWeightLb(item.weightLb!, units),
                  ];

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(resolvedName.text),
                      subtitle: Text(subParts.join(' · ')),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isFav)
                            Icon(
                              Icons.star,
                              size: 18,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                          if (isFav) const SizedBox(width: 6),
                          _buildOriginBadge(
                            l10n,
                            item.source,
                            item.isCustom,
                            isSpell: false,
                          ),
                        ],
                      ),
                      onTap: () => context.push(
                        '/compendium/items/${Uri.encodeComponent(item.id)}',
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _openItemFilterSheet(
    BuildContext context,
    List<ContentPackInfo> packs,
  ) async {
    final l10n = AppLocalizations.of(context);
    var draft = filters;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setModalState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.compendiumFiltersButton,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ItemCategory?>(
                    initialValue: draft.category,
                    decoration: InputDecoration(
                      labelText: l10n.compendiumFilterCategory,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem<ItemCategory?>(
                        value: null,
                        child: Text(l10n.commonAll),
                      ),
                      for (final cat in ItemCategory.values)
                        DropdownMenuItem<ItemCategory?>(
                          value: cat,
                          child: Text(cat.ptBr),
                        ),
                    ],
                    onChanged: (v) => setModalState(
                      () => draft = draft.copyWith(category: () => v),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ItemRarity?>(
                    initialValue: draft.rarity,
                    decoration: InputDecoration(
                      labelText: l10n.compendiumFilterRarity,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem<ItemRarity?>(
                        value: null,
                        child: Text(l10n.commonAll),
                      ),
                      for (final r in ItemRarity.values)
                        DropdownMenuItem<ItemRarity?>(
                          value: r,
                          child: Text(r.ptBr),
                        ),
                    ],
                    onChanged: (v) => setModalState(
                      () => draft = draft.copyWith(rarity: () => v),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    initialValue: draft.sourceId,
                    decoration: InputDecoration(
                      labelText: l10n.compendiumFilterSource,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(l10n.commonAll),
                      ),
                      for (final p in packs.where((p) => p.enabled))
                        DropdownMenuItem<String?>(
                          value: p.id,
                          child: Text(p.name),
                        ),
                    ],
                    onChanged: (v) => setModalState(
                      () => draft = draft.copyWith(sourceId: () => v),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          onFiltersChanged(
                            ItemFilterState(query: filters.query),
                          );
                          Navigator.of(sheetContext).pop();
                        },
                        child: Text(l10n.commonClearFilters),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () {
                          onFiltersChanged(draft);
                          Navigator.of(sheetContext).pop();
                        },
                        child: Text(l10n.commonConfirm),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

SourceBadge _buildOriginBadge(
  AppLocalizations l10n,
  String source,
  bool isCustom, {
  required bool isSpell,
}) {
  if (isCustom || source == ContentRepository.myContentPackId) {
    return SourceBadge(
      label: isSpell ? l10n.badgeCustomSpell : l10n.badgeCustomItem,
      kind: SourceBadgeKind.custom,
    );
  }
  if (source == ContentRepository.srdPackId) {
    return SourceBadge(label: l10n.badgeSrd, kind: SourceBadgeKind.srd);
  }
  return SourceBadge(label: source, kind: SourceBadgeKind.externalPack);
}

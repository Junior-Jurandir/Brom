import 'package:brom/app/providers.dart';
import 'package:brom/app/theme/brom_theme.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final packs = ref.watch(contentPacksProvider).value ?? const [];
    final spellsCount = ref.watch(activeSpellsProvider).value?.length ?? 0;
    final itemsCount = ref.watch(activeItemsProvider).value?.length ?? 0;
    final activePacksCount = packs.where((p) => p.enabled).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            tooltip: l10n.homeOpenSettings,
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.local_fire_department, color: colors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.homeGreetingTitle,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.homeGreetingBody,
                    style: BromTypography.narrative(context),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.library_books_outlined,
                color: colors.secondary,
              ),
              title: Text(l10n.homeActiveSourcesCardTitle),
              subtitle: Text(
                l10n.homeActiveSourcesSummary(
                  activePacksCount,
                  spellsCount,
                  itemsCount,
                ),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/sources'),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: Text(l10n.homeOpenSettings),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/settings'),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(l10n.homeOpenAbout),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/about'),
            ),
          ),
        ],
      ),
    );
  }
}

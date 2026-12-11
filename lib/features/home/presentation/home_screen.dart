import 'package:brom/app/providers.dart';
import 'package:brom/app/theme/brom_theme.dart';
import 'package:brom/features/export/presentation/backup_actions.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:brom_ai/brom_ai.dart';
import 'package:content_model/content_model.dart';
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
    final chars = ref.watch(charactersProvider).value ?? const [];
    final camps = ref.watch(campaignsProvider).value ?? const [];
    final adventures = ref.watch(adventuresProvider).value ?? const [];
    final activeAdventure = adventures
        .where((a) => a.status == AdventureStatus.active)
        .firstOrNull;
    final cloudUser = ref.watch(cloudUserProvider).value;
    final spellsCount = ref.watch(activeSpellsProvider).value?.length ?? 0;
    final itemsCount = ref.watch(activeItemsProvider).value?.length ?? 0;
    final showBackupReminder = ref.watch(backupReminderProvider).value ?? false;
    final activePacksCount = packs.where((p) => p.enabled).length;
    final activeCampaigns = camps
        .where((c) => c.status == CampaignStatus.active)
        .take(3)
        .toList();
    final recentChars = chars.take(3).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            tooltip: l10n.homeAccountTooltip,
            onPressed: () => context.push('/settings/account'),
            icon: Icon(
              cloudUser == null
                  ? Icons.cloud_off_outlined
                  : Icons.cloud_done_outlined,
            ),
          ),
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
          if (showBackupReminder) ...[
            Card(
              color: colors.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.backup_outlined,
                          color: colors.onSecondaryContainer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.homeBackupReminderTitle,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(color: colors.onSecondaryContainer),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.homeBackupReminderBody,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.onSecondaryContainer),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () async {
                            await ref
                                .read(backupServiceProvider)
                                .dismissReminder();
                            ref.invalidate(backupReminderProvider);
                          },
                          child: Text(l10n.homeBackupReminderLater),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () => exportFullBackupFlow(context, ref),
                          child: Text(l10n.homeBackupReminderAction),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Card(
            child: ListTile(
              leading: Icon(
                Icons.local_fire_department_outlined,
                color: colors.primary,
              ),
              title: Text(l10n.homeContinueBromTitle),
              subtitle: Text(
                activeAdventure != null
                    ? l10n.homeContinueBromActiveSubtitle(activeAdventure.title)
                    : l10n.homeContinueBromSubtitle,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => activeAdventure != null
                  ? context.push(
                      '/brom/adventure/${Uri.encodeComponent(activeAdventure.id)}',
                    )
                  : context.go('/brom'),
            ),
          ),
          const SizedBox(height: 8),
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
          const SizedBox(height: 14),
          Text(
            l10n.homeActiveCampaignsTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (activeCampaigns.isEmpty)
            Card(
              child: ListTile(
                leading: Icon(Icons.map_outlined, color: colors.tertiary),
                title: Text(l10n.homeActiveCampaignsEmpty),
                trailing: FilledButton(
                  onPressed: () => context.push('/campaigns/new'),
                  child: Text(l10n.homeCreateCampaignCta),
                ),
              ),
            )
          else
            for (final c in activeCampaigns)
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.tertiaryContainer,
                    foregroundColor: colors.onTertiaryContainer,
                    child: const Icon(Icons.map_outlined),
                  ),
                  title: Text(c.name),
                  subtitle: Text(
                    '${c.gmIsBrom ? l10n.campaignsGmBrom : (c.gmName.trim().isEmpty ? c.status.ptBr : l10n.campaignsGmPrefix(c.gmName))} · '
                    '${l10n.campaignsPartyCount(c.characterCount, c.referenceCount)}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      context.push('/campaigns/${Uri.encodeComponent(c.id)}'),
                ),
              ),
          const SizedBox(height: 14),
          Text(
            l10n.homeRecentCharactersTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (recentChars.isEmpty)
            Card(
              child: ListTile(
                leading: Icon(Icons.person_add_outlined, color: colors.primary),
                title: Text(l10n.homeRecentCharactersEmpty),
                trailing: FilledButton(
                  onPressed: () => context.push('/characters/new'),
                  child: Text(l10n.homeCreateCharacterCta),
                ),
              ),
            )
          else
            for (final c in recentChars)
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.primaryContainer,
                    foregroundColor: colors.onPrimaryContainer,
                    child: Text('${c.totalLevel}'),
                  ),
                  title: Text(c.name),
                  subtitle: Text(c.summary),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      context.push('/characters/${Uri.encodeComponent(c.id)}'),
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

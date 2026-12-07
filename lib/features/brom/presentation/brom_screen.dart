import 'dart:async';

import 'package:brom/app/providers.dart';
import 'package:brom/app/theme/brom_theme.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:brom_ai/brom_ai.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class BromScreen extends ConsumerWidget {
  const BromScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final cfgAsync = ref.watch(aiConfigControllerProvider);
    final threadsAsync = ref.watch(advisorThreadsProvider);
    final adventuresAsync = ref.watch(adventuresProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.bromTitle),
        actions: [
          IconButton(
            tooltip: l10n.bromConfigureAiAction,
            onPressed: () => context.push('/settings/ai'),
            icon: const Icon(Icons.vpn_key_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/brom/advisor/new'),
        icon: const Icon(Icons.chat_bubble_outline),
        label: Text(l10n.bromAdvisorNewButton),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.local_fire_department,
                        size: 32,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.bromQuote,
                          style: BromTypography.narrative(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.bromSetupHint,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  cfgAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (cfg) => FutureBuilder<String?>(
                      future: ref
                          .read(secureKeyStoreProvider)
                          .readApiKey(cfg.activeProvider),
                      builder: (context, snap) {
                        final hasKey =
                            snap.data != null && snap.data!.trim().isNotEmpty;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Chip(
                                  avatar: Icon(
                                    hasKey
                                        ? Icons.check_circle_outline
                                        : Icons.key_off_outlined,
                                    size: 16,
                                  ),
                                  label: Text(
                                    l10n.bromActiveProviderLabel(
                                      cfg.activeProvider.displayName,
                                      cfg.activeModel,
                                    ),
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () => context.push('/settings/ai'),
                                  icon: const Icon(Icons.settings, size: 16),
                                  label: Text(l10n.bromConfigureAiAction),
                                ),
                              ],
                            ),
                            if (snap.connectionState == ConnectionState.done &&
                                !hasKey) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: colors.secondaryContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  l10n.bromNoKeyBanner,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: colors.onSecondaryContainer,
                                      ),
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.bromOneShotSectionTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: () => context.push('/brom/new?mode=campaign'),
                    icon: const Icon(Icons.explore_outlined, size: 18),
                    label: Text(l10n.bromCampaignNewButton),
                  ),
                  FilledButton.icon(
                    onPressed: () => context.push('/brom/new?mode=oneShot'),
                    icon: const Icon(Icons.auto_stories_outlined, size: 18),
                    label: Text(l10n.bromOneShotNewButton),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          adventuresAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) =>
                Card(child: ListTile(title: Text(l10n.commonErrorLoading))),
            data: (adventures) {
              if (adventures.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l10n.bromOneShotEmpty),
                  ),
                );
              }
              return Column(
                children: [
                  for (final adv in adventures)
                    Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              adv.status == AdventureStatus.completed
                              ? colors.secondaryContainer
                              : colors.tertiaryContainer,
                          foregroundColor:
                              adv.status == AdventureStatus.completed
                              ? colors.onSecondaryContainer
                              : colors.onTertiaryContainer,
                          child: const Icon(Icons.local_fire_department),
                        ),
                        title: Text(
                          adv.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${adv.mode == 'campaign' ? l10n.bromCampaignSessionBadge(adv.sessionNumber) : l10n.bromModeOneShot} · '
                          '${adv.status == AdventureStatus.completed ? l10n.bromOneShotCompletedBadge : l10n.bromOneShotActiveBadge} · '
                          '${l10n.bromOneShotTurnsLabel(adv.turnCount)}',
                        ),
                        trailing: IconButton(
                          tooltip: l10n.commonDelete,
                          onPressed: () => unawaited(
                            ref
                                .read(adventureRepositoryProvider)
                                .delete(adv.id),
                          ),
                          icon: const Icon(Icons.delete_outline, size: 18),
                        ),
                        onTap: () => context.push(
                          '/brom/adventure/${Uri.encodeComponent(adv.id)}',
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.bromAdvisorSectionTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: () => context.push('/brom/advisor/new'),
                icon: const Icon(Icons.add, size: 18),
                label: Text(l10n.bromAdvisorNewButton),
              ),
            ],
          ),
          const SizedBox(height: 8),
          threadsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) =>
                Card(child: ListTile(title: Text(l10n.commonErrorLoading))),
            data: (threads) {
              if (threads.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l10n.bromAdvisorEmpty),
                  ),
                );
              }
              return Column(
                children: [
                  for (final t in threads)
                    Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: colors.primaryContainer,
                          foregroundColor: colors.onPrimaryContainer,
                          child: const Icon(Icons.forum_outlined),
                        ),
                        title: Text(
                          t.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${DateFormat('dd/MM HH:mm').format(t.updatedAt)} · '
                          '${l10n.bromAdvisorTokensLabel(t.totalTokens)}',
                        ),
                        trailing: IconButton(
                          tooltip: l10n.commonDelete,
                          onPressed: () => unawaited(
                            ref.read(advisorRepositoryProvider).delete(t.id),
                          ),
                          icon: const Icon(Icons.delete_outline, size: 18),
                        ),
                        onTap: () => context.push(
                          '/brom/advisor/${Uri.encodeComponent(t.id)}',
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

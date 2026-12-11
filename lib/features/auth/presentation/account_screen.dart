import 'package:brom/app/providers.dart';
import 'package:brom/features/auth/presentation/widgets/cloud_auth_form.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Email/password Supabase Auth + bidirectional Postgres sync status screen.
class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  bool _signingOut = false;

  Future<void> _signOut() async {
    setState(() {
      _signingOut = true;
    });
    try {
      await ref.read(cloudAuthServiceProvider).signOut();
    } finally {
      if (mounted) {
        setState(() {
          _signingOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final user = ref.watch(cloudUserProvider).value;
    final syncState =
        ref.watch(cloudSyncControllerProvider).value ?? const CloudSyncState();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.accountTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (user == null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.cloud_off_outlined,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.accountGuestCardTitle,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(l10n.accountGuestCardBody),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            CloudAuthForm(
              secondaryActionBuilder: (context, submitting) {
                return OutlinedButton(
                  onPressed: submitting
                      ? null
                      : () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/');
                          }
                        },
                  child: Text(l10n.accountContinueOfflineAction),
                );
              },
            ),
          ] else ...[
            Card(
              child: ListTile(
                leading: Icon(Icons.cloud_done_outlined, color: colors.primary),
                title: Text(l10n.accountSignedInAs(user.email)),
                subtitle: Text(
                  syncState.lastSyncedAt == null
                      ? l10n.accountLastSyncNever
                      : l10n.accountLastSyncAt(
                          DateFormat(
                            'dd/MM/yyyy HH:mm',
                          ).format(syncState.lastSyncedAt!.toLocal()),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.accountSyncSectionTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (syncState.lastError != null) ...[
                      Text(
                        l10n.accountSyncError(syncState.lastError!),
                        style: TextStyle(color: colors.error),
                      ),
                      const SizedBox(height: 12),
                    ] else if (syncState.lastReport != null) ...[
                      Text(
                        syncState.lastReport!.totalChanges == 0
                            ? l10n.accountSyncUpToDate
                            : l10n.accountSyncSuccessReport(
                                syncState.lastReport!.pushedCount,
                                syncState.lastReport!.pulledCount,
                                syncState.lastReport!.deletedCount,
                              ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    FilledButton.icon(
                      onPressed: syncState.isSyncing
                          ? null
                          : () => ref
                                .read(cloudSyncControllerProvider.notifier)
                                .syncNow(),
                      icon: syncState.isSyncing
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.sync),
                      label: Text(
                        syncState.isSyncing
                            ? l10n.accountSyncingLabel
                            : l10n.accountSyncNowAction,
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: (_signingOut || syncState.isSyncing)
                          ? null
                          : _signOut,
                      icon: const Icon(Icons.logout),
                      label: Text(l10n.accountSignOutAction),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.verified_user_outlined,
                color: colors.primary,
              ),
              title: Text(l10n.accountSecurityNote),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:brom/app/providers.dart';
import 'package:brom/features/export/presentation/backup_actions.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:content_model/content_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currentMode =
        ref.watch(themeModeControllerProvider).value ?? ThemeMode.system;
    final currentUnits =
        ref.watch(unitSystemControllerProvider).value ?? UnitSystem.metric;
    final cloudUser = ref.watch(cloudUserProvider).value;
    final lastBackupAt = ref.watch(lastBackupAtProvider).value;
    final backupStatusText = lastBackupAt == null
        ? l10n.settingsBackupNever
        : l10n.settingsBackupLastDate(
            DateFormat('dd/MM/yyyy HH:mm').format(lastBackupAt),
          );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: Icon(
                cloudUser == null
                    ? Icons.cloud_off_outlined
                    : Icons.cloud_done_outlined,
              ),
              title: Text(l10n.settingsAccountTile),
              subtitle: Text(
                cloudUser == null
                    ? l10n.settingsAccountSignedOutSubtitle
                    : l10n.settingsAccountSignedInSubtitle(cloudUser.email),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/settings/account'),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.settingsThemeSection,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: RadioGroup<ThemeMode>(
              groupValue: currentMode,
              onChanged: (mode) {
                if (mode != null) {
                  ref
                      .read(themeModeControllerProvider.notifier)
                      .setThemeMode(mode);
                }
              },
              child: Column(
                children: [
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.light,
                    title: Text(l10n.settingsThemeLight),
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.dark,
                    title: Text(l10n.settingsThemeDark),
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.system,
                    title: Text(l10n.settingsThemeSystem),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.settingsUnitsSection,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: RadioGroup<UnitSystem>(
              groupValue: currentUnits,
              onChanged: (system) {
                if (system != null) {
                  ref
                      .read(unitSystemControllerProvider.notifier)
                      .setUnitSystem(system);
                }
              },
              child: Column(
                children: [
                  RadioListTile<UnitSystem>(
                    value: UnitSystem.metric,
                    title: Text(l10n.settingsUnitsMetric),
                  ),
                  RadioListTile<UnitSystem>(
                    value: UnitSystem.imperial,
                    title: Text(l10n.settingsUnitsImperial),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.vpn_key_outlined),
              title: Text(l10n.settingsAiTile),
              subtitle: Text(l10n.settingsAiTileSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/settings/ai'),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.settingsBackupSection,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.backup_outlined),
                  title: Text(l10n.settingsBackupExport),
                  subtitle: Text(backupStatusText),
                  onTap: () => exportFullBackupFlow(context, ref),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restore_outlined),
                  title: Text(l10n.settingsBackupRestore),
                  subtitle: Text(l10n.settingsBackupNoApiKeysNote),
                  onTap: () => pickAndRestoreBackupFlow(context, ref),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(l10n.settingsAboutTile),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/about'),
            ),
          ),
        ],
      ),
    );
  }
}

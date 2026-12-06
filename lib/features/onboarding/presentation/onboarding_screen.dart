import 'package:brom/app/providers.dart';
import 'package:brom/app/theme/brom_theme.dart';
import 'package:brom/features/sources/presentation/pack_import_helper.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Icon(
                  Icons.local_fire_department,
                  size: 64,
                  color: colors.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.onboardingTitle,
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.onboardingSubtitle,
                  style: BromTypography.narrative(context),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                _InfoCard(
                  icon: Icons.menu_book_outlined,
                  iconColor: colors.tertiary,
                  title: l10n.onboardingSrdTitle,
                  body: l10n.onboardingSrdBody,
                ),
                const SizedBox(height: 12),
                _InfoCard(
                  icon: Icons.inventory_2_outlined,
                  iconColor: colors.secondary,
                  title: l10n.onboardingPacksTitle,
                  body: l10n.onboardingPacksBody,
                ),
                const SizedBox(height: 12),
                _InfoCard(
                  icon: Icons.save_outlined,
                  iconColor: colors.primary,
                  title: l10n.onboardingBackupTitle,
                  body: l10n.onboardingBackupBody,
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: () => pickAndImportContentPack(context, ref),
                  icon: const Icon(Icons.upload_file),
                  label: Text(l10n.onboardingImportOptional),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () async {
                    await ref
                        .read(onboardingControllerProvider.notifier)
                        .completeOnboarding();
                    if (context.mounted) {
                      context.go('/');
                    }
                  },
                  child: Text(l10n.onboardingStart),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

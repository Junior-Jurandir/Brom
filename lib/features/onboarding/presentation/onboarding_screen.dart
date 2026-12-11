import 'package:brom/app/providers.dart';
import 'package:brom/app/theme/brom_theme.dart';
import 'package:brom/features/auth/presentation/widgets/cloud_auth_form.dart';
import 'package:brom/features/sources/presentation/pack_import_helper.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  bool _continuingAsGuest = false;

  Future<void> _finishOnboarding() async {
    await ref.read(onboardingControllerProvider.notifier).completeOnboarding();
    if (mounted) {
      context.go('/');
    }
  }

  Future<void> _continueAsGuest() async {
    if (_continuingAsGuest) return;
    setState(() {
      _continuingAsGuest = true;
    });
    try {
      await _finishOnboarding();
    } finally {
      if (mounted) {
        setState(() {
          _continuingAsGuest = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  size: 56,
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
                CloudAuthForm(
                  onAuthenticated: _finishOnboarding,
                  secondaryActionBuilder: (context, submitting) {
                    final disabled = submitting || _continuingAsGuest;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Expanded(child: Divider()),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                l10n.onboardingOrDivider,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: colors.onSurfaceVariant),
                              ),
                            ),
                            const Expanded(child: Divider()),
                          ],
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: disabled ? null : _continueAsGuest,
                          icon: _continuingAsGuest
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.person_outline),
                          label: Text(l10n.onboardingContinueAsGuest),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.onboardingGuestHint,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    );
                  },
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
                  icon: Icons.cloud_sync_outlined,
                  iconColor: colors.primary,
                  title: l10n.onboardingBackupTitle,
                  body: l10n.onboardingBackupBody,
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => pickAndImportContentPack(context, ref),
                  icon: const Icon(Icons.upload_file),
                  label: Text(l10n.onboardingImportOptional),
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

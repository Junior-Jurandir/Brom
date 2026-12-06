import 'package:brom/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class CampaignsScreen extends StatelessWidget {
  const CampaignsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.campaignsTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.map_outlined,
                size: 56,
                color: Theme.of(context).colorScheme.tertiary,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.campaignsEmptyTitle,
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(l10n.campaignsEmptyBody, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

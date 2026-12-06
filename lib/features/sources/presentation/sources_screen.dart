import 'package:brom/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class SourcesScreen extends StatelessWidget {
  const SourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.sourcesTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: Icon(Icons.verified_outlined, color: colors.tertiary),
              title: Text(l10n.homeActiveSourcesSummary),
              subtitle: Text(l10n.sourcesSrdDescription),
              trailing: Chip(label: Text(l10n.sourcesBuiltInLabel)),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.sourcesImportHint,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

import 'package:brom/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class CompendiumScreen extends StatelessWidget {
  const CompendiumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.compendiumTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.compendiumTabSpells),
              Tab(text: l10n.compendiumTabItems),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _EmptyCompendiumTab(
              icon: Icons.auto_fix_high_outlined,
              message: l10n.compendiumSpellsEmptyBody,
            ),
            _EmptyCompendiumTab(
              icon: Icons.backpack_outlined,
              message: l10n.compendiumItemsEmptyBody,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCompendiumTab extends StatelessWidget {
  const _EmptyCompendiumTab({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 56,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

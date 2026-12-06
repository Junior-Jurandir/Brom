import 'package:brom/app/shell/app_shell.dart';
import 'package:brom/features/brom/presentation/brom_screen.dart';
import 'package:brom/features/campaigns/presentation/campaigns_screen.dart';
import 'package:brom/features/characters/presentation/characters_screen.dart';
import 'package:brom/features/compendium/presentation/compendium_screen.dart';
import 'package:brom/features/home/presentation/home_screen.dart';
import 'package:brom/features/settings/presentation/about_screen.dart';
import 'package:brom/features/settings/presentation/settings_screen.dart';
import 'package:brom/features/sources/presentation/sources_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter() {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/characters',
                builder: (context, state) => const CharactersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/compendium',
                builder: (context, state) => const CompendiumScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/campaigns',
                builder: (context, state) => const CampaignsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/brom',
                builder: (context, state) => const BromScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/sources',
        builder: (context, state) => const SourcesScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/about',
        builder: (context, state) => const AboutScreen(),
      ),
    ],
  );
}

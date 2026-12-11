import 'package:brom/app/providers.dart';
import 'package:brom/app/shell/app_shell.dart';
import 'package:brom/features/auth/presentation/account_screen.dart';
import 'package:brom/features/brom/presentation/adventure_table_screen.dart';
import 'package:brom/features/brom/presentation/advisor_chat_screen.dart';
import 'package:brom/features/brom/presentation/brom_memory_screen.dart';
import 'package:brom/features/brom/presentation/brom_screen.dart';
import 'package:brom/features/brom/presentation/session_zero_screen.dart';
import 'package:brom/features/campaigns/presentation/campaign_detail_screen.dart';
import 'package:brom/features/campaigns/presentation/campaign_editor_screen.dart';
import 'package:brom/features/campaigns/presentation/campaigns_screen.dart';
import 'package:brom/features/campaigns/presentation/reference_character_screen.dart';
import 'package:brom/features/characters/presentation/character_builder_screen.dart';
import 'package:brom/features/characters/presentation/character_sheet_screen.dart';
import 'package:brom/features/characters/presentation/characters_screen.dart';
import 'package:brom/features/characters/presentation/level_up_screen.dart';
import 'package:brom/features/compendium/presentation/compendium_screen.dart';
import 'package:brom/features/compendium/presentation/item_detail_screen.dart';
import 'package:brom/features/compendium/presentation/item_editor_screen.dart';
import 'package:brom/features/compendium/presentation/spell_detail_screen.dart';
import 'package:brom/features/compendium/presentation/spell_editor_screen.dart';
import 'package:brom/features/home/presentation/home_screen.dart';
import 'package:brom/features/onboarding/presentation/onboarding_screen.dart';
import 'package:brom/features/settings/presentation/about_screen.dart';
import 'package:brom/features/settings/presentation/ai_settings_screen.dart';
import 'package:brom/features/settings/presentation/settings_screen.dart';
import 'package:brom/features/sources/presentation/sources_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter(WidgetRef ref, {required Listenable refreshListenable}) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final onboardingState = ref.read(onboardingControllerProvider);
      if (onboardingState.isLoading) return null;
      final completed = onboardingState.value ?? false;
      final atOnboarding = state.matchedLocation == '/onboarding';
      if (!completed && !atOnboarding) return '/onboarding';
      if (completed && atOnboarding) return '/';
      return null;
    },
    routes: [
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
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
        path: '/settings/ai',
        builder: (context, state) => const AiSettingsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/settings/account',
        builder: (context, state) => const AccountScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/brom/new',
        builder: (context, state) => SessionZeroScreen(
          initialCharacterId: state.uri.queryParameters['characterId'],
          initialMode: state.uri.queryParameters['mode'] ?? 'oneShot',
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/brom/adventure/:adventureId',
        builder: (context, state) => AdventureTableScreen(
          adventureId: Uri.decodeComponent(
            state.pathParameters['adventureId']!,
          ),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/brom/memory/:scopeId',
        builder: (context, state) => BromMemoryScreen(
          scopeId: Uri.decodeComponent(state.pathParameters['scopeId']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/brom/advisor/new',
        builder: (context, state) => AdvisorChatScreen(
          initialCharacterId: state.uri.queryParameters['characterId'],
          initialCampaignId: state.uri.queryParameters['campaignId'],
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/brom/advisor/:threadId',
        builder: (context, state) => AdvisorChatScreen(
          threadId: Uri.decodeComponent(state.pathParameters['threadId']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/about',
        builder: (context, state) => const AboutScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/campaigns/new',
        builder: (context, state) => const CampaignEditorScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/campaigns/:campaignId',
        builder: (context, state) => CampaignDetailScreen(
          campaignId: Uri.decodeComponent(state.pathParameters['campaignId']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/campaigns/:campaignId/edit',
        builder: (context, state) => CampaignEditorScreen(
          campaignId: Uri.decodeComponent(state.pathParameters['campaignId']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/campaigns/:campaignId/reference/:characterId',
        builder: (context, state) => ReferenceCharacterScreen(
          campaignId: Uri.decodeComponent(state.pathParameters['campaignId']!),
          characterId: Uri.decodeComponent(
            state.pathParameters['characterId']!,
          ),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/characters/new',
        builder: (context, state) => const CharacterBuilderScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/characters/:characterId',
        builder: (context, state) => CharacterSheetScreen(
          characterId: Uri.decodeComponent(
            state.pathParameters['characterId']!,
          ),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/characters/:characterId/level-up',
        builder: (context, state) => LevelUpScreen(
          characterId: Uri.decodeComponent(
            state.pathParameters['characterId']!,
          ),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/compendium/spells/new',
        builder: (context, state) => const SpellEditorScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/compendium/spells/:spellId',
        builder: (context, state) => SpellDetailScreen(
          spellId: Uri.decodeComponent(state.pathParameters['spellId']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/compendium/spells/:spellId/edit',
        builder: (context, state) => SpellEditorScreen(
          spellId: Uri.decodeComponent(state.pathParameters['spellId']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/compendium/items/new',
        builder: (context, state) => const ItemEditorScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/compendium/items/:itemId',
        builder: (context, state) => ItemDetailScreen(
          itemId: Uri.decodeComponent(state.pathParameters['itemId']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/compendium/items/:itemId/edit',
        builder: (context, state) => ItemEditorScreen(
          itemId: Uri.decodeComponent(state.pathParameters['itemId']!),
        ),
      ),
    ],
  );
}

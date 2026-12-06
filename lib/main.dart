import 'package:brom/app/providers.dart';
import 'package:brom/app/router.dart';
import 'package:brom/app/theme/brom_theme.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: BromApp()));
}

class BromApp extends ConsumerStatefulWidget {
  const BromApp({super.key});

  @override
  ConsumerState<BromApp> createState() => _BromAppState();
}

class _BromAppState extends ConsumerState<BromApp> {
  final ValueNotifier<int> _routerRefresh = ValueNotifier<int>(0);
  late final GoRouter _router = createRouter(
    ref,
    refreshListenable: _routerRefresh,
  );

  @override
  void dispose() {
    _router.dispose();
    _routerRefresh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(onboardingControllerProvider, (_, _) {
      _routerRefresh.value++;
    });

    final themeMode =
        ref.watch(themeModeControllerProvider).value ?? ThemeMode.system;

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: BromTheme.light(),
      darkTheme: BromTheme.dark(),
      themeMode: themeMode,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      routerConfig: _router,
    );
  }
}

import 'package:brom/app/providers.dart';
import 'package:brom/data/content/content_repository.dart';
import 'package:brom/data/db/app_database.dart';
import 'package:brom/main.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'completes onboarding, browses SRD compendium, and persists settings',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await tester.runAsync(() => ContentRepository(db).ensureSeeded());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            contentSeedProvider.overrideWith((ref) async {}),
          ],
          child: const BromApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Onboarding screen appears on first launch
      expect(find.text('Bem-vindo ao Brom'), findsOneWidget);
      expect(find.text('Entrar e sincronizar'), findsOneWidget);
      final guestBtn = find.text('Continuar como convidado');
      expect(guestBtn, findsOneWidget);
      await tester.scrollUntilVisible(
        guestBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(guestBtn);
      await tester.pumpAndSettle();

      // 5 main destinations in pt-BR
      expect(find.text('Início'), findsOneWidget);
      expect(find.text('Personagens'), findsOneWidget);
      expect(find.text('Compêndio'), findsOneWidget);
      expect(find.text('Campanhas'), findsOneWidget);
      expect(find.text('Brom'), findsAtLeastNWidgets(1));

      // Open Compêndio, search "Bola de Fogo", and open detail
      await tester.tap(find.text('Compêndio'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Magias'), findsOneWidget);
      expect(find.text('Itens'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'bola de fogo');
      await tester.pumpAndSettle();
      expect(find.text('Bola de Fogo'), findsOneWidget);

      await tester.tap(find.text('Bola de Fogo'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('3º Círculo'), findsOneWidget);

      // Go back to Compêndio and check Itens tab
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Itens'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();

      // Return to Início and open Configurações
      await tester.tap(find.text('Início'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Configurações'));
      await tester.pumpAndSettle();

      final darkOption = find.text('Escuro (Noite)');
      await tester.scrollUntilVisible(
        darkOption,
        150,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(darkOption);
      await tester.pumpAndSettle();
      final imperialOption = find.text('Imperial (5 ft / 1 lb)');
      await tester.scrollUntilVisible(
        imperialOption,
        150,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(imperialOption);
      await tester.pumpAndSettle();

      final savedTheme = await tester.runAsync(
        () => db.getSetting('theme_mode'),
      );
      final savedUnits = await tester.runAsync(
        () => db.getSetting('unit_system'),
      );
      expect(savedTheme, 'dark');
      expect(savedUnits, 'imperial');

      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, ThemeMode.dark);

      // Flush Drift StreamQueryStore cleanup timers before closing the DB.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    },
  );
}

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
    'creates a level-1 character through builder, saves, opens sheet, and shows AC breakdown',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await tester.runAsync(() async {
        await ContentRepository(db).ensureSeeded();
        await db.setSetting('onboarding_completed', 'true');
      });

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

      // Open Personagens tab and launch builder
      await tester.tap(find.text('Personagens'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Novo personagem').first);
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Passo 1 de 9 · Raça'), findsOneWidget);

      // Step 1 -> Step 2 (Classe)
      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();
      expect(find.text('Passo 2 de 9 · Classe'), findsOneWidget);

      // Step 2 -> Step 3 (Atributos)
      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();
      expect(find.text('Passo 3 de 9 · Atributos'), findsOneWidget);

      // Step 3 -> Step 4 (Antecedente)
      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();

      // Step 4 -> Step 5 (Proficiências)
      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();

      // Step 5 -> Step 6 (Equipamento)
      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();

      // Step 6 -> Step 7 (Magias)
      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();

      // Step 7 -> Step 8 (Detalhes): enter hero name
      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Thorin');
      await tester.pumpAndSettle();

      // Step 8 -> Step 9 (Revisão)
      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();
      expect(find.text('Thorin'), findsOneWidget);

      // Save character and land on CharacterSheetScreen
      await tester.tap(find.text('Salvar personagem'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 150)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Thorin'), findsOneWidget);
      expect(find.text('Combate'), findsOneWidget);

      // Tap CA stat chip to inspect breakdown sheet
      await tester.tap(find.text('CA'));
      await tester.pumpAndSettle();
      expect(find.text('Detalhamento de cálculo'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    },
  );

  testWidgets(
    'builder shows inline Dragonborn ancestry, Warlock subclass, custom bg, kit contents, expandable pt-BR spells and inventory accordion',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await tester.runAsync(() async {
        await ContentRepository(db).ensureSeeded();
        await db.setSetting('onboarding_completed', 'true');
      });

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

      await tester.tap(find.text('Personagens'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Novo personagem').first);
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();

      // Step 1: Select Draconato -> verify inline Ancestralidade Dracônica & pick Vermelho
      await tester.tap(find.text('Draconato'));
      await tester.pumpAndSettle();
      expect(find.text('Ancestralidade Dracônica'), findsOneWidget);
      final redChip = find.text('Vermelho · Ígneo (Cone de 4,5 m)');
      await tester.ensureVisible(redChip);
      await tester.pumpAndSettle();
      await tester.tap(redChip);
      await tester.pumpAndSettle();

      // Step 2: Select Bruxo -> verify inline Subclasse (Nível 1) appears
      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bruxo'));
      await tester.pumpAndSettle();
      expect(find.text('Subclasse (Nível 1)'), findsOneWidget);
      expect(find.text('O Ínfero'), findsOneWidget);

      // Step 3 -> Step 4 (Antecedente): verify Antecedente Personalizado option
      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();
      expect(find.text('Antecedente Personalizado (SRD 5.1)'), findsOneWidget);

      // Step 5 -> Step 6 (Equipamento): verify kit description preview
      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();
      final listScrollable = find.byType(Scrollable).last;
      await tester.scrollUntilVisible(
        find.text('(a) Kit de estudioso'),
        200,
        scrollable: listScrollable,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Contém:'), findsAtLeastNWidgets(1));

      // Step 7 (Magias): verify Bruxo banner & expand Raio Místico pt-BR description
      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('conhece 2 truque(s) e 2 magia(s) de 1º círculo'),
        findsOneWidget,
      );
      final eldritchBlast = find.text('Raio Místico');
      await tester.enterText(find.byType(TextField), 'Raio');
      await tester.pumpAndSettle();
      await tester.ensureVisible(eldritchBlast);
      await tester.pumpAndSettle();
      await tester.tap(eldritchBlast);
      await tester.pumpAndSettle();
      expect(find.textContaining('energia crepitante'), findsOneWidget);

      // Step 8 -> Step 9 -> Save & inspect Inventário accordion
      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Rhogar');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Salvar personagem'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 150)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Inventário'));
      await tester.pumpAndSettle();
      final kitAccordion = find.textContaining('Kit de Erudito');
      await tester.scrollUntilVisible(
        kitAccordion,
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(kitAccordion, findsOneWidget);
      await tester.tap(kitAccordion);
      await tester.pumpAndSettle();
      expect(find.textContaining('1× Livro'), findsAtLeastNWidgets(1));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    },
  );
}

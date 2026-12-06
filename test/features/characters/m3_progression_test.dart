import 'package:brom/app/providers.dart';
import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/data/content/content_repository.dart';
import 'package:brom/data/db/app_database.dart';
import 'package:brom/main.dart';
import 'package:content_model/content_model.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'levels Cleric 1 -> Cleric 3 / Wizard 2, enforces RF-MAG-020 Wizard spell filter, rolls skill, toggles condition, rests, and undoes level',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      late ContentIndex content;
      await tester.runAsync(() async {
        final contentRepo = ContentRepository(db);
        await contentRepo.ensureSeeded();
        await db.setSetting('onboarding_completed', 'true');
        content = await contentRepo.watchActiveContentIndex().first;

        final now = DateTime.utc(2026, 3, 10);
        final doc = CharacterDocument(
          id: 'aldric-m3',
          name: 'Aldric',
          raceRef: 'srd-5.1:race:human',
          backgroundRef: 'srd-5.1:background:acolyte',
          baseAbilities: const {
            Ability.str: 10,
            Ability.dex: 12,
            Ability.con: 14,
            Ability.intel: 14, // +1 = 15 (Wizard multiclass eligible)
            Ability.wis: 15, // +1 = 16 (Cleric multiclass eligible)
            Ability.cha: 8,
          },
          levels: const [ClassLevelEntry(classRef: 'srd-5.1:class:cleric')],
          subclasses: const {'srd-5.1:class:cleric': 'srd-5.1:subclass:life'},
          spells: const [
            CharacterSpellEntry(
              spellRef: 'srd-5.1:spell:bless',
              classRef: 'srd-5.1:class:cleric',
              prepared: true,
              alwaysPrepared: true,
            ),
          ],
          state: const CharacterState(hpCurrent: 10),
          createdAt: now,
          updatedAt: now,
        );
        await CharacterRepository(db)
            .save(doc, summary: buildCharacterSummary(doc, content));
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

      // Open Aldric from HomeScreen recent characters
      await tester.tap(find.text('Aldric'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();

      // Level up Cleric 1 -> 2 -> 3, then Wizard 1 -> 2
      Future<void> levelInto(String classNamePt, int expectedNextLvl) async {
        await tester.tap(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.byIcon(Icons.upgrade),
          ),
        );
        await tester.pumpAndSettle();
        final clsFinder = find.text(classNamePt);
        await tester.scrollUntilVisible(
          clsFinder,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(clsFinder);
        await tester.pumpAndSettle();
        await tester.tap(clsFinder);
        await tester.pumpAndSettle();
        final confirmFinder = find.text('Confirmar Nível $expectedNextLvl');
        await tester.scrollUntilVisible(
          confirmFinder,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(confirmFinder);
        await tester.pumpAndSettle();
        await tester.tap(confirmFinder);
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pumpAndSettle();
      }

      await levelInto('Clérigo', 2);
      await levelInto('Clérigo', 3);
      await levelInto('Mago', 4);
      await levelInto('Mago', 5);

      // Verify Cleric 3 / Wizard 2 spells tab & RF-MAG-020 Wizard 2 filter
      await tester.tap(find.text('Magias'));
      await tester.pumpAndSettle();
      final tabListScroll = find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('3º Círculo'),
        150,
        scrollable: tabListScroll,
      );
      expect(find.text('3º Círculo'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Arma Espiritual'),
        200,
        scrollable: tabListScroll,
      );
      expect(find.text('Arma Espiritual'), findsOneWidget); // Life Domain lvl 3

      await tester.scrollUntilVisible(
        find.text('Vincular magia'),
        -200,
        scrollable: tabListScroll,
      );
      await tester.ensureVisible(find.text('Vincular magia'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vincular magia'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mago').last);
      await tester.pumpAndSettle();
      // RF-MAG-020: Mago 2 can only link 0 & 1st circle (e.g. not Bola de Fogo 3rd)
      expect(find.text('Bola de Fogo'), findsNothing);
      Navigator.of(tester.element(find.text('Vincular magia (Mago)'))).pop();
      await tester.pumpAndSettle();

      // Roll a skill on Perícias tab
      await tester.tap(find.text('Perícias'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Arcanismo (INT)'));
      await tester.pumpAndSettle();
      expect(find.text('Rolar novamente'), findsOneWidget);
      Navigator.of(tester.element(find.text('Rolar novamente'))).pop();
      await tester.pumpAndSettle();

      // Toggle condition on Combate tab then clear via Long Rest
      await tester.tap(find.text('Combate'));
      await tester.pumpAndSettle();
      final pois = find.text('Envenenado');
      await tester.scrollUntilVisible(
        pois,
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(pois);
      await tester.pumpAndSettle();
      await tester.tap(pois);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Descanso Longo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Descanso Longo'));
      await tester.pumpAndSettle();
      expect(
        find.text('Descanso longo concluído: PV e espaços restaurados.'),
        findsOneWidget,
      );

      // Undo last level (Wizard 2 -> Wizard 1)
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Desfazer último nível'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmar'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Clérigo 3 / Mago 1'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    },
  );
}

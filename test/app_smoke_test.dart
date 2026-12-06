import 'package:brom/app/providers.dart';
import 'package:brom/data/db/app_database.dart';
import 'package:brom/main.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('renders 5 pt-BR tabs, navigates, and persists theme in Drift', (
    tester,
  ) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const BromApp(),
      ),
    );
    await tester.pumpAndSettle();

    // 5 main destinations in pt-BR
    expect(find.text('Início'), findsOneWidget);
    expect(find.text('Personagens'), findsOneWidget);
    expect(find.text('Compêndio'), findsOneWidget);
    expect(find.text('Campanhas'), findsOneWidget);
    expect(find.text('Brom'), findsAtLeastNWidgets(1));

    // Navigate to Compêndio and check sub-tabs
    await tester.tap(find.text('Compêndio'));
    await tester.pumpAndSettle();
    expect(find.text('Magias'), findsOneWidget);
    expect(find.text('Itens'), findsOneWidget);

    // Return to Início and open Configurações
    await tester.tap(find.text('Início'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Configurações'));
    await tester.pumpAndSettle();

    expect(find.text('Aparência'), findsOneWidget);
    await tester.tap(find.text('Escuro (Noite)'));
    await tester.pumpAndSettle();

    final saved = await db.getSetting('theme_mode');
    expect(saved, 'dark');

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);
  });
}

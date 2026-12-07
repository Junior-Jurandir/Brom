import 'dart:convert';
import 'dart:io';

import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/data/content/content_repository.dart';
import 'package:brom/data/db/app_database.dart';
import 'package:brom/features/export/backup_service.dart';
import 'package:brom/features/export/character_json_service.dart';
import 'package:brom/features/export/character_markdown_service.dart';
import 'package:brom/features/export/character_pdf_service.dart';
import 'package:content_model/content_model.dart';
import 'package:dnd_rules/dnd_rules.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late ContentRepository contentRepo;
  late CharacterRepository charRepo;
  late ContentIndex content;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    contentRepo = ContentRepository(db);
    charRepo = CharacterRepository(db);
    await contentRepo.ensureSeeded();
    content = await contentRepo.watchActiveContentIndex().first;
  });

  tearDown(() async {
    await db.close();
  });

  CharacterDocument buildSampleWizard({
    required String id,
    required String name,
    List<CharacterSpellEntry> extraSpells = const [],
    List<InventoryItemEntry> extraItems = const [],
  }) {
    final now = DateTime.utc(2026, 6, 1, 12, 0);
    return CharacterDocument(
      id: id,
      name: name,
      raceRef: 'srd-5.1:race:elf',
      subraceRef: 'srd-5.1:subrace:high-elf',
      backgroundRef: 'srd-5.1:background:acolyte',
      baseAbilities: const {
        Ability.str: 8,
        Ability.dex: 14,
        Ability.con: 13,
        Ability.intel: 15,
        Ability.wis: 12,
        Ability.cha: 10,
      },
      levels: const [
        ClassLevelEntry(
          classRef: 'srd-5.1:class:wizard',
          hpMethod: HpRollMethod.max,
        ),
      ],
      choices: const [
        CharacterChoice(
          origin: 'srd-5.1:class:wizard',
          key: 'skill',
          values: ['arcana', 'history'],
        ),
      ],
      spells: [
        const CharacterSpellEntry(
          spellRef: 'srd-5.1:spell:fire-bolt',
          classRef: 'srd-5.1:class:wizard',
          prepared: true,
        ),
        const CharacterSpellEntry(
          spellRef: 'srd-5.1:spell:mage-armor',
          classRef: 'srd-5.1:class:wizard',
          prepared: true,
          inSpellbook: true,
        ),
        ...extraSpells,
      ],
      inventory: [
        const InventoryItemEntry(
          id: 'inv-dagger',
          itemRef: 'srd-5.1:item:dagger',
          qty: 1,
          equipped: true,
          notes: 'Presente da academia',
        ),
        ...extraItems,
      ],
      currency: const Currency(gp: 15, sp: 5),
      state: const CharacterState(hpCurrent: 7),
      details: const CharacterDetails(
        alignment: Alignment.neutralGood,
        personalityTraits: 'Curiosa por tomos antigos.',
      ),
      notes: 'Familiar: coruja.',
      createdAt: now,
      updatedAt: now,
    );
  }

  test('RF-EXP-001/002: character JSON export -> delete -> import reproduces identical character and embedded custom content', () async {
    final customSpell = await contentRepo.saveCustomSpell(
      const SpellEntry(
        id: '',
        source: 'my-content',
        isCustom: true,
        name: LocalizedText({'pt-BR': 'Centelha de Brom'}),
        level: 1,
        school: SpellSchool.evocation,
        castingTime: CastingTime(amount: 1, unit: CastingTimeUnit.action),
        range: SpellRange(type: SpellRangeType.ranged, distanceFt: 30),
        components: SpellComponents(v: true, s: true),
        duration: SpellDuration(type: SpellDurationType.instant),
        classes: ['wizard'],
        description: LocalizedText({'pt-BR': 'Pequena centelha arcana.'}),
      ),
    );
    final customItem = await contentRepo.saveCustomItem(
      const ItemEntry(
        id: '',
        source: 'my-content',
        isCustom: true,
        name: LocalizedText({'pt-BR': 'Amuleto de Brasas'}),
        category: ItemCategory.wondrous,
        weightLb: 0.5,
        requiresAttunement: true,
        description: LocalizedText({'pt-BR': 'Guarda o calor da lareira.'}),
      ),
    );

    final refreshedContent = await contentRepo.watchActiveContentIndex().first;
    final original = buildSampleWizard(
      id: 'elara-roundtrip',
      name: 'Elara Vento-Prata',
      extraSpells: [
        CharacterSpellEntry(
          spellRef: customSpell.id,
          classRef: 'srd-5.1:class:wizard',
          prepared: true,
          inSpellbook: true,
        ),
      ],
      extraItems: [
        InventoryItemEntry(
          id: 'inv-amuleto',
          itemRef: customItem.id,
          qty: 1,
          attuned: true,
        ),
      ],
    );
    await charRepo.save(
      original,
      summary: buildCharacterSummary(original, refreshedContent),
    );

    final packs = await contentRepo.getAllPacks();
    final exportedJson = exportCharacterJson(
      original,
      installedPacks: packs,
      myCustomSpells: await contentRepo.getPackSpells(
        ContentRepository.myContentPackId,
      ),
      myCustomItems: await contentRepo.getPackItems(
        ContentRepository.myContentPackId,
      ),
    );

    // Delete character AND custom content, then re-import
    await charRepo.delete(original.id);
    await contentRepo.deleteCustomSpell(customSpell.id);
    await contentRepo.deleteCustomItem(customItem.id);
    expect(await charRepo.getById(original.id), isNull);

    final preview = parseCharacterImportJson(
      exportedJson,
      installedPackIds: {'srd-5.1'},
      existingCharacterIds: const {},
    );
    expect(preview.isValid, isTrue);
    expect(preview.missingPacks, isEmpty);
    expect(preview.embeddedSpells.length, 1);
    expect(preview.embeddedItems.length, 1);

    final restored = await applyCharacterImport(
      preview,
      characterRepo: charRepo,
      contentRepo: contentRepo,
      currentContent: content,
      replaceExistingIfConflict: true,
    );
    expect(restored.toJson(), original.toJson());
    expect(await contentRepo.getSpellById(customSpell.id), isNotNull);
    expect(await contentRepo.getItemById(customItem.id), isNotNull);
  });

  test('RNF-DAT-004 & RF-EXP-002: loads v1 golden fixture, rejects newer schema, handles conflicts & missing packs', () async {
    final fixtureRaw = File('test/fixtures/schemas/character_v1.bromchar.json')
        .readAsStringSync();

    final preview = parseCharacterImportJson(
      fixtureRaw,
      installedPackIds: {'srd-5.1'},
      existingCharacterIds: {'fixture-elara-v1'},
    );
    expect(preview.isValid, isTrue);
    expect(preview.hasIdConflict, isTrue);
    expect(preview.document!.name, 'Elara Vento-Prata');

    // Copy mode assigns new UUID and preserves existing character
    final copied = await applyCharacterImport(
      preview,
      characterRepo: charRepo,
      contentRepo: contentRepo,
      currentContent: content,
      replaceExistingIfConflict: false,
    );
    expect(copied.id, isNot('fixture-elara-v1'));
    expect(copied.name, 'Elara Vento-Prata (Importado)');

    // Missing pack warning preserves references
    final modified = jsonDecode(fixtureRaw) as Map<String, dynamic>;
    (modified['requiredPacks'] as List<dynamic>).add({
      'id': 'homebrew-dragon',
      'name': 'Dragões do Norte',
      'version': '1.0.0',
    });
    final missingPreview = parseCharacterImportJson(
      jsonEncode(modified),
      installedPackIds: {'srd-5.1'},
      existingCharacterIds: const {},
    );
    expect(missingPreview.isValid, isTrue);
    expect(
      missingPreview.missingPacks.map((p) => p.id),
      contains('homebrew-dragon'),
    );

    // Newer schema rejection
    final futureSchema = jsonDecode(fixtureRaw) as Map<String, dynamic>;
    futureSchema['schemaVersion'] = 99;
    final futurePreview = parseCharacterImportJson(
      jsonEncode(futureSchema),
      installedPackIds: {'srd-5.1'},
      existingCharacterIds: const {},
    );
    expect(futurePreview.isValid, isFalse);
    expect(futurePreview.errors.first, contains('99'));
  });

  test('RF-EXP-003: Markdown export uses pt-BR glossary terms', () {
    final doc = buildSampleWizard(id: 'elara-md', name: 'Elara Vento-Prata');
    final sheet = computeSheet(doc, content);
    final md = exportCharacterMarkdown(
      doc,
      sheet,
      content,
      unitSystem: UnitSystem.metric,
    );

    expect(md, contains('# Elara Vento-Prata'));
    expect(md, contains('## Atributos e Salvaguardas'));
    expect(md, contains('| FOR | 8 | -1 | -1 |'));
    expect(md, contains('**Arcanismo'));
    expect(md, contains('## Ataques'));
    expect(md, contains('## Conjuração'));
    expect(md, contains('1º Círculo'));
    expect(md, contains('Adaga'));
  });

  test('RF-EXP-004 & ADR 0006: PDF generator produces 2 pages for fighter and 3 pages for caster', () async {
    final fonts = await CharacterPdfFonts.loadFromBundle();

    final fighter = CharacterDocument(
      id: 'borin-pdf',
      name: 'Borin Ferroforte',
      raceRef: 'srd-5.1:race:dwarf',
      subraceRef: 'srd-5.1:subrace:hill-dwarf',
      backgroundRef: 'srd-5.1:background:acolyte',
      baseAbilities: const {
        Ability.str: 15,
        Ability.dex: 10,
        Ability.con: 14,
        Ability.intel: 8,
        Ability.wis: 13,
        Ability.cha: 10,
      },
      levels: const [
        ClassLevelEntry(
          classRef: 'srd-5.1:class:fighter',
          hpMethod: HpRollMethod.max,
        ),
      ],
      state: const CharacterState(hpCurrent: 14),
      createdAt: DateTime.utc(2026, 6, 1),
      updatedAt: DateTime.utc(2026, 6, 1),
    );
    final fighterPdf = await CharacterPdfService.generate(
      CharacterPdfInput.fromCharacter(
        doc: fighter,
        sheet: computeSheet(fighter, content),
        content: content,
        unitSystem: UnitSystem.metric,
      ),
      fonts,
    );
    final fighterHeader = utf8.decode(
      fighterPdf.sublist(0, 5),
      allowMalformed: true,
    );
    expect(fighterHeader, '%PDF-');
    final fighterPages = RegExp(r'/Type\s*/Page\b')
        .allMatches(latin1.decode(fighterPdf, allowInvalid: true))
        .length;
    expect(fighterPages, 2);

    final wizard = buildSampleWizard(
      id: 'elara-pdf',
      name: 'Elara Vento-Prata',
    );
    final wizardPdf = await CharacterPdfService.generate(
      CharacterPdfInput.fromCharacter(
        doc: wizard,
        sheet: computeSheet(wizard, content),
        content: content,
        unitSystem: UnitSystem.metric,
      ),
      fonts,
    );
    final wizardPages = RegExp(r'/Type\s*/Page\b')
        .allMatches(latin1.decode(wizardPdf, allowInvalid: true))
        .length;
    expect(wizardPages, greaterThanOrEqualTo(3));
  });

  test('RF-FNT-003: exportMyContentPackJson builds a valid re-importable .brompack.json', () async {
    await contentRepo.saveCustomSpell(
      const SpellEntry(
        id: '',
        source: 'my-content',
        isCustom: true,
        name: LocalizedText({'pt-BR': 'Toque de Geada'}),
        level: 0,
        school: SpellSchool.evocation,
        castingTime: CastingTime(amount: 1, unit: CastingTimeUnit.action),
        range: SpellRange(type: SpellRangeType.touch),
        components: SpellComponents(v: true, s: true),
        duration: SpellDuration(type: SpellDurationType.instant),
        classes: ['wizard'],
        description: LocalizedText({'pt-BR': 'Dano gélido ao toque.'}),
      ),
    );

    final rawPack = await contentRepo.exportMyContentPackJson(
      packId: 'mesa-do-norte',
      packName: 'Mesa do Norte',
      version: '1.0.0',
    );
    final validation = ContentPackValidator.validateRawJson(rawPack);
    expect(validation.isValid, isTrue);
    expect(validation.document!.spells.length, 1);
    expect(validation.document!.spells.first.id, startsWith('mesa-do-norte:'));

    final outcome = await contentRepo.importPackJson(rawPack);
    expect(outcome.isSuccess, isTrue);
  });

  test('RF-EXP-006/007 & RNF-SEG-002: full backup export, replace/merge restore without API keys, and reminder logic', () async {
    final backupService = BackupService(db, contentRepo, charRepo);

    final doc = buildSampleWizard(id: 'backup-hero-1', name: 'Kaelen Lâmina');
    await charRepo.save(doc, summary: buildCharacterSummary(doc, content));
    await db.setSetting('theme_mode', 'dark');

    // Reminder shows on Web before first backup
    expect(await backupService.shouldShowBackupReminder(isWeb: true), isTrue);

    final backupRaw = await backupService.exportBackupJson();
    expect(backupRaw, isNot(contains('apiKey')));
    expect(backupRaw, isNot(contains('groq')));
    expect(await backupService.shouldShowBackupReminder(isWeb: true), isFalse);

    final parsed = BackupService.parseBackupJson(backupRaw);
    expect(parsed.isValid, isTrue);
    expect(parsed.document!.characters.length, 1);

    // Update local character with newer timestamp and merge -> newer stays
    final newer = doc.copyWith(
      name: 'Kaelen Atualizado',
      updatedAt: DateTime.utc(2026, 6, 2),
    );
    await charRepo.save(newer, summary: buildCharacterSummary(newer, content));

    final mergeReport = await backupService.restoreBackup(
      parsed.document!,
      mode: BackupRestoreMode.mergeByUuid,
    );
    expect(mergeReport.charactersSkipped, 1);
    expect((await charRepo.getById(doc.id))!.name, 'Kaelen Atualizado');

    // ReplaceAll restores snapshot cleanly and preserves built-in srd-5.1
    final replaceReport = await backupService.restoreBackup(
      parsed.document!,
      mode: BackupRestoreMode.replaceAll,
    );
    expect(replaceReport.charactersAdded, 1);
    expect((await charRepo.getById(doc.id))!.name, 'Kaelen Lâmina');
    final packsAfter = await contentRepo.getAllPacks();
    expect(packsAfter.any((p) => p.id == 'srd-5.1'), isTrue);

    // Reminder snooze suppresses for 7 days and returns after 7 days + change
    final day0 = DateTime.utc(2026, 7, 1);
    await db.setSetting(lastBackupSettingKey, day0.toIso8601String());
    await db.setSetting(
      CharacterRepository.lastLocalChangeSettingKey,
      day0.add(const Duration(days: 1)).toIso8601String(),
    );
    expect(
      await backupService.shouldShowBackupReminder(
        isWeb: false,
        now: day0.add(const Duration(days: 8)),
      ),
      isTrue,
    );
    await backupService.dismissReminder(now: day0.add(const Duration(days: 8)));
    expect(
      await backupService.shouldShowBackupReminder(
        isWeb: false,
        now: day0.add(const Duration(days: 9)),
      ),
      isFalse,
    );
  });
}

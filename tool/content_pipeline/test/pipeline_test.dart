import 'dart:io';

import 'package:content_model/content_model.dart';
import 'package:content_pipeline/content_pipeline.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  group('HtmlSanitizer', () {
    test(
      'removes secret foundry-note blocks and converts UUID/damage tags',
      () {
        const html = '''
<p>Causa [[/damage 2d6 acid]]{2d6} de dano e @UUID[Compendium.dnd5e.rules.Item.x]{Cego}.</p>
<p><strong>Em Círculos Superiores.</strong> Aumenta em 1d6.</p>
<section class="secret foundry-note" id="secret-1"><p>Nota do Foundry</p></section>
''';
        final md = HtmlSanitizer.toMarkdown(html);
        expect(md, isNot(contains('Nota do Foundry')));
        expect(md, contains('Causa 2d6 de dano e Cego.'));

        final split = HtmlSanitizer.splitSpellHigherLevels(md);
        expect(split.description, 'Causa 2d6 de dano e Cego.');
        expect(split.higherLevels, 'Aumenta em 1d6.');
      },
    );

    test('strips script and style tags', () {
      const dirty = '<script>alert(1)</script><p>Seguro &amp; limpo.</p>';
      expect(HtmlSanitizer.toMarkdown(dirty), 'Seguro & limpo.');
    });
  });

  group('SrdBuilder guardrails', () {
    test('rejects *24.json files', () {
      expect(
        () => SrdBuilder.assertNot2024File('compendium/dnd5e.spells24.json'),
        throwsArgumentError,
      );
      expect(
        () => SrdBuilder.assertNot2024File('compendium/dnd5e.spells.json'),
        returnsNormally,
      );
    });

    test('builds 9 SRD 5.1 races, 12 classes, 12 subclasses, 1 background', () {
      final repoRoot = Directory.current.path.endsWith('content_pipeline')
          ? Directory.current.parent.parent.path
          : Directory.current.path;
      final stats = SrdCharacterBuilder.build(
        seedDir: p.join(
          repoRoot,
          'tool',
          'content_pipeline',
          'seed',
          'srd-5.1',
        ),
        babeleDir: p.join(
          repoRoot,
          'referencias',
          'decito-dnd5e-pt-br',
          'compendium',
        ),
        guardNot2024: SrdBuilder.assertNot2024File,
      );

      expect(stats.racesTotal, 9);
      expect(stats.classesTotal, 12);
      expect(stats.subclassesTotal, 12);
      expect(stats.backgroundsTotal, greaterThanOrEqualTo(1));

      final dwarf = stats.races.firstWhere((r) => r.id == 'srd-5.1:race:dwarf');
      expect(
        dwarf.traits.expand((t) => t.effects).map((e) => e.kind),
        contains(FeatureEffectKind.heavyArmorSpeedIgnore),
      );
      final barbarian = stats.classes.firstWhere(
        (c) => c.id == 'srd-5.1:class:barbarian',
      );
      expect(
        barbarian.featuresByLevel[1]!
            .expand((f) => f.effects)
            .map((e) => e.formula),
        contains('10 + dex + con'),
      );
    });
  });
}

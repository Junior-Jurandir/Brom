import 'package:content_pipeline/content_pipeline.dart';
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
  });
}

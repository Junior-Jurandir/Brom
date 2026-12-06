import 'package:content_model/content_model.dart';
import 'package:test/test.dart';

void main() {
  group('ContentRef', () {
    test('parses and serializes valid id', () {
      final ref = ContentRef.parse('srd-5.1:spell:fireball');
      expect(ref.packId, 'srd-5.1');
      expect(ref.type, 'spell');
      expect(ref.slug, 'fireball');
      expect(ref.toJson(), 'srd-5.1:spell:fireball');
    });

    test('throws FormatException on invalid id', () {
      expect(() => ContentRef.parse('invalid-id'), throwsFormatException);
      expect(() => ContentRef.parse('srd:spell:'), throwsFormatException);
    });

    test('slugifies English names deterministically', () {
      expect(ContentRef.slugify('Acid (vial)'), 'acid-vial');
      expect(ContentRef.slugify("Artificer's Lore"), 'artificer-s-lore');
    });
  });

  group('LocalizedText', () {
    test('prefers pt-BR and falls back to en with flag', () {
      const both = LocalizedText({'en': 'Fireball', 'pt-BR': 'Bola de Fogo'});
      final resolvedBoth = both.resolve();
      expect(resolvedBoth.text, 'Bola de Fogo');
      expect(resolvedBoth.isFallback, isFalse);

      const englishOnly = LocalizedText({'en': 'Aboleth'});
      final resolvedFallback = englishOnly.resolve();
      expect(resolvedFallback.text, 'Aboleth');
      expect(resolvedFallback.isFallback, isTrue);
    });
  });

  group('Currency', () {
    test('round-trip JSON and SRD conversions', () {
      const pouch = Currency(cp: 25, sp: 10, ep: 1, gp: 15, pp: 2);
      final json = pouch.toJson();
      final decoded = Currency.fromJson(json);

      expect(decoded, pouch);
      // 25 + 100 + 50 + 1500 + 2000 = 3675 cp
      expect(decoded.totalCp, 3675);
      // 53 coins / 50 = 1.06 lb (SRD 5.1, Equipment: Coinage)
      expect(decoded.weightLb, closeTo(1.06, 0.0001));
    });
  });
}

/// Sanitizes Foundry VTT Babele HTML descriptions into clean restricted Markdown.
class HtmlSanitizer {
  const HtmlSanitizer._();

  static final RegExp _secretSectionPattern = RegExp(
    r'<section\b[^>]*class="[^"]*secret[^"]*"[^>]*>[\s\S]*?</section>',
    caseSensitive: false,
  );
  static final RegExp _scriptStylePattern = RegExp(
    r'<(script|style)\b[^>]*>[\s\S]*?</\1>',
    caseSensitive: false,
  );
  static final RegExp _uuidPattern = RegExp(
    r'@(?:UUID|Compendium|Embed)\[[^\]]*\]\{([^}]*)\}',
    caseSensitive: false,
  );
  static final RegExp _inlineRollWithLabelPattern = RegExp(
    r'\[\[/(?:r|roll|damage|check|save|heal)[^\]]*\]\]\{([^}]*)\}',
    caseSensitive: false,
  );
  static final RegExp _inlineRollBarePattern = RegExp(
    r'\[\[/(?:r|roll|damage|check|save|heal)\s+([^\]]+?)\]\]',
    caseSensitive: false,
  );
  static final RegExp _genericTagPattern = RegExp(r'<[^>]+>');
  static final RegExp _multiBlankLinePattern = RegExp(r'\n{3,}');

  /// Converts Foundry Babele HTML into safe, readable Markdown.
  static String toMarkdown(String rawHtml) {
    if (rawHtml.trim().isEmpty) return '';

    var text = rawHtml.replaceAll('\r\n', '\n');

    // 1. Strip Foundry GM-only secrets and script/style blocks.
    text = text.replaceAll(_secretSectionPattern, '');
    text = text.replaceAll(_scriptStylePattern, '');

    // 2. Replace Foundry @UUID[...] and inline [[/...]] roll macros.
    text = text.replaceAllMapped(_uuidPattern, (m) => m.group(1) ?? '');
    text = text.replaceAllMapped(
      _inlineRollWithLabelPattern,
      (m) => m.group(1) ?? '',
    );
    text = text.replaceAllMapped(
      _inlineRollBarePattern,
      (m) => (m.group(1) ?? '').trim(),
    );

    // 3. Convert common HTML formatting tags to Markdown.
    text = text.replaceAllMapped(
      RegExp(r'<h[1-6]\b[^>]*>([\s\S]*?)</h[1-6]>', caseSensitive: false),
      (m) => '\n\n### ${(m.group(1) ?? '').trim()}\n\n',
    );
    text = text.replaceAllMapped(
      RegExp(
        r'<(?:strong|b)\b[^>]*>([\s\S]*?)</(?:strong|b)>',
        caseSensitive: false,
      ),
      (m) => '**${(m.group(1) ?? '').trim()}**',
    );
    text = text.replaceAllMapped(
      RegExp(r'<(?:em|i)\b[^>]*>([\s\S]*?)</(?:em|i)>', caseSensitive: false),
      (m) => '*${(m.group(1) ?? '').trim()}*',
    );

    // Tables: turn cells into " | " separated rows.
    text = text.replaceAllMapped(
      RegExp(r'<tr\b[^>]*>([\s\S]*?)</tr>', caseSensitive: false),
      (m) {
        final rowContent = m.group(1) ?? '';
        final cells =
            RegExp(r'<t[hd]\b[^>]*>([\s\S]*?)</t[hd]>', caseSensitive: false)
                .allMatches(rowContent)
                .map(
                  (c) =>
                      (c.group(1) ?? '').replaceAll(RegExp(r'\s+'), ' ').trim(),
                )
                .where((c) => c.isNotEmpty)
                .toList();
        if (cells.isEmpty) return '';
        return '\n| ${cells.join(' | ')} |';
      },
    );

    text = text.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n');
    text = text.replaceAllMapped(
      RegExp(r'<li\b[^>]*>([\s\S]*?)</li>', caseSensitive: false),
      (m) => '\n- ${(m.group(1) ?? '').trim()}',
    );
    text = text.replaceAll(
      RegExp(
        r'</(?:p|div|ul|ol|table|thead|tbody|blockquote)>',
        caseSensitive: false,
      ),
      '\n\n',
    );

    // 4. Strip any remaining HTML tags, decode entities, and clean Foundry EN unit brackets.
    text = text.replaceAll(_genericTagPattern, '');
    text = _decodeHtmlEntities(text);
    text = text.replaceAll(
      RegExp(
        r'\s*\[[^\]\n]*(?:ft\.?|foot|feet|mile|inch|pound|radius|cone|cube|line|sphere)[^\]\n]*\]',
        caseSensitive: false,
      ),
      '',
    );

    // 5. Clean whitespace per line while preserving paragraphs.
    final lines = text
        .split('\n')
        .map((l) => l.replaceAll(RegExp(r'[ \t]+'), ' ').trim())
        .toList();
    text = lines.join('\n').replaceAll(_multiBlankLinePattern, '\n\n').trim();
    return text;
  }

  /// Splits "Em Círculos Superiores." / "Em Níveis Superiores." from spell text.
  static ({String description, String? higherLevels}) splitSpellHigherLevels(
    String markdown,
  ) {
    final pattern = RegExp(
      r'\n*\*\*(?:Em C[iíï]rculos Superiores|Em N[ií]veis Superiores|At Higher Levels)\.?\*\*\s*',
      caseSensitive: false,
    );
    final match = pattern.firstMatch(markdown);
    if (match == null) {
      return (description: markdown, higherLevels: null);
    }
    final before = markdown.substring(0, match.start).trim();
    final after = markdown.substring(match.end).trim();
    return (description: before, higherLevels: after.isEmpty ? null : after);
  }

  static String _decodeHtmlEntities(String input) {
    return input
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll('&mdash;', '—')
        .replaceAll('&ndash;', '–')
        .replaceAll('&deg;', '°')
        .replaceAll('&times;', '×');
  }
}

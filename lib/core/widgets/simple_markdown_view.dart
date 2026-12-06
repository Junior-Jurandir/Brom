import 'package:brom/app/theme/brom_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Safe renderer for the restricted Markdown emitted by `HtmlSanitizer`.
class SimpleMarkdownView extends StatelessWidget {
  const SimpleMarkdownView({super.key, required this.data});

  final String data;

  @override
  Widget build(BuildContext context) {
    final blocks = data
        .replaceAll('\r\n', '\n')
        .split('\n\n')
        .map((b) => b.trim())
        .where((b) => b.isNotEmpty)
        .toList();

    final baseStyle = BromTypography.narrative(context);
    final headingStyle = Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.w700);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < blocks.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _buildBlock(context, blocks[i], baseStyle, headingStyle),
        ],
      ],
    );
  }

  Widget _buildBlock(
    BuildContext context,
    String block,
    TextStyle baseStyle,
    TextStyle? headingStyle,
  ) {
    if (block.startsWith('### ')) {
      return Text(block.substring(4).trim(), style: headingStyle);
    }

    final lines = block.split('\n');
    final isList = lines.every((l) => l.trimLeft().startsWith('- '));
    if (isList) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('•  ', style: baseStyle),
                  Expanded(
                    child: _RichInlineText(
                      line.trimLeft().substring(2),
                      style: baseStyle,
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    }

    return _RichInlineText(block, style: baseStyle);
  }
}

class _RichInlineText extends StatelessWidget {
  const _RichInlineText(this.text, {required this.style});

  final String text;
  final TextStyle style;

  static final RegExp _tokenPattern = RegExp(r'(\*\*[^*]+\*\*|\*[^*]+\*)');

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    var cursor = 0;
    for (final match in _tokenPattern.allMatches(text)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, match.start)));
      }
      final token = match.group(0)!;
      if (token.startsWith('**') && token.endsWith('**')) {
        spans.add(
          TextSpan(
            text: token.substring(2, token.length - 2),
            style: style.copyWith(fontWeight: FontWeight.w700),
          ),
        );
      } else if (token.startsWith('*') && token.endsWith('*')) {
        spans.add(
          TextSpan(
            text: token.substring(1, token.length - 1),
            style: style.copyWith(fontStyle: FontStyle.italic),
          ),
        );
      }
      cursor = match.end;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }

    return Text.rich(TextSpan(style: style, children: spans));
  }
}

import 'dart:convert';

import 'package:brom_ai/src/llm_provider.dart';

/// Parsed outcome for models operating in JSON-fallback mode (`06-brom-mestre-ia.md` §5).
class DualProtocolTurn {
  const DualProtocolTurn({
    required this.replyText,
    this.toolCalls = const [],
    this.suggestions = const [],
    this.isMalformedJson = false,
  });

  final String replyText;
  final List<LlmToolCall> toolCalls;
  final List<String> suggestions;
  final bool isMalformedJson;
}

/// Tolerant parser extracting structured JSON tool calls and suggestions from text.
class DualProtocolParser {
  const DualProtocolParser._();

  static DualProtocolTurn parse(String rawText) {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) {
      return const DualProtocolTurn(replyText: '');
    }

    final candidate = _extractJsonCandidate(trimmed);
    if (candidate == null) {
      // Plain conversational text (no JSON wrapper attempted).
      return DualProtocolTurn(replyText: trimmed);
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(candidate);
    } on FormatException {
      return DualProtocolTurn(replyText: trimmed, isMalformedJson: true);
    }

    if (decoded is! Map<String, Object?>) {
      return DualProtocolTurn(replyText: trimmed, isMalformedJson: true);
    }

    final reply =
        (decoded['reply'] as String?) ??
        (decoded['narration'] as String?) ??
        (decoded['message'] as String?) ??
        '';

    final rawCalls =
        (decoded['tool_calls'] as List<Object?>?) ??
        (decoded['actions'] as List<Object?>?) ??
        const <Object?>[];

    final calls = <LlmToolCall>[];
    for (var i = 0; i < rawCalls.length; i++) {
      final item = rawCalls[i];
      if (item is! Map<String, Object?>) continue;
      final name = (item['tool'] as String?) ?? (item['name'] as String?) ?? '';
      if (name.isEmpty) continue;
      final argsRaw = item['args'] ?? item['arguments'];
      final args = argsRaw is Map<String, Object?>
          ? Map<String, Object?>.from(argsRaw)
          : const <String, Object?>{};
      calls.add(LlmToolCall(id: 'fallback_$i', name: name, arguments: args));
    }

    final suggestions = <String>[
      if (decoded['suggestions'] is List<Object?>)
        for (final s in decoded['suggestions']! as List<Object?>)
          if (s is String && s.trim().isNotEmpty) s.trim(),
    ];

    return DualProtocolTurn(
      replyText: reply.trim(),
      toolCalls: calls,
      suggestions: suggestions,
    );
  }

  static String? _extractJsonCandidate(String text) {
    final fenced = RegExp(
      r'```(?:json)?\s*([\s\S]*?)\s*```',
      caseSensitive: false,
    ).firstMatch(text);
    if (fenced != null) {
      return fenced.group(1)?.trim();
    }
    if (text.startsWith('{') && text.endsWith('}')) {
      return text;
    }
    if (text.startsWith('{') ||
        text.contains('"tool_calls"') ||
        text.contains('"actions"')) {
      final firstBrace = text.indexOf('{');
      final lastBrace = text.lastIndexOf('}');
      if (firstBrace >= 0 && lastBrace > firstBrace) {
        return text.substring(firstBrace, lastBrace + 1);
      }
      return text;
    }
    return null;
  }
}

import 'dart:math';

import 'package:brom_ai/src/llm_provider.dart';
import 'package:brom_ai/src/memory_models.dart';
import 'package:content_model/content_model.dart';

/// Offline deterministic keyword + recency retriever for campaign memory (`06-brom-mestre-ia.md` §6.3).
class MemoryManager {
  const MemoryManager._();

  static const Set<String> _stopWords = {
    'que',
    'para',
    'com',
    'uma',
    'uns',
    'umas',
    'das',
    'dos',
    'por',
    'mais',
    'como',
    'mas',
    'foi',
    'seu',
    'sua',
    'seus',
    'suas',
    'voce',
    'voces',
    'isso',
    'isto',
    'este',
    'esta',
    'esse',
    'essa',
    'pelo',
    'pela',
    'pelos',
    'pelas',
    'sobre',
    'entre',
    'ainda',
    'muito',
    'agora',
    'onde',
    'quando',
    'quem',
    'qual',
    'quais',
    'nao',
    'sim',
    'ele',
    'ela',
    'eles',
    'elas',
    'nos',
    'meu',
    'minha',
    'faco',
    'faz',
    'fazer',
    'tento',
    'tentar',
    'olho',
    'entro',
    'vou',
    'estao',
    'tem',
    'tinha',
  };

  /// Normalizes [text], splits words `>= 3` chars, and removes common pt-BR stopwords.
  static Set<String> extractQueryTerms(String text) {
    final norm = normalizeForSearch(text);
    if (norm.isEmpty) return const {};
    final tokens = norm.split(RegExp(r'[^a-z0-9]+'));
    final terms = <String>{};
    for (final t in tokens) {
      if (t.length < 3 || _stopWords.contains(t)) continue;
      terms.add(t);
    }
    return terms;
  }

  /// Scores a [MemoryEntry] by keyword/title/body overlap, session recency, and user-edit priority.
  static double scoreEntry(
    MemoryEntry entry, {
    required Set<String> queryTerms,
    required int currentSessionIndex,
  }) {
    var score = 0.0;

    final normKeywords = [
      for (final kw in entry.keywords) normalizeForSearch(kw),
    ];
    final titleTokens = extractQueryTerms(entry.title);
    final bodyTokens = extractQueryTerms(entry.body);

    for (final q in queryTerms) {
      for (final kw in normKeywords) {
        if (kw.isEmpty) continue;
        if (kw == q || kw.contains(q) || q.contains(kw)) {
          score += 3.0;
          break;
        }
      }
      if (titleTokens.any((t) => t == q || t.contains(q) || q.contains(t))) {
        score += 2.0;
      }
      if (bodyTokens.contains(q)) {
        score += 0.75;
      }
    }

    final sessionDistance = max(0, currentSessionIndex - entry.sessionIndex);
    score += 1.5 / (1 + sessionDistance);

    if (entry.editedByUser) {
      score += 0.6;
    }

    if (entry.kind == MemoryEntryKind.chronicle &&
        entry.sessionIndex >= currentSessionIndex - 1) {
      score += 1.0;
    }

    return score;
  }

  /// Selects top-[topK] relevant entries within [maxTokens] (~800 tokens budget).
  static List<MemoryEntry> selectRelevant(
    List<MemoryEntry> entries, {
    required String queryText,
    String sceneText = '',
    required int currentSessionIndex,
    int topK = 8,
    int maxTokens = 800,
  }) {
    if (entries.isEmpty) return const [];

    final queryTerms = {
      ...extractQueryTerms(queryText),
      ...extractQueryTerms(sceneText),
    };

    final scored = [
      for (final e in entries)
        (
          entry: e,
          score: scoreEntry(
            e,
            queryTerms: queryTerms,
            currentSessionIndex: currentSessionIndex,
          ),
        ),
    ];

    scored.sort((a, b) {
      final cmp = b.score.compareTo(a.score);
      if (cmp != 0) return cmp;
      final sessCmp = b.entry.sessionIndex.compareTo(a.entry.sessionIndex);
      if (sessCmp != 0) return sessCmp;
      return b.entry.updatedAt.compareTo(a.entry.updatedAt);
    });

    final selected = <MemoryEntry>[];
    var usedTokens = 0;
    for (final item in scored) {
      if (selected.length >= topK) break;
      final line = _formatLine(item.entry);
      final cost = estimateTokenCount(line);
      if (selected.isNotEmpty && usedTokens + cost > maxTokens) {
        continue;
      }
      selected.add(item.entry);
      usedTokens += cost;
    }
    return selected;
  }

  /// Formats [selected] entries into a compact Block 5 Markdown list.
  static String formatMemoryBlock(List<MemoryEntry> selected) {
    if (selected.isEmpty) return '';
    return [for (final e in selected) _formatLine(e)].join('\n');
  }

  static String _formatLine(MemoryEntry e) {
    final clippedBody = e.body.trim().length > 260
        ? '${e.body.trim().substring(0, 257)}...'
        : e.body.trim();
    return '- [${e.kind.ptBr} | Sessão ${e.sessionIndex}] ${e.title}: $clippedBody';
  }
}

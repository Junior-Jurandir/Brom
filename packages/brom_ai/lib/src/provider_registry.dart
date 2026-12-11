import 'package:brom_ai/src/anthropic_provider.dart';
import 'package:brom_ai/src/llm_provider.dart';
import 'package:brom_ai/src/openai_compatible_provider.dart';
import 'package:http/http.dart' as http;

/// Factory creating a concrete [LlmProvider] for [id].
LlmProvider createLlmProvider(LlmProviderId id, {http.Client? client}) {
  return switch (id) {
    LlmProviderId.groq => OpenAiCompatibleProvider(
      id: LlmProviderId.groq,
      client: client,
    ),
    LlmProviderId.huggingface => OpenAiCompatibleProvider(
      id: LlmProviderId.huggingface,
      client: client,
    ),
    LlmProviderId.anthropic => AnthropicProvider(client: client),
  };
}

/// Curated recommended models for [id] surfaced in Settings.
List<RecommendedModel> recommendedModelsFor(LlmProviderId id) =>
    createLlmProvider(id).recommendedModels;

const Map<LlmProviderId, Map<String, String>> _retiredModelReplacements = {
  LlmProviderId.groq: {
    'llama-3.3-70b-versatile': 'openai/gpt-oss-120b',
    'llama-3.1-8b-instant': 'openai/gpt-oss-20b',
    'qwen/qwen3-32b': 'qwen/qwen3.8-27b',
  },
};

/// Migrates known retired default model IDs for [id] to their active replacements.
String migrateRetiredModelId(LlmProviderId id, String modelId) {
  final trimmed = modelId.trim();
  return _retiredModelReplacements[id]?[trimmed] ?? trimmed;
}

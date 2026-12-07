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

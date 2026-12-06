/// Supported BYOK LLM providers for Brom.
enum LlmProviderId {
  groq('Groq', 'https://api.groq.com/openai/v1'),
  huggingface('Hugging Face', 'https://router.huggingface.co/v1'),
  anthropic('Anthropic', 'https://api.anthropic.com/v1');

  const LlmProviderId(this.displayName, this.baseUrl);

  final String displayName;
  final String baseUrl;
}

/// Role of a message sent to or received from an LLM provider.
enum LlmRole { system, user, assistant, tool }

/// Single chat message in a provider-agnostic format.
class LlmMessage {
  const LlmMessage({required this.role, required this.content});

  final LlmRole role;
  final String content;
}

/// Model metadata surfaced in Settings.
class RecommendedModel {
  const RecommendedModel({
    required this.id,
    required this.label,
    required this.supportsNativeTools,
  });

  final String id;
  final String label;
  final bool supportsNativeTools;
}

/// Request sent to an [LlmProvider].
class LlmRequest {
  const LlmRequest({
    required this.apiKey,
    required this.model,
    required this.messages,
    this.temperature = 0.7,
    this.maxOutputTokens = 1024,
  });

  final String apiKey;
  final String model;
  final List<LlmMessage> messages;
  final double temperature;
  final int maxOutputTokens;
}

/// Incremental streaming event from an [LlmProvider].
sealed class LlmStreamEvent {
  const LlmStreamEvent();
}

class LlmTextDelta extends LlmStreamEvent {
  const LlmTextDelta(this.delta);
  final String delta;
}

class LlmTurnCompleted extends LlmStreamEvent {
  const LlmTurnCompleted({
    required this.fullText,
    this.estimatedInputTokens = 0,
    this.estimatedOutputTokens = 0,
  });

  final String fullText;
  final int estimatedInputTokens;
  final int estimatedOutputTokens;
}

class LlmStreamError extends LlmStreamEvent {
  const LlmStreamError(this.failure);
  final LlmFailure failure;
}

/// Typed provider failure categories (01-arquitetura.md §8).
enum LlmFailureKind {
  rateLimited,
  invalidKey,
  providerUnavailable,
  contextTooLong,
  malformedResponse,
  corsOrNetworkBlocked,
}

class LlmFailure implements Exception {
  const LlmFailure(this.kind, this.message);

  final LlmFailureKind kind;
  final String message;

  @override
  String toString() => 'LlmFailure(${kind.name}): $message';
}

/// Non-streaming JSON response wrapper.
class LlmResponse {
  const LlmResponse({required this.text});
  final String text;
}

/// Result of a provider connection test in Settings.
class ConnectionCheck {
  const ConnectionCheck({required this.ok, required this.message});
  final bool ok;
  final String message;
}

/// Unified contract for BYOK LLM providers.
abstract interface class LlmProvider {
  LlmProviderId get id;
  List<RecommendedModel> get recommendedModels;
  Stream<LlmStreamEvent> streamTurn(LlmRequest request);
  Future<LlmResponse> generateJson(LlmRequest request);
  Future<ConnectionCheck> testConnection(String apiKey, String model);
}

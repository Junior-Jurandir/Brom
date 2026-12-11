import 'dart:convert';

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

/// JSON-Schema tool specification passed to native tool-calling models.
class LlmToolDefinition {
  const LlmToolDefinition({
    required this.name,
    required this.description,
    required this.parametersSchema,
  });

  final String name;
  final String description;
  final Map<String, Object?> parametersSchema;
}

/// Tool invocation requested by an LLM turn.
class LlmToolCall {
  const LlmToolCall({
    required this.id,
    required this.name,
    required this.arguments,
  });

  final String id;
  final String name;
  final Map<String, Object?> arguments;
}

/// Single chat message in a provider-agnostic format.
class LlmMessage {
  const LlmMessage({
    required this.role,
    required this.content,
    this.toolCallId,
    this.toolName,
    this.toolCalls = const [],
  });

  final LlmRole role;
  final String content;
  final String? toolCallId;
  final String? toolName;
  final List<LlmToolCall> toolCalls;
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
    this.tools = const [],
    this.useNativeTools = false,
  });

  final String apiKey;
  final String model;
  final List<LlmMessage> messages;
  final double temperature;
  final int maxOutputTokens;
  final List<LlmToolDefinition> tools;
  final bool useNativeTools;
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
    this.toolCalls = const [],
  });

  final String fullText;
  final int estimatedInputTokens;
  final int estimatedOutputTokens;
  final List<LlmToolCall> toolCalls;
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
  const LlmResponse({
    required this.text,
    this.estimatedInputTokens = 0,
    this.estimatedOutputTokens = 0,
    this.toolCalls = const [],
  });

  final String text;
  final int estimatedInputTokens;
  final int estimatedOutputTokens;
  final List<LlmToolCall> toolCalls;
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

/// Helper to estimate token count cleanly (~4 chars per token).
int estimateTokenCount(String text) => (text.length + 3) ~/ 4;

/// Extracts a concise, sanitized error detail from a provider JSON error body.
String? extractProviderErrorDetail(String body, {String? secretToRedact}) {
  final trimmed = body.trim();
  if (trimmed.isEmpty) return null;

  String? rawMessage;
  try {
    final decoded = jsonDecode(trimmed);
    if (decoded is Map<String, Object?>) {
      final err = decoded['error'];
      if (err is Map<String, Object?> && err['message'] is String) {
        rawMessage = err['message'] as String;
      } else if (err is String) {
        rawMessage = err;
      } else if (decoded['message'] is String) {
        rawMessage = decoded['message'] as String;
      }
    }
  } on FormatException {
    return null;
  }

  if (rawMessage == null) return null;
  var normalized = rawMessage.replaceAll(RegExp(r'\s+'), ' ').trim();
  final secret = secretToRedact?.trim();
  if (secret != null && secret.isNotEmpty) {
    normalized = normalized.replaceAll(secret, '[REDACTED]');
  }
  if (normalized.isEmpty) return null;
  if (normalized.length > 200) {
    return '${normalized.substring(0, 200)}…';
  }
  return normalized;
}

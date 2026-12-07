import 'dart:async';

import 'package:brom_ai/src/llm_provider.dart';

/// Deterministic in-memory provider used for automated tests without network.
class FakeLlmProvider implements LlmProvider {
  FakeLlmProvider({
    this.id = LlmProviderId.groq,
    List<String>? scriptedResponses,
    List<List<LlmToolCall>>? scriptedToolCalls,
    this.supportsNativeTools = false,
    this.chunkSize = 12,
  }) : _responses = List<String>.from(
         scriptedResponses ??
             const ['A brasa estala na lareira. O que você faz?'],
       ),
       _toolCalls = List<List<LlmToolCall>>.from(scriptedToolCalls ?? const []);

  @override
  final LlmProviderId id;

  final List<String> _responses;
  final List<List<LlmToolCall>> _toolCalls;
  final bool supportsNativeTools;
  final int chunkSize;
  int _cursor = 0;

  @override
  List<RecommendedModel> get recommendedModels => [
    RecommendedModel(
      id: 'fake-model-v1',
      label: 'Fake Model (Test)',
      supportsNativeTools: supportsNativeTools,
    ),
  ];

  (String, List<LlmToolCall>) _nextTurn() {
    final idx = _cursor;
    _cursor++;
    final text = _responses.isEmpty ? '' : _responses[idx % _responses.length];
    final calls = idx < _toolCalls.length
        ? _toolCalls[idx]
        : const <LlmToolCall>[];
    return (text, calls);
  }

  @override
  Stream<LlmStreamEvent> streamTurn(LlmRequest request) async* {
    if (request.apiKey.trim().isEmpty) {
      yield const LlmStreamError(
        LlmFailure(LlmFailureKind.invalidKey, 'API key is empty.'),
      );
      return;
    }

    final (full, calls) = _nextTurn();
    for (var i = 0; i < full.length; i += chunkSize) {
      final end = (i + chunkSize < full.length) ? i + chunkSize : full.length;
      yield LlmTextDelta(full.substring(i, end));
    }
    yield LlmTurnCompleted(
      fullText: full,
      estimatedInputTokens: request.messages.fold<int>(
        0,
        (sum, m) => sum + estimateTokenCount(m.content),
      ),
      estimatedOutputTokens: estimateTokenCount(full),
      toolCalls: calls,
    );
  }

  @override
  Future<LlmResponse> generateJson(LlmRequest request) async {
    if (request.apiKey.trim().isEmpty) {
      throw const LlmFailure(LlmFailureKind.invalidKey, 'API key is empty.');
    }
    final (full, calls) = _nextTurn();
    return LlmResponse(
      text: full,
      estimatedInputTokens: request.messages.fold<int>(
        0,
        (sum, m) => sum + estimateTokenCount(m.content),
      ),
      estimatedOutputTokens: estimateTokenCount(full),
      toolCalls: calls,
    );
  }

  @override
  Future<ConnectionCheck> testConnection(String apiKey, String model) async {
    if (apiKey.trim().isEmpty) {
      return const ConnectionCheck(ok: false, message: 'Chave vazia.');
    }
    return const ConnectionCheck(ok: true, message: 'OK (FakeLlmProvider)');
  }
}

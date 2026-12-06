import 'dart:async';

import 'package:brom_ai/src/llm_provider.dart';

/// Deterministic in-memory provider used for automated tests without network.
class FakeLlmProvider implements LlmProvider {
  FakeLlmProvider({
    this.id = LlmProviderId.groq,
    List<String>? scriptedResponses,
    this.chunkSize = 12,
  }) : _responses = List<String>.from(
         scriptedResponses ??
             const ['A brasa estala na lareira. O que você faz?'],
       );

  @override
  final LlmProviderId id;

  final List<String> _responses;
  final int chunkSize;
  int _cursor = 0;

  @override
  List<RecommendedModel> get recommendedModels => const [
    RecommendedModel(
      id: 'fake-model-v1',
      label: 'Fake Model (Test)',
      supportsNativeTools: false,
    ),
  ];

  String _nextResponse() {
    if (_responses.isEmpty) return '';
    final value = _responses[_cursor % _responses.length];
    _cursor++;
    return value;
  }

  @override
  Stream<LlmStreamEvent> streamTurn(LlmRequest request) async* {
    if (request.apiKey.trim().isEmpty) {
      yield const LlmStreamError(
        LlmFailure(LlmFailureKind.invalidKey, 'API key is empty.'),
      );
      return;
    }

    final full = _nextResponse();
    for (var i = 0; i < full.length; i += chunkSize) {
      final end = (i + chunkSize < full.length) ? i + chunkSize : full.length;
      yield LlmTextDelta(full.substring(i, end));
    }
    yield LlmTurnCompleted(
      fullText: full,
      estimatedInputTokens: request.messages.fold<int>(
        0,
        (sum, m) => sum + (m.content.length ~/ 4),
      ),
      estimatedOutputTokens: full.length ~/ 4,
    );
  }

  @override
  Future<LlmResponse> generateJson(LlmRequest request) async {
    return LlmResponse(text: _nextResponse());
  }

  @override
  Future<ConnectionCheck> testConnection(String apiKey, String model) async {
    if (apiKey.trim().isEmpty) {
      return const ConnectionCheck(ok: false, message: 'Chave vazia.');
    }
    return const ConnectionCheck(ok: true, message: 'OK (FakeLlmProvider)');
  }
}

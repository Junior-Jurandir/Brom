import 'package:brom_ai/brom_ai.dart';
import 'package:test/test.dart';

void main() {
  group('FakeLlmProvider', () {
    test('streams deltas deterministically and completes', () async {
      final provider = FakeLlmProvider(
        scriptedResponses: ['A porta range devagar. O que você faz?'],
        chunkSize: 10,
      );

      final events = await provider
          .streamTurn(
            const LlmRequest(
              apiKey: 'test-key',
              model: 'fake-model-v1',
              messages: [
                LlmMessage(role: LlmRole.user, content: 'Abro a porta.'),
              ],
            ),
          )
          .toList();

      final deltas = events
          .whereType<LlmTextDelta>()
          .map((e) => e.delta)
          .join();
      final completed = events.whereType<LlmTurnCompleted>().single;
      expect(deltas, 'A porta range devagar. O que você faz?');
      expect(completed.fullText, deltas);
    });

    test('emits invalidKey error when apiKey is empty', () async {
      final provider = FakeLlmProvider();
      final events = await provider
          .streamTurn(
            const LlmRequest(apiKey: '', model: 'fake-model-v1', messages: []),
          )
          .toList();

      expect(events.single, isA<LlmStreamError>());
      final error = events.single as LlmStreamError;
      expect(error.failure.kind, LlmFailureKind.invalidKey);
    });
  });
}

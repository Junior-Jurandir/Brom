import 'dart:async';
import 'dart:convert';

import 'package:brom_ai/src/llm_provider.dart';
import 'package:http/http.dart' as http;

/// Direct Anthropic Messages API provider (`RNF-IA-005` + `ADR 0007`).
class AnthropicProvider implements LlmProvider {
  AnthropicProvider({
    http.Client? client,
    this.retryDelays = const [Duration(seconds: 2), Duration(seconds: 5)],
  }) : _injectedClient = client;

  final http.Client? _injectedClient;
  final List<Duration> retryDelays;

  @override
  LlmProviderId get id => LlmProviderId.anthropic;

  @override
  List<RecommendedModel> get recommendedModels => const [
    RecommendedModel(
      id: 'claude-haiku-4-5-20251001',
      label: 'Claude Haiku 4.5 (Rápido)',
      supportsNativeTools: true,
    ),
    RecommendedModel(
      id: 'claude-sonnet-4-5-20250929',
      label: 'Claude Sonnet 4.5',
      supportsNativeTools: true,
    ),
  ];

  Uri get _messagesUri => Uri.parse('${id.baseUrl}/messages');

  @override
  Stream<LlmStreamEvent> streamTurn(LlmRequest request) async* {
    if (request.apiKey.trim().isEmpty) {
      yield const LlmStreamError(
        LlmFailure(
          LlmFailureKind.invalidKey,
          'Chave da Anthropic não informada nas Configurações.',
        ),
      );
      return;
    }

    final client = _injectedClient ?? http.Client();
    try {
      final response = await _sendWithRetry(client, request, stream: true);
      if (response == null) {
        yield const LlmStreamError(
          LlmFailure(
            LlmFailureKind.rateLimited,
            'Limite temporário de requisições da Anthropic (HTTP 429).',
          ),
        );
        return;
      }

      if (response.statusCode != 200) {
        final body = await response.stream.bytesToString();
        yield LlmStreamError(
          _mapHttpError(response.statusCode, body, apiKey: request.apiKey),
        );
        return;
      }

      final fullText = StringBuffer();
      final toolBlocks = <int, _AnthropicToolBlock>{};
      var inputTokens = _estimateRequestTokens(request);
      var outputTokens = 0;

      final lines = response.stream
          .transform(utf8.decoder)
          .transform(const LineSplitter());

      await for (final rawLine in lines) {
        final line = rawLine.trim();
        if (line.isEmpty || !line.startsWith('data:')) continue;
        final payload = line.substring(5).trim();
        if (payload == '[DONE]') break;

        final Object? decoded;
        try {
          decoded = jsonDecode(payload);
        } on FormatException {
          continue;
        }
        if (decoded is! Map<String, Object?>) continue;

        final type = decoded['type'];
        if (type == 'message_start') {
          final msg = decoded['message'];
          if (msg is Map<String, Object?>) {
            final usage = msg['usage'];
            if (usage is Map<String, Object?> && usage['input_tokens'] is int) {
              inputTokens = usage['input_tokens']! as int;
            }
          }
        } else if (type == 'content_block_start') {
          final idx = (decoded['index'] as int?) ?? 0;
          final block = decoded['content_block'];
          if (block is Map<String, Object?> && block['type'] == 'tool_use') {
            toolBlocks[idx] = _AnthropicToolBlock(
              id: (block['id'] as String?) ?? 'tool_$idx',
              name: (block['name'] as String?) ?? '',
            );
          }
        } else if (type == 'content_block_delta') {
          final idx = (decoded['index'] as int?) ?? 0;
          final delta = decoded['delta'];
          if (delta is Map<String, Object?>) {
            final dType = delta['type'];
            if (dType == 'text_delta' && delta['text'] is String) {
              final text = delta['text']! as String;
              fullText.write(text);
              yield LlmTextDelta(text);
            } else if (dType == 'input_json_delta' &&
                delta['partial_json'] is String) {
              toolBlocks[idx]?.argsBuffer.write(
                delta['partial_json']! as String,
              );
            }
          }
        } else if (type == 'message_delta') {
          final usage = decoded['usage'];
          if (usage is Map<String, Object?> && usage['output_tokens'] is int) {
            outputTokens = usage['output_tokens']! as int;
          }
        } else if (type == 'error') {
          final err = decoded['error'];
          final msg = err is Map<String, Object?>
              ? (err['message'] as String? ?? 'Erro no stream Anthropic.')
              : 'Erro no stream Anthropic.';
          yield LlmStreamError(
            LlmFailure(LlmFailureKind.providerUnavailable, msg),
          );
          return;
        }
      }

      final completedText = fullText.toString();
      if (outputTokens == 0) {
        outputTokens = estimateTokenCount(completedText);
      }

      yield LlmTurnCompleted(
        fullText: completedText,
        estimatedInputTokens: inputTokens,
        estimatedOutputTokens: outputTokens,
        toolCalls: [
          for (final idx in toolBlocks.keys.toList()..sort())
            toolBlocks[idx]!.build(),
        ],
      );
    } on LlmFailure catch (f) {
      yield LlmStreamError(f);
    } on Object {
      yield const LlmStreamError(
        LlmFailure(
          LlmFailureKind.corsOrNetworkBlocked,
          'Não foi possível conectar à Anthropic.',
        ),
      );
    } finally {
      if (_injectedClient == null) client.close();
    }
  }

  @override
  Future<LlmResponse> generateJson(LlmRequest request) async {
    if (request.apiKey.trim().isEmpty) {
      throw const LlmFailure(
        LlmFailureKind.invalidKey,
        'Chave da Anthropic não informada nas Configurações.',
      );
    }

    final client = _injectedClient ?? http.Client();
    try {
      final response = await _sendWithRetry(client, request, stream: false);
      if (response == null) {
        throw const LlmFailure(
          LlmFailureKind.rateLimited,
          'Limite temporário de requisições da Anthropic (HTTP 429).',
        );
      }
      final body = await response.stream.bytesToString();
      if (response.statusCode != 200) {
        throw _mapHttpError(response.statusCode, body, apiKey: request.apiKey);
      }

      final decoded = jsonDecode(body) as Map<String, Object?>;
      final contentList = decoded['content'] as List<Object?>? ?? const [];
      final textBuf = StringBuffer();
      final toolCalls = <LlmToolCall>[];
      for (final item in contentList) {
        if (item is! Map<String, Object?>) continue;
        if (item['type'] == 'text' && item['text'] is String) {
          textBuf.write(item['text']! as String);
        } else if (item['type'] == 'tool_use') {
          final input = item['input'];
          toolCalls.add(
            LlmToolCall(
              id: (item['id'] as String?) ?? 'tool_${toolCalls.length}',
              name: (item['name'] as String?) ?? '',
              arguments: input is Map<String, Object?>
                  ? Map<String, Object?>.from(input)
                  : const {},
            ),
          );
        }
      }
      final usage = decoded['usage'] as Map<String, Object?>?;
      final text = textBuf.toString();
      return LlmResponse(
        text: text,
        estimatedInputTokens:
            (usage?['input_tokens'] as int?) ?? _estimateRequestTokens(request),
        estimatedOutputTokens:
            (usage?['output_tokens'] as int?) ?? estimateTokenCount(text),
        toolCalls: toolCalls,
      );
    } on LlmFailure {
      rethrow;
    } on FormatException {
      throw const LlmFailure(
        LlmFailureKind.malformedResponse,
        'Resposta JSON inválida recebida da Anthropic.',
      );
    } on Object {
      throw const LlmFailure(
        LlmFailureKind.corsOrNetworkBlocked,
        'Não foi possível conectar à Anthropic.',
      );
    } finally {
      if (_injectedClient == null) client.close();
    }
  }

  @override
  Future<ConnectionCheck> testConnection(String apiKey, String model) async {
    if (apiKey.trim().isEmpty) {
      return const ConnectionCheck(ok: false, message: 'Chave de API vazia.');
    }
    try {
      await generateJson(
        LlmRequest(
          apiKey: apiKey,
          model: model,
          messages: const [
            LlmMessage(role: LlmRole.user, content: 'Responda apenas: OK'),
          ],
          temperature: 0,
          maxOutputTokens: 16,
        ),
      );
      return ConnectionCheck(
        ok: true,
        message: 'Conexão confirmada com Anthropic ($model).',
      );
    } on LlmFailure catch (f) {
      return ConnectionCheck(ok: false, message: f.message);
    }
  }

  Future<http.StreamedResponse?> _sendWithRetry(
    http.Client client,
    LlmRequest request, {
    required bool stream,
  }) async {
    for (var attempt = 0; attempt <= retryDelays.length; attempt++) {
      final httpReq = http.Request('POST', _messagesUri)
        ..headers.addAll({
          'x-api-key': request.apiKey.trim(),
          'anthropic-version': '2023-06-01',
          // Required for direct browser CORS requests per ADR 0007.
          'anthropic-dangerous-direct-browser-access': 'true',
          'content-type': 'application/json',
        })
        ..body = jsonEncode(_buildBody(request, stream: stream));

      final response = await client.send(httpReq);
      if (response.statusCode != 429) {
        return response;
      }
      await response.stream.drain<void>();
      if (attempt < retryDelays.length) {
        await Future<void>.delayed(retryDelays[attempt]);
      }
    }
    return null;
  }

  Map<String, Object?> _buildBody(LlmRequest request, {required bool stream}) {
    final systemParts = <String>[];
    final messagesJson = <Map<String, Object?>>[];

    for (final m in request.messages) {
      if (m.role == LlmRole.system) {
        systemParts.add(m.content);
        continue;
      }
      if (m.role == LlmRole.tool) {
        messagesJson.add({
          'role': 'user',
          'content': [
            {
              'type': 'tool_result',
              'tool_use_id': m.toolCallId ?? '',
              'content': m.content,
            },
          ],
        });
        continue;
      }
      if (m.role == LlmRole.assistant && m.toolCalls.isNotEmpty) {
        messagesJson.add({
          'role': 'assistant',
          'content': [
            if (m.content.isNotEmpty) {'type': 'text', 'text': m.content},
            for (final tc in m.toolCalls)
              {
                'type': 'tool_use',
                'id': tc.id,
                'name': tc.name,
                'input': tc.arguments,
              },
          ],
        });
        continue;
      }
      messagesJson.add({
        'role': m.role == LlmRole.assistant ? 'assistant' : 'user',
        'content': m.content,
      });
    }

    return <String, Object?>{
      'model': request.model,
      'max_tokens': request.maxOutputTokens,
      'temperature': request.temperature,
      'stream': stream,
      if (systemParts.isNotEmpty) 'system': systemParts.join('\n\n'),
      'messages': messagesJson,
      if (request.useNativeTools && request.tools.isNotEmpty)
        'tools': [
          for (final t in request.tools)
            {
              'name': t.name,
              'description': t.description,
              'input_schema': t.parametersSchema,
            },
        ],
    };
  }

  LlmFailure _mapHttpError(int status, String body, {String? apiKey}) {
    if (status == 401 || status == 403) {
      return const LlmFailure(
        LlmFailureKind.invalidKey,
        'Chave da Anthropic inválida ou sem permissão (HTTP 401/403).',
      );
    }
    if (status == 429) {
      return const LlmFailure(
        LlmFailureKind.rateLimited,
        'Limite de requisições da Anthropic atingido (HTTP 429).',
      );
    }
    final lower = body.toLowerCase();
    if (status == 400 &&
        (lower.contains('token') || lower.contains('context'))) {
      return const LlmFailure(
        LlmFailureKind.contextTooLong,
        'A conversa excedeu a janela de contexto do modelo.',
      );
    }
    final detail = extractProviderErrorDetail(body, secretToRedact: apiKey);
    if (status == 404) {
      return LlmFailure(
        LlmFailureKind.providerUnavailable,
        detail != null
            ? 'Modelo ou endpoint não encontrado na Anthropic (HTTP 404): $detail'
            : 'Modelo ou endpoint não encontrado na Anthropic (HTTP 404). Verifique o ID do modelo nas Configurações.',
      );
    }
    return LlmFailure(
      LlmFailureKind.providerUnavailable,
      detail != null
          ? 'Erro da Anthropic (HTTP $status): $detail'
          : 'Erro da Anthropic (HTTP $status).',
    );
  }

  int _estimateRequestTokens(LlmRequest req) => req.messages.fold<int>(
    0,
    (sum, m) => sum + estimateTokenCount(m.content),
  );
}

class _AnthropicToolBlock {
  _AnthropicToolBlock({required this.id, required this.name});

  final String id;
  final String name;
  final StringBuffer argsBuffer = StringBuffer();

  LlmToolCall build() {
    Map<String, Object?> parsed = const {};
    final raw = argsBuffer.toString().trim();
    if (raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, Object?>) {
          parsed = Map<String, Object?>.from(decoded);
        }
      } on FormatException {
        parsed = const {};
      }
    }
    return LlmToolCall(id: id, name: name, arguments: parsed);
  }
}

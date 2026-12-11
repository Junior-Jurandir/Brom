import 'dart:async';
import 'dart:convert';

import 'package:brom_ai/src/llm_provider.dart';
import 'package:http/http.dart' as http;

/// OpenAI-compatible SSE client supporting Groq and Hugging Face Router.
class OpenAiCompatibleProvider implements LlmProvider {
  OpenAiCompatibleProvider({
    required this.id,
    http.Client? client,
    this.retryDelays = const [Duration(seconds: 2), Duration(seconds: 5)],
  }) : _injectedClient = client;

  @override
  final LlmProviderId id;

  final http.Client? _injectedClient;
  final List<Duration> retryDelays;

  @override
  List<RecommendedModel> get recommendedModels => switch (id) {
    LlmProviderId.groq => const [
      RecommendedModel(
        id: 'openai/gpt-oss-120b',
        label: 'GPT-OSS 120B (Groq)',
        supportsNativeTools: true,
      ),
      RecommendedModel(
        id: 'openai/gpt-oss-20b',
        label: 'GPT-OSS 20B Rápido (Groq)',
        supportsNativeTools: true,
      ),
      RecommendedModel(
        id: 'qwen/qwen3.8-27b',
        label: 'Qwen 3.8 27B (Groq)',
        supportsNativeTools: true,
      ),
    ],
    LlmProviderId.huggingface => const [
      RecommendedModel(
        id: 'Qwen/Qwen2.5-72B-Instruct',
        label: 'Qwen 2.5 72B Instruct (HF)',
        supportsNativeTools: true,
      ),
      RecommendedModel(
        id: 'meta-llama/Llama-3.3-70B-Instruct',
        label: 'Llama 3.3 70B Instruct (HF)',
        supportsNativeTools: true,
      ),
      RecommendedModel(
        id: 'mistralai/Mistral-7B-Instruct-v0.3',
        label: 'Mistral 7B Instruct v0.3 (HF)',
        supportsNativeTools: false,
      ),
    ],
    LlmProviderId.anthropic => const [],
  };

  Uri get _chatUri => Uri.parse('${id.baseUrl}/chat/completions');

  @override
  Stream<LlmStreamEvent> streamTurn(LlmRequest request) async* {
    if (request.apiKey.trim().isEmpty) {
      yield const LlmStreamError(
        LlmFailure(
          LlmFailureKind.invalidKey,
          'Chave de API não informada nas Configurações.',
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
            'Limite temporário de requisições (HTTP 429). Aguarde alguns segundos e tente novamente.',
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
      final toolAccumulators = <int, _ToolCallAccumulator>{};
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

        final usage = decoded['usage'];
        if (usage is Map<String, Object?>) {
          final p = usage['prompt_tokens'];
          final c = usage['completion_tokens'];
          if (p is int) inputTokens = p;
          if (c is int) outputTokens = c;
        }

        final choices = decoded['choices'];
        if (choices is! List<Object?> || choices.isEmpty) continue;
        final first = choices.first;
        if (first is! Map<String, Object?>) continue;
        final delta = first['delta'];
        if (delta is! Map<String, Object?>) continue;

        final textPiece = delta['content'];
        if (textPiece is String && textPiece.isNotEmpty) {
          fullText.write(textPiece);
          yield LlmTextDelta(textPiece);
        }

        final deltaTools = delta['tool_calls'];
        if (deltaTools is List<Object?>) {
          for (final item in deltaTools) {
            if (item is! Map<String, Object?>) continue;
            final index = (item['index'] as int?) ?? 0;
            final acc = toolAccumulators.putIfAbsent(
              index,
              _ToolCallAccumulator.new,
            );
            final idVal = item['id'];
            if (idVal is String && idVal.isNotEmpty) acc.id = idVal;
            final fn = item['function'];
            if (fn is Map<String, Object?>) {
              final name = fn['name'];
              final args = fn['arguments'];
              if (name is String && name.isNotEmpty) acc.name = name;
              if (args is String) acc.argsBuffer.write(args);
            }
          }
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
          for (final key in toolAccumulators.keys.toList()..sort())
            toolAccumulators[key]!.build(fallbackIndex: key),
        ],
      );
    } on LlmFailure catch (f) {
      yield LlmStreamError(f);
    } on Object {
      yield const LlmStreamError(
        LlmFailure(
          LlmFailureKind.corsOrNetworkBlocked,
          'Não foi possível conectar ao provedor. Verifique sua conexão ou permissões do navegador.',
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
        'Chave de API não informada nas Configurações.',
      );
    }

    final client = _injectedClient ?? http.Client();
    try {
      final response = await _sendWithRetry(client, request, stream: false);
      if (response == null) {
        throw const LlmFailure(
          LlmFailureKind.rateLimited,
          'Limite temporário de requisições (HTTP 429).',
        );
      }
      final body = await response.stream.bytesToString();
      if (response.statusCode != 200) {
        throw _mapHttpError(response.statusCode, body, apiKey: request.apiKey);
      }

      final decoded = jsonDecode(body) as Map<String, Object?>;
      final choices = decoded['choices'] as List<Object?>? ?? const [];
      if (choices.isEmpty) {
        throw const LlmFailure(
          LlmFailureKind.malformedResponse,
          'Resposta vazia do provedor.',
        );
      }
      final first = choices.first as Map<String, Object?>;
      final message = first['message'] as Map<String, Object?>? ?? const {};
      final content = (message['content'] as String?) ?? '';
      final toolCalls = _parseNonStreamingToolCalls(message['tool_calls']);
      final usage = decoded['usage'] as Map<String, Object?>?;
      final inTok =
          (usage?['prompt_tokens'] as int?) ?? _estimateRequestTokens(request);
      final outTok =
          (usage?['completion_tokens'] as int?) ?? estimateTokenCount(content);

      return LlmResponse(
        text: content,
        estimatedInputTokens: inTok,
        estimatedOutputTokens: outTok,
        toolCalls: toolCalls,
      );
    } on LlmFailure {
      rethrow;
    } on FormatException {
      throw const LlmFailure(
        LlmFailureKind.malformedResponse,
        'Resposta JSON inválida recebida do provedor.',
      );
    } on Object {
      throw const LlmFailure(
        LlmFailureKind.corsOrNetworkBlocked,
        'Não foi possível conectar ao provedor.',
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
          maxOutputTokens: 64,
        ),
      );
      return ConnectionCheck(
        ok: true,
        message: 'Conexão confirmada com ${id.displayName} ($model).',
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
      final httpReq = http.Request('POST', _chatUri)
        ..headers.addAll({
          'Authorization': 'Bearer ${request.apiKey.trim()}',
          'Content-Type': 'application/json',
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
    final messagesJson = request.messages.map((m) {
      final role = switch (m.role) {
        LlmRole.system => 'system',
        LlmRole.user => 'user',
        LlmRole.assistant => 'assistant',
        LlmRole.tool => 'tool',
      };
      return <String, Object?>{
        'role': role,
        'content': m.content,
        if (m.role == LlmRole.tool && m.toolCallId != null)
          'tool_call_id': m.toolCallId,
        if (m.role == LlmRole.tool && m.toolName != null) 'name': m.toolName,
        if (m.role == LlmRole.assistant && m.toolCalls.isNotEmpty)
          'tool_calls': [
            for (final tc in m.toolCalls)
              {
                'id': tc.id,
                'type': 'function',
                'function': {
                  'name': tc.name,
                  'arguments': jsonEncode(tc.arguments),
                },
              },
          ],
      };
    }).toList();

    return <String, Object?>{
      'model': request.model,
      'messages': messagesJson,
      'temperature': request.temperature,
      'max_tokens': request.maxOutputTokens,
      'stream': stream,
      if (stream) 'stream_options': {'include_usage': true},
      if (request.useNativeTools && request.tools.isNotEmpty) ...{
        'tools': [
          for (final t in request.tools)
            {
              'type': 'function',
              'function': {
                'name': t.name,
                'description': t.description,
                'parameters': t.parametersSchema,
              },
            },
        ],
        'tool_choice': 'auto',
      },
    };
  }

  List<LlmToolCall> _parseNonStreamingToolCalls(Object? raw) {
    if (raw is! List<Object?>) return const [];
    final calls = <LlmToolCall>[];
    for (var i = 0; i < raw.length; i++) {
      final item = raw[i];
      if (item is! Map<String, Object?>) continue;
      final fn = item['function'] as Map<String, Object?>?;
      if (fn == null) continue;
      final name = (fn['name'] as String?) ?? '';
      if (name.isEmpty) continue;
      final argsRaw = (fn['arguments'] as String?) ?? '{}';
      calls.add(
        LlmToolCall(
          id: (item['id'] as String?) ?? 'call_$i',
          name: name,
          arguments: _decodeArgs(argsRaw),
        ),
      );
    }
    return calls;
  }

  LlmFailure _mapHttpError(int status, String body, {String? apiKey}) {
    if (status == 401 || status == 403) {
      return const LlmFailure(
        LlmFailureKind.invalidKey,
        'Chave de API inválida ou sem permissão (HTTP 401/403).',
      );
    }
    if (status == 429) {
      return const LlmFailure(
        LlmFailureKind.rateLimited,
        'Limite de requisições atingido (HTTP 429).',
      );
    }
    final lower = body.toLowerCase();
    if (status == 400 &&
        (lower.contains('context') ||
            lower.contains('token') ||
            lower.contains('length'))) {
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
            ? 'Modelo ou endpoint não encontrado em ${id.displayName} (HTTP 404): $detail'
            : 'Modelo ou endpoint não encontrado em ${id.displayName} (HTTP 404). Verifique o ID do modelo nas Configurações.',
      );
    }
    return LlmFailure(
      LlmFailureKind.providerUnavailable,
      detail != null
          ? 'Erro do provedor ${id.displayName} (HTTP $status): $detail'
          : 'Erro do provedor ${id.displayName} (HTTP $status).',
    );
  }

  int _estimateRequestTokens(LlmRequest req) => req.messages.fold<int>(
    0,
    (sum, m) => sum + estimateTokenCount(m.content),
  );
}

class _ToolCallAccumulator {
  String id = '';
  String name = '';
  final StringBuffer argsBuffer = StringBuffer();

  LlmToolCall build({required int fallbackIndex}) {
    return LlmToolCall(
      id: id.isEmpty ? 'call_$fallbackIndex' : id,
      name: name,
      arguments: _decodeArgs(argsBuffer.toString()),
    );
  }
}

Map<String, Object?> _decodeArgs(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return const {};
  try {
    final decoded = jsonDecode(trimmed);
    if (decoded is Map<String, Object?>) {
      return Map<String, Object?>.from(decoded);
    }
  } on FormatException {
    return const {};
  }
  return const {};
}

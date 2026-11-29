import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';

class AiStreamEvent {
  const AiStreamEvent({required this.event, required this.data});

  final String event;
  final Map<String, dynamic> data;
}

class TeacherAiApi {
  TeacherAiApi(this._apiClient);

  final ApiClient _apiClient;

  Future<List<Map<String, dynamic>>> getNavigationCatalog(String orgId) async {
    final res = await _apiClient.dio.get<Map<String, dynamic>>(
      '/organizations/$orgId/ai/navigation-catalog',
    );
    final views = res.data?['views'];
    if (views is List) {
      return views.whereType<Map<String, dynamic>>().toList();
    }
    return const [];
  }

  Future<List<Map<String, dynamic>>> listConversations(String orgId) async {
    final res = await _apiClient.dio.get<Map<String, dynamic>>(
      '/organizations/$orgId/ai/conversations',
      queryParameters: const {'limit': 20, 'offset': 0},
    );
    final items = res.data?['items'];
    if (items is List) {
      return items.whereType<Map<String, dynamic>>().toList();
    }
    return const [];
  }

  Future<Map<String, dynamic>> createConversation(
    String orgId, {
    String? title,
  }) async {
    final res = await _apiClient.dio.post<Map<String, dynamic>>(
      '/organizations/$orgId/ai/conversations',
      data: {if (title != null) 'title': title},
    );
    return res.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> getConversation(
    String orgId,
    String conversationId,
  ) async {
    final res = await _apiClient.dio.get<Map<String, dynamic>>(
      '/organizations/$orgId/ai/conversations/$conversationId',
    );
    return res.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> sendMessage(
    String orgId,
    String conversationId, {
    required String message,
    Map<String, dynamic>? uiContext,
  }) async {
    final res = await _apiClient.dio.post<Map<String, dynamic>>(
      '/organizations/$orgId/ai/conversations/$conversationId/messages',
      data: {
        'message': message,
        if (uiContext != null) 'uiContext': uiContext,
      },
    );
    return res.data ?? <String, dynamic>{};
  }

  Stream<AiStreamEvent> streamMessage(
    String orgId,
    String conversationId, {
    required String message,
    Map<String, dynamic>? uiContext,
  }) async* {
    final res = await _apiClient.dio.post<ResponseBody>(
      '/organizations/$orgId/ai/conversations/$conversationId/messages/stream',
      data: {
        'message': message,
        if (uiContext != null) 'uiContext': uiContext,
      },
      options: Options(
        responseType: ResponseType.stream,
        headers: const {'Accept': 'text/event-stream'},
      ),
    );

    final stream = res.data?.stream;
    if (stream == null) return;

    var buffer = '';
    await for (final chunk in stream) {
      buffer += utf8.decode(chunk, allowMalformed: true);
      final frames = buffer.split(RegExp(r'\r?\n\r?\n'));
      buffer = frames.removeLast();

      for (final frame in frames) {
        if (frame.trim().isEmpty) continue;
        var eventName = 'delta';
        final dataLines = <String>[];
        for (final line in frame.split(RegExp(r'\r?\n'))) {
          if (line.startsWith('event:')) {
            final parsed = line.substring(6).trim();
            if (parsed.isNotEmpty) eventName = parsed;
          } else if (line.startsWith('data:')) {
            dataLines.add(line.substring(5).trim());
          }
        }
        if (dataLines.isEmpty) continue;
        final raw = dataLines.join('\n');
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map<String, dynamic>) {
            yield AiStreamEvent(event: eventName, data: decoded);
          } else {
            yield AiStreamEvent(event: eventName, data: {'text': raw});
          }
        } catch (_) {
          yield AiStreamEvent(event: eventName, data: {'text': raw});
        }
      }
    }
  }

  Future<Map<String, dynamic>> sendVoiceTurn(
    String orgId,
    String conversationId, {
    required String audioBase64,
    String audioMimeType = 'audio/m4a',
    String filename = 'utterance.m4a',
    bool synthesizeAudio = true,
    Map<String, dynamic>? uiContext,
  }) async {
    final res = await _apiClient.dio.post<Map<String, dynamic>>(
      '/organizations/$orgId/ai/conversations/$conversationId/voice',
      data: {
        'audioBase64': audioBase64,
        'audioMimeType': audioMimeType,
        'filename': filename,
        'synthesizeAudio': synthesizeAudio,
        if (uiContext != null) 'uiContext': uiContext,
      },
    );
    return res.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> approveProposal(
    String orgId,
    String proposalId,
  ) async {
    final res = await _apiClient.dio.post<Map<String, dynamic>>(
      '/organizations/$orgId/ai/actions/$proposalId/approve',
    );
    return res.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> rejectProposal(
    String orgId,
    String proposalId, {
    String? reason,
  }) async {
    final res = await _apiClient.dio.post<Map<String, dynamic>>(
      '/organizations/$orgId/ai/actions/$proposalId/reject',
      data: {if (reason != null) 'reason': reason},
    );
    return res.data ?? <String, dynamic>{};
  }

  Future<List<Map<String, dynamic>>> listDelegationPolicies(
    String orgId,
  ) async {
    final res = await _apiClient.dio.get<List<dynamic>>(
      '/organizations/$orgId/ai/delegation-policies',
    );
    return (res.data ?? const []).whereType<Map<String, dynamic>>().toList();
  }

  Future<Map<String, dynamic>> upsertDelegationPolicy(
    String orgId,
    String category,
    String mode,
  ) async {
    final res = await _apiClient.dio.put<Map<String, dynamic>>(
      '/organizations/$orgId/ai/delegation-policies/$category',
      data: {'mode': mode},
    );
    return res.data ?? <String, dynamic>{};
  }
}

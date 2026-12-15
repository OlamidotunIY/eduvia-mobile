import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/features/command_center/domain/entities/command_center_entities.dart';

class CommandCenterSseEvent {
  const CommandCenterSseEvent({required this.event, required this.data});
  final String event;
  final Map<String, dynamic> data;
}

class CommandCenterRemoteDataSource {
  CommandCenterRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<List<AiThreadSummary>> listConversations(
    String orgId, {
    bool includeArchived = false,
  }) async {
    final res = await _apiClient.dio.get<dynamic>(
      '/organizations/$orgId/ai/conversations',
      queryParameters: {
        'limit': 30,
        'offset': 0,
        if (includeArchived) 'includeArchived': true,
      },
    );
    final raw = res.data;
    final items = (raw is Map && raw['items'] is List)
        ? raw['items'] as List
        : (raw is Map && raw['data'] is Map && raw['data']['items'] is List
              ? raw['data']['items'] as List
              : const []);
    return items
        .whereType<Map>()
        .map((m) => AiThreadSummary.fromJson(Map<String, dynamic>.from(m)))
        .where((c) => includeArchived || !c.isArchived)
        .toList(growable: false);
  }

  Future<AiThreadSummary> createConversation(
    String orgId, {
    String? title,
  }) async {
    final res = await _apiClient.dio.post<dynamic>(
      '/organizations/$orgId/ai/conversations',
      data: {if (title != null) 'title': title},
    );
    final raw = res.data;
    final map = (raw is Map && raw['data'] is Map)
        ? Map<String, dynamic>.from(raw['data'] as Map)
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});
    return AiThreadSummary.fromJson(map);
  }

  Future<({List<AiThreadMessage> messages, List<AiProposal> proposals})>
  getConversationDetail(String orgId, String conversationId) async {
    final res = await _apiClient.dio.get<dynamic>(
      '/organizations/$orgId/ai/conversations/$conversationId',
    );
    final raw = res.data;
    final map = (raw is Map && raw['data'] is Map)
        ? Map<String, dynamic>.from(raw['data'] as Map)
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});

    final rawMsgs = map['messages'] as List<dynamic>? ?? const [];
    final rawProps = map['pendingProposals'] as List<dynamic>? ?? const [];

    return (
      messages: rawMsgs
          .whereType<Map>()
          .map((m) => AiThreadMessage.fromJson(Map<String, dynamic>.from(m)))
          .toList(growable: false),
      proposals: rawProps
          .whereType<Map>()
          .map((p) => AiProposal.fromJson(Map<String, dynamic>.from(p)))
          .where((p) => p.status == 'pending')
          .toList(growable: false),
    );
  }

  Future<void> archiveConversation(String orgId, String conversationId) async {
    await _apiClient.dio.post<dynamic>(
      '/organizations/$orgId/ai/conversations/$conversationId/archive',
    );
  }

  Future<void> approveProposal(String orgId, String proposalId) async {
    await _apiClient.dio.post<dynamic>(
      '/organizations/$orgId/ai/actions/$proposalId/approve',
    );
  }

  Future<void> rejectProposal(String orgId, String proposalId) async {
    await _apiClient.dio.post<dynamic>(
      '/organizations/$orgId/ai/actions/$proposalId/reject',
    );
  }

  Stream<CommandCenterSseEvent> streamMessage({
    required String orgId,
    required String conversationId,
    required String message,
    required AiEffort effort,
    required CancelToken cancelToken,
  }) async* {
    final res = await _apiClient.dio.post<ResponseBody>(
      '/organizations/$orgId/ai/conversations/$conversationId/messages/stream',
      cancelToken: cancelToken,
      data: {
        'message': message,
        'metadata': {
          'surface': 'mobile_command_center',
          'effort': effort.apiValue,
        },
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
            yield CommandCenterSseEvent(event: eventName, data: decoded);
          } else {
            yield CommandCenterSseEvent(event: eventName, data: {'text': raw});
          }
        } catch (_) {
          yield CommandCenterSseEvent(event: eventName, data: {'text': raw});
        }
      }
    }
  }
}

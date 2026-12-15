import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/features/messages/domain/entities/message_entities.dart';

class MessagesRemoteDataSource {
  MessagesRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<List<ChatConversation>> listConversations({String? orgId}) async {
    final res = await _apiClient.dio.get<dynamic>(
      '/conversations',
      queryParameters: orgId != null && orgId.isNotEmpty
          ? {'orgId': orgId}
          : null,
    );
    final raw = res.data;
    final list = raw is List
        ? raw
        : (raw is Map && raw['data'] is List ? raw['data'] as List : const []);
    return list
        .whereType<Map>()
        .map((m) => ChatConversation.fromJson(Map<String, dynamic>.from(m)))
        .toList(growable: false);
  }

  Future<List<ChatMessage>> getConversationMessages(
    String conversationId,
  ) async {
    final res = await _apiClient.dio.get<dynamic>(
      '/conversations/$conversationId',
    );
    final raw = res.data;
    final map = (raw is Map && raw['data'] is Map)
        ? Map<String, dynamic>.from(raw['data'] as Map)
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});
    final list = map['messages'] as List<dynamic>? ?? const [];
    return list
        .whereType<Map>()
        .map((m) => ChatMessage.fromJson(Map<String, dynamic>.from(m)))
        .toList(growable: false);
  }

  Future<ChatMessage> sendMessage({
    required String conversationId,
    required String content,
  }) async {
    final res = await _apiClient.dio.post<dynamic>(
      '/conversations/$conversationId/messages',
      data: {'content': content},
    );
    final raw = res.data;
    final map = (raw is Map && raw['data'] is Map)
        ? Map<String, dynamic>.from(raw['data'] as Map)
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});
    return ChatMessage.fromJson(map);
  }

  Future<void> markRead(String conversationId) async {
    try {
      await _apiClient.dio.post<dynamic>('/conversations/$conversationId/read');
    } catch (_) {
      // Non-fatal
    }
  }
}

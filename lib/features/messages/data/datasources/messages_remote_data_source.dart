import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/features/messages/domain/entities/message_entities.dart';
import 'package:eduvia_mobile/features/messages/presentation/widgets/custom_offer_card.dart';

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
    required String senderId,
    required String content,
    String? senderName,
  }) async {
    final res = await _apiClient.dio.post<dynamic>(
      '/conversations/$conversationId/messages',
      data: {'content': content},
    );
    final raw = res.data;
    final map = (raw is Map && raw['data'] is Map)
        ? Map<String, dynamic>.from(raw['data'] as Map)
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});

    // Backend returns `{ messageId }` (not a full MessageDto), so hydrate
    // missing fields from the sent payload so the message renders immediately
    // on the sender's side without waiting for a reload.
    final resolvedId =
        (map['id'] ?? map['messageId'])?.toString().trim() ?? '';
    final resolvedContent = map['content']?.toString();
    final resolvedSenderId = map['senderId']?.toString();
    final resolvedConvId = map['conversationId']?.toString();
    final resolvedDate =
        map['sentAt']?.toString() ?? map['createdAt']?.toString() ?? '';

    return ChatMessage(
      id: resolvedId.isNotEmpty
          ? resolvedId
          : 'sent-${DateTime.now().millisecondsSinceEpoch}',
      conversationId: (resolvedConvId != null && resolvedConvId.isNotEmpty)
          ? resolvedConvId
          : conversationId,
      senderId: (resolvedSenderId != null && resolvedSenderId.isNotEmpty)
          ? resolvedSenderId
          : senderId,
      content: (resolvedContent != null && resolvedContent.isNotEmpty)
          ? resolvedContent
          : content,
      createdAt: DateTime.tryParse(resolvedDate) ?? DateTime.now(),
      senderName: map['senderName']?.toString() ?? senderName,
    );
  }

  Future<void> toggleReaction({
    required String conversationId,
    required String messageId,
    required String emoji,
  }) async {
    await _apiClient.dio.post<dynamic>(
      '/conversations/$conversationId/messages/$messageId/reactions',
      data: {'emoji': emoji},
    );
  }

  Future<void> markRead(String conversationId) async {
    try {
      await _apiClient.dio.post<dynamic>('/conversations/$conversationId/read');
    } catch (_) {
      // Non-fatal
    }
  }

  Future<List<ConversationContact>> listContacts({String? orgId}) async {
    final res = await _apiClient.dio.get<dynamic>(
      '/conversations/contacts',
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
        .map((m) => ConversationContact.fromJson(Map<String, dynamic>.from(m)))
        .toList(growable: false);
  }

  Future<String?> createConversation({
    required String orgId,
    required String currentUserId,
    required String currentUserRole,
    required ConversationContact contact,
  }) async {
    final participants = contact.isGroup
        ? <String>[currentUserId]
        : <String>[currentUserId, contact.userId ?? contact.id];
    final studentId = contact.conversationType == 'student_teacher'
        ? (currentUserRole == 'student'
            ? currentUserId
            : (contact.userId ?? contact.id))
        : null;
    final parentId = contact.conversationType == 'parent_admin'
        ? (currentUserRole == 'parent'
            ? currentUserId
            : (contact.userId ?? contact.id))
        : null;

    final res = await _apiClient.dio.post<dynamic>(
      '/conversations',
      data: {
        'orgId': orgId,
        'type': contact.conversationType,
        'participants': participants,
        if (studentId != null) 'studentId': studentId,
        if (parentId != null) 'parentId': parentId,
        if (contact.classroomId != null) 'classroomId': contact.classroomId,
        'subject': contact.name,
      },
    );
    final raw = res.data;
    final map = (raw is Map && raw['data'] is Map)
        ? Map<String, dynamic>.from(raw['data'] as Map)
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});
    final id = (map['id'] ?? map['conversationId'])?.toString().trim();
    return id != null && id.isNotEmpty ? id : null;
  }

  Future<List<CustomOfferItem>> listCustomOffers({
    String? orgId,
    String? conversationId,
  }) async {
    final res = await _apiClient.dio.get<dynamic>(
      '/custom-offers',
      queryParameters: {
        if (orgId != null && orgId.isNotEmpty) 'orgId': orgId,
        if (conversationId != null && conversationId.isNotEmpty)
          'conversationId': conversationId,
      },
    );
    final raw = res.data;
    final list = raw is List
        ? raw
        : (raw is Map && raw['data'] is List ? raw['data'] as List : const []);
    return list
        .whereType<Map>()
        .map((m) => CustomOfferItem.fromJson(Map<String, dynamic>.from(m)))
        .toList(growable: false);
  }

  Future<void> acceptCustomOffer(String offerId) async {
    await _apiClient.dio.post<dynamic>('/custom-offers/$offerId/accept', data: {});
  }

  Future<void> declineCustomOffer(String offerId) async {
    await _apiClient.dio.post<dynamic>('/custom-offers/$offerId/decline');
  }
}

class ConversationContact {
  const ConversationContact({
    required this.id,
    required this.name,
    required this.role,
    required this.group,
    required this.type,
    required this.conversationType,
    this.userId,
    this.classroomId,
    this.avatar,
  });

  final String id;
  final String name;
  final String role;
  final String group;
  final String type;
  final String conversationType;
  final String? userId;
  final String? classroomId;
  final String? avatar;

  bool get isGroup => type == 'group';

  factory ConversationContact.fromJson(Map<String, dynamic> json) {
    return ConversationContact(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      role: (json['role'] ?? '').toString(),
      group: (json['group'] ?? 'Contacts').toString(),
      type: (json['type'] ?? 'direct').toString(),
      conversationType: (json['conversationType'] ?? 'teacher_teacher').toString(),
      userId: json['userId']?.toString(),
      classroomId: json['classroomId']?.toString(),
      avatar: json['avatar']?.toString(),
    );
  }
}

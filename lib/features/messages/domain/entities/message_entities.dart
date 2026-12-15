import 'package:flutter/foundation.dart';

@immutable
class ChatConversation {
  const ChatConversation({
    required this.id,
    required this.type,
    required this.title,
    this.lastMessagePreview,
    this.lastMessageAt,
    this.unreadCount = 0,
    this.participantIds = const [],
  });

  final String id;
  final String type;
  final String title;
  final String? lastMessagePreview;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final List<String> participantIds;

  factory ChatConversation.fromJson(Map<String, dynamic> json) {
    final lastMsg = json['lastMessage'];
    String? preview;
    DateTime? lastAt;
    if (lastMsg is String) {
      preview = lastMsg;
    } else if (lastMsg is Map) {
      preview = lastMsg['content']?.toString();
      final rawAt = lastMsg['createdAt']?.toString();
      if (rawAt != null) lastAt = DateTime.tryParse(rawAt);
    }
    if (lastAt == null && json['lastMessageAt'] != null) {
      lastAt = DateTime.tryParse(json['lastMessageAt'].toString());
    }
    if (lastAt == null && json['updatedAt'] != null) {
      lastAt = DateTime.tryParse(json['updatedAt'].toString());
    }

    final rawParticipants = json['participants'] as List<dynamic>? ?? const [];
    final participantIds = rawParticipants
        .map((p) => p is Map ? (p['userId'] ?? p['id'])?.toString() : p?.toString())
        .whereType<String>()
        .where((id) => id.isNotEmpty)
        .toList(growable: false);

    final rawTitle = json['subject'] ?? json['title'] ?? json['name'];
    final resolvedTitle = (rawTitle is String && rawTitle.trim().isNotEmpty)
        ? rawTitle.trim()
        : 'Conversation';

    return ChatConversation(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? 'direct',
      title: resolvedTitle,
      lastMessagePreview: preview ?? json['lastMessagePreview']?.toString(),
      lastMessageAt: lastAt,
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
      participantIds: participantIds,
    );
  }

  ChatConversation copyWith({
    String? lastMessagePreview,
    DateTime? lastMessageAt,
    int? unreadCount,
  }) {
    return ChatConversation(
      id: id,
      type: type,
      title: title,
      lastMessagePreview: lastMessagePreview ?? this.lastMessagePreview,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
      participantIds: participantIds,
    );
  }
}

@immutable
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.content,
    required this.createdAt,
    this.senderName,
    this.isPending = false,
  });

  final String id;
  final String conversationId;
  final String senderId;
  final String content;
  final DateTime createdAt;
  final String? senderName;
  final bool isPending;

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final sender = json['sender'];
    String? senderName;
    if (sender is Map) {
      final first = sender['firstName']?.toString() ?? '';
      final last = sender['lastName']?.toString() ?? '';
      final full = '$first $last'.trim();
      if (full.isNotEmpty) senderName = full;
    }

    return ChatMessage(
      id: json['id']?.toString() ?? '',
      conversationId: json['conversationId']?.toString() ?? '',
      senderId: json['senderId']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      senderName: senderName ?? json['senderName']?.toString(),
    );
  }
}

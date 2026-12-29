import 'package:eduvia_mobile/core/utils/rich_text_html.dart';
import 'package:flutter/foundation.dart';

@immutable
class MessageReaction {
  const MessageReaction({
    required this.emoji,
    required this.userIds,
  });

  final String emoji;
  final List<String> userIds;

  int get count => userIds.length;
}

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
      final rawAt =
          lastMsg['sentAt']?.toString() ?? lastMsg['createdAt']?.toString();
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
    var resolvedTitle = (rawTitle is String && rawTitle.trim().isNotEmpty)
        ? rawTitle.trim()
        : '';

    if (resolvedTitle.isEmpty) {
      for (final p in rawParticipants) {
        if (p is Map) {
          final name = p['name']?.toString() ??
              '${p['firstName'] ?? ''} ${p['lastName'] ?? ''}'.trim();
          if (name.isNotEmpty) {
            resolvedTitle = name;
            break;
          }
        }
      }
    }
    if (resolvedTitle.isEmpty) resolvedTitle = 'Conversation';

    final rawPreview = preview ?? json['lastMessagePreview']?.toString();
    final cleanPreview = rawPreview != null && rawPreview.trim().isNotEmpty
        ? stripHtmlToPlainText(rawPreview)
        : null;

    return ChatConversation(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? 'direct',
      title: resolvedTitle,
      lastMessagePreview:
          cleanPreview != null && cleanPreview.isNotEmpty ? cleanPreview : null,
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
      lastMessagePreview: lastMessagePreview != null
          ? stripHtmlToPlainText(lastMessagePreview)
          : this.lastMessagePreview,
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
    this.reactions = const [],
  });

  final String id;
  final String conversationId;
  final String senderId;
  final String content;
  final DateTime createdAt;
  final String? senderName;
  final bool isPending;
  final List<MessageReaction> reactions;

  ChatMessage copyWith({
    String? id,
    bool? isPending,
    List<MessageReaction>? reactions,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      conversationId: conversationId,
      senderId: senderId,
      content: content,
      createdAt: createdAt,
      senderName: senderName,
      isPending: isPending ?? this.isPending,
      reactions: reactions ?? this.reactions,
    );
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final sender = json['sender'];
    String? senderName;
    if (sender is Map) {
      final first = sender['firstName']?.toString() ?? '';
      final last = sender['lastName']?.toString() ?? '';
      final full = '$first $last'.trim();
      if (full.isNotEmpty) senderName = full;
    }

    final rawReactions = json['reactions'];
    final reactions = <MessageReaction>[];
    if (rawReactions is List) {
      final byEmoji = <String, List<String>>{};
      for (final item in rawReactions) {
        if (item is Map) {
          final emoji = item['emoji']?.toString() ?? '';
          if (emoji.isEmpty) continue;
          if (item['userIds'] is List) {
            byEmoji.putIfAbsent(emoji, () => []).addAll(
              (item['userIds'] as List).map((e) => e.toString()),
            );
          } else if (item['userId'] != null) {
            byEmoji.putIfAbsent(emoji, () => []).add(item['userId'].toString());
          }
        }
      }
      for (final entry in byEmoji.entries) {
        reactions.add(
          MessageReaction(
            emoji: entry.key,
            userIds: entry.value.toSet().toList(growable: false),
          ),
        );
      }
    }

    final rawDate =
        json['sentAt']?.toString() ?? json['createdAt']?.toString() ?? '';

    return ChatMessage(
      id: (json['id'] ?? json['messageId'])?.toString() ?? '',
      conversationId: json['conversationId']?.toString() ?? '',
      senderId: json['senderId']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      createdAt: DateTime.tryParse(rawDate) ?? DateTime.now(),
      senderName: senderName ?? json['senderName']?.toString(),
      reactions: reactions,
    );
  }
}

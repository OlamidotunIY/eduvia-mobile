import 'package:flutter/foundation.dart';

enum AiEffort {
  low('low', 'Low'),
  medium('medium', 'Medium'),
  high('high', 'High');

  const AiEffort(this.apiValue, this.label);
  final String apiValue;
  final String label;
}

@immutable
class AiThreadSummary {
  const AiThreadSummary({
    required this.id,
    required this.title,
    required this.updatedAt,
    this.isArchived = false,
  });

  final String id;
  final String title;
  final DateTime updatedAt;
  final bool isArchived;

  factory AiThreadSummary.fromJson(Map<String, dynamic> json) {
    return AiThreadSummary(
      id: json['id']?.toString() ?? '',
      title: (json['title']?.toString().trim().isNotEmpty ?? false)
          ? json['title'].toString().trim()
          : 'New conversation',
      updatedAt:
          DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      isArchived:
          json['status']?.toString().toLowerCase() == 'archived' ||
          json['archivedAt'] != null,
    );
  }
}

@immutable
class AiThreadMessage {
  const AiThreadMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
  });

  final String id;
  final String role; // 'user' | 'assistant'
  final String content;
  final DateTime createdAt;

  bool get isUser => role == 'user';

  factory AiThreadMessage.fromJson(Map<String, dynamic> json) {
    return AiThreadMessage(
      id: json['id']?.toString() ?? '',
      role: json['role']?.toString() ?? 'assistant',
      content: json['content']?.toString() ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

@immutable
class AiProposal {
  const AiProposal({
    required this.id,
    required this.toolName,
    required this.riskLevel,
    required this.status,
    required this.humanSummary,
    this.arguments = const {},
  });

  final String id;
  final String toolName;
  final String riskLevel;
  final String status;
  final String humanSummary;
  final Map<String, dynamic> arguments;

  factory AiProposal.fromJson(Map<String, dynamic> json) {
    final rawArgs = json['arguments'];
    return AiProposal(
      id: json['id']?.toString() ?? '',
      toolName: json['toolName']?.toString() ?? 'action',
      riskLevel: json['riskLevel']?.toString() ?? 'medium',
      status: json['status']?.toString() ?? 'pending',
      humanSummary: json['humanSummary']?.toString() ?? '',
      arguments: rawArgs is Map
          ? Map<String, dynamic>.from(rawArgs)
          : const {},
    );
  }
}

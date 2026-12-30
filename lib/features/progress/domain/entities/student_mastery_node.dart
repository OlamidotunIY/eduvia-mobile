/// Purpose:
///   Domain entities representing curriculum mastery path nodes and org learner
///   progress summaries returned by the Eduvia progress endpoints.
///
/// Responsibilities:
///   - Parse both enriched `GET /students/:id/mastery-graph` records and raw
///     `SharedMasteryDto` shapes without inventing fake curriculum labels.
///   - Convert raw mastery statuses into [MasteryNodeStatus] for [MasteryPathGraph].
///
/// Non-responsibilities:
///   - Does not execute network requests or manage UI state.
///
/// Collaborators:
///   - `ProgressRemoteDataSource` produces instances.
///   - `StudentMasteryPage` and `MasteryNodeDetailSheet` render them.
library;

import 'package:eduvia_mobile/features/progress/presentation/widgets/mastery_path_graph.dart';

class StudentMasteryNode {
  const StudentMasteryNode({
    required this.nodeId,
    required this.scorePercent,
    required this.status,
    required this.assessmentCount,
    this.topicName,
    this.subjectName,
    this.curriculumCode,
    this.teacherAssessedScore,
    this.systemCalculatedScore,
    this.lastUpdatedAt,
    this.orgId,
  });

  final String nodeId;
  final String? topicName;
  final String? subjectName;
  final String? curriculumCode;
  final int scorePercent;
  final MasteryNodeStatus status;
  final int assessmentCount;
  final double? teacherAssessedScore;
  final double? systemCalculatedScore;
  final DateTime? lastUpdatedAt;
  final String? orgId;

  String get displayTitle {
    if (topicName != null && topicName!.trim().isNotEmpty) {
      return topicName!.trim();
    }
    if (curriculumCode != null && curriculumCode!.trim().isNotEmpty) {
      return curriculumCode!.trim();
    }
    return nodeId;
  }

  String get displayUnit {
    if (subjectName != null && subjectName!.trim().isNotEmpty) {
      return subjectName!.trim();
    }
    return 'General Strand';
  }

  MasteryPathItem toPathItem() => MasteryPathItem(
        nodeId: nodeId,
        title: displayTitle,
        unitTitle: displayUnit,
        status: status,
        code: curriculumCode,
        scorePercent: scorePercent,
      );

  factory StudentMasteryNode.fromJson(Map<String, dynamic> json) {
    final rawNodeId = (json['nodeId'] ?? json['curriculumNodeId'] ?? '')
        .toString()
        .trim();
    final rawMasteryLevel = _toDouble(json['masteryLevel']);
    final rawScore = _toDouble(json['score']);
    final int scorePct;
    if (rawScore != null) {
      scorePct = rawScore.round().clamp(0, 100);
    } else if (rawMasteryLevel != null) {
      scorePct = (rawMasteryLevel * 100).round().clamp(0, 100);
    } else {
      scorePct = 0;
    }

    final assessmentCount = _toInt(json['assessmentCount']) ?? 0;
    final rawStatus = json['status']?.toString().trim().toLowerCase();
    final MasteryNodeStatus status;
    switch (rawStatus) {
      case 'mastered':
        status = MasteryNodeStatus.mastered;
      case 'in_progress':
        status = MasteryNodeStatus.inProgress;
      case 'not_started':
        status = MasteryNodeStatus.notStarted;
      default:
        status = scorePct >= 80
            ? MasteryNodeStatus.mastered
            : (scorePct > 0 || assessmentCount > 0)
                ? MasteryNodeStatus.inProgress
                : MasteryNodeStatus.notStarted;
    }

    final updatedStr =
        (json['lastEvaluatedAt'] ?? json['lastUpdatedAt'])?.toString();

    return StudentMasteryNode(
      nodeId: rawNodeId,
      topicName: _nonEmpty(json['topicName']),
      subjectName: _nonEmpty(json['subjectName']),
      curriculumCode: _nonEmpty(json['curriculumCode']),
      scorePercent: scorePct,
      status: status,
      assessmentCount: assessmentCount,
      teacherAssessedScore: _toDouble(json['teacherAssessedScore']),
      systemCalculatedScore: _toDouble(json['systemCalculatedScore']),
      lastUpdatedAt: updatedStr != null ? DateTime.tryParse(updatedStr) : null,
      orgId: _nonEmpty(json['orgId']),
    );
  }
}

class OrgStudentProgressItem {
  const OrgStudentProgressItem({
    required this.studentId,
    required this.firstName,
    required this.lastName,
    required this.masteryTier,
    required this.masteredTopicsCount,
    required this.inProgressTopicsCount,
    required this.totalLessonsAttended,
    this.email,
    this.gradeLevel,
    this.overallMasteryLevel,
  });

  final String studentId;
  final String firstName;
  final String lastName;
  final String? email;
  final String? gradeLevel;
  final String masteryTier;
  final int masteredTopicsCount;
  final int inProgressTopicsCount;
  final int totalLessonsAttended;
  final double? overallMasteryLevel;

  String get fullName => '$firstName $lastName'.trim();

  int? get masteryPercent {
    final level = overallMasteryLevel;
    if (level == null) return null;
    if (level <= 1.0) return (level * 100).round().clamp(0, 100);
    return level.round().clamp(0, 100);
  }

  factory OrgStudentProgressItem.fromJson(Map<String, dynamic> json) {
    final summary = json['summary'] is Map<String, dynamic>
        ? json['summary'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return OrgStudentProgressItem(
      studentId: (json['studentId'] ?? '').toString(),
      firstName: (json['firstName'] ?? '').toString(),
      lastName: (json['lastName'] ?? '').toString(),
      email: _nonEmpty(json['email']),
      gradeLevel: _nonEmpty(json['gradeLevel']),
      masteryTier: _nonEmpty(summary['masteryTier']) ?? 'In Progress',
      masteredTopicsCount: _toInt(summary['masteredTopicsCount']) ?? 0,
      inProgressTopicsCount: _toInt(summary['inProgressTopicsCount']) ?? 0,
      totalLessonsAttended: _toInt(summary['totalLessonsAttended']) ?? 0,
      overallMasteryLevel: _toDouble(summary['overallMasteryLevel']),
    );
  }
}

String? _nonEmpty(Object? value) {
  final str = value?.toString().trim();
  if (str == null || str.isEmpty) return null;
  return str;
}

double? _toDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

int? _toInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value);
  return null;
}

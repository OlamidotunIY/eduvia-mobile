import 'dart:convert';

import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';

class LessonBoardModel extends LessonBoard {
  const LessonBoardModel({
    required super.id,
    required super.lessonId,
    required super.orgId,
    required super.mode,
    required super.isLocked,
    required super.plan,
    required super.sections,
    required super.questions,
    super.canvasState,
    super.permissions,
  });

  factory LessonBoardModel.fromJson(Map<String, dynamic> json) {
    final planMap = json['plan'] as Map<String, dynamic>? ?? const {};
    final rawSections = json['sections'] as List<dynamic>? ?? const [];
    final rawQuestions = json['questions'] as List<dynamic>? ?? const [];

    List<String> readStrings(Object? raw) {
      if (raw is! List) return const [];
      return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    }

    BoardCanvasState? parseCanvasState(Object? raw) {
      Map<String, dynamic>? map;
      if (raw is Map<String, dynamic>) {
        map = raw;
      } else if (raw is String && raw.trim().isNotEmpty) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map<String, dynamic>) {
            map = decoded;
          }
        } catch (_) {
          return null;
        }
      }
      if (map == null) return null;

      final rawStrokes = map['strokes'] as List<dynamic>? ?? const [];
      final strokes = rawStrokes
          .whereType<Map<String, dynamic>>()
          .map((s) {
            final rawPoints = s['points'] as List<dynamic>? ?? const [];
            final points = rawPoints
                .whereType<Map<String, dynamic>>()
                .map(
                  (pt) => BoardCanvasPoint(
                    x: (pt['x'] as num?)?.toDouble() ?? 0,
                    y: (pt['y'] as num?)?.toDouble() ?? 0,
                    p: (pt['p'] as num?)?.toDouble(),
                  ),
                )
                .toList(growable: false);
            final rawMeta = s['diagramMeta'];
            return BoardCanvasStroke(
              id: s['id']?.toString() ?? '',
              points: points,
              colorIndex: (s['colorIndex'] as num?)?.toInt() ?? 0,
              colorHex: s['color']?.toString(),
              strokeWidth: (s['strokeWidth'] as num?)?.toDouble() ?? 3,
              isHighlighter: s['isHighlighter'] == true,
              kind: BoardStrokeKind.fromString(s['kind']?.toString()),
              penStyle: BoardPenStyle.fromString(s['penStyle']?.toString()),
              text: s['text'] as String?,
              symbol: s['symbol'] as String?,
              fill: s['fill'] == true,
              diagramMeta: rawMeta is Map
                  ? BoardDiagramMeta.fromJson(Map<String, dynamic>.from(rawMeta))
                  : null,
              workspaceKey: s['workspaceKey'] as String?,
              questionId: s['questionId'] as String?,
              revealAtMs: (s['revealAtMs'] as num?)?.toInt(),
            );
          })
          .where((s) => s.points.isNotEmpty)
          .toList(growable: false);

      final rawObjects = map['objects'] as List<dynamic>? ?? const [];
      final mediaObjects = <BoardMediaObject>[];
      final preservedRawObjects = <Map<String, dynamic>>[];
      for (final rawObj in rawObjects) {
        if (rawObj is! Map) continue;
        final objMap = Map<String, dynamic>.from(rawObj);
        if (objMap['type']?.toString() == 'media') {
          mediaObjects.add(BoardMediaObject.fromJson(objMap));
        } else {
          preservedRawObjects.add(objMap);
        }
      }

      return BoardCanvasState(
        strokes: strokes,
        objects: mediaObjects,
        preservedRawObjects: preservedRawObjects,
        surfaceStyle: BoardSurfaceStyle.fromString(
          map['surfaceStyle']?.toString(),
        ),
        boardBgColor: map['boardBgColor'] as String?,
        notebookWidthMode: NotebookWidthMode.fromString(
          map['notebookWidthMode']?.toString(),
        ),
        notebookPages: (map['notebookPages'] as num?)?.toInt() ?? 2,
      );
    }

    BoardQuestionDetail? parseQuestionDetail(Object? raw) {
      if (raw is! Map<String, dynamic>) return null;
      final rawOptions = raw['options'] as List<dynamic>? ?? const [];
      final options = rawOptions
          .whereType<Map<String, dynamic>>()
          .map(
            (opt) => BoardQuestionOption(
              id: opt['id']?.toString() ?? '',
              label: opt['label']?.toString() ?? '',
              text: opt['text']?.toString() ?? '',
              isCorrect: opt['isCorrect'] == true,
            ),
          )
          .toList(growable: false);

      return BoardQuestionDetail(
        id: raw['id']?.toString() ?? '',
        type: raw['type']?.toString() ?? 'open',
        stem: raw['stem']?.toString() ?? '',
        subject: raw['subject'] as String?,
        topic: raw['topic'] as String?,
        options: options,
        explanation: raw['explanation'] as String?,
      );
    }

    return LessonBoardModel(
      id: json['id']?.toString() ?? '',
      lessonId: json['lessonId']?.toString() ?? '',
      orgId: json['orgId']?.toString() ?? '',
      mode: BoardMode.fromString(json['mode']?.toString() ?? 'teach'),
      isLocked: json['isLocked'] == true,
      plan: LessonPlan(
        learningObjectives: readStrings(planMap['learningObjectives']),
        topicsCovered: readStrings(planMap['topicsCovered']),
        teachingNotes: planMap['teachingNotes'] as String?,
        homeworkDescription: planMap['homeworkDescription'] as String?,
        isCompleted: planMap['isCompleted'] == true,
      ),
      sections: rawSections
          .whereType<Map<String, dynamic>>()
          .map(
            (s) => BoardSection(
              id: s['id']?.toString() ?? '',
              boardId: s['boardId']?.toString() ?? '',
              type: s['type']?.toString() ?? 'text',
              content: s['content']?.toString() ?? '',
              position: (s['position'] as num?)?.toInt() ?? 0,
              createdBy: s['createdBy']?.toString() ?? '',
              isTeacherOnly: s['isTeacherOnly'] == true,
            ),
          )
          .toList(),
      questions: rawQuestions
          .whereType<Map<String, dynamic>>()
          .map(
            (q) => BoardQuestion(
              id: q['id']?.toString() ?? '',
              boardId: q['boardId']?.toString() ?? '',
              questionId: q['questionId']?.toString() ?? '',
              position: (q['position'] as num?)?.toInt() ?? 0,
              mode: q['mode']?.toString() ?? 'classwork',
              assignedAt:
                  DateTime.tryParse(q['assignedAt']?.toString() ?? '') ??
                  DateTime.now(),
              dueAt: q['dueAt'] != null
                  ? DateTime.tryParse(q['dueAt'].toString())
                  : null,
              showOptions: q['showOptions'] == true,
              maxMarks: (q['maxMarks'] as num?) ?? 10,
              question: parseQuestionDetail(q['question']),
            ),
          )
          .toList(),
      canvasState: parseCanvasState(json['canvasState']),
      permissions: json['permissions'] is Map
          ? BoardPermissions(
              canManageBoard: json['permissions']['canManageBoard'] == true,
              canWriteTeach: json['permissions']['canWriteTeach'] == true,
              isStudent: json['permissions']['isStudent'] == true,
            )
          : null,
    );
  }
}

import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/features/classrooms/data/models/classroom_model.dart';
import 'package:eduvia_mobile/features/lessons/data/models/lesson_board_model.dart';
import 'package:eduvia_mobile/features/lessons/data/models/lesson_model.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ClassroomModel parses recurrence and fields', () {
    final model = ClassroomModel.fromJson({
      'id': 'cls-1',
      'orgId': 'org-1',
      'name': 'Year 8 Mathematics',
      'subjectId': 'sub-1',
      'primaryTeacherId': 'tch-1',
      'status': 'active',
      'lessonDurationMins': 60,
      'maxStudents': 12,
      'recurrence': {
        'daysOfWeek': [1, 3],
        'startTime': '09:30',
        'timezone': 'Africa/Lagos',
        'intervalWeeks': 1,
        'effectiveFrom': '2026-11-01T00:00:00.000Z',
      },
      'createdAt': '2026-11-01T00:00:00.000Z',
      'updatedAt': '2026-11-01T00:00:00.000Z',
    });

    expect(model.id, 'cls-1');
    expect(model.isActive, isTrue);
    expect(model.recurrence.daysOfWeek, [1, 3]);
    expect(model.recurrence.startTime, '09:30');
    expect(model.maxStudents, 12);
  });

  test('LessonModel parses status and timing', () {
    final lesson = LessonModel.fromJson({
      'id': 'les-1',
      'orgId': 'org-1',
      'classroomId': 'cls-1',
      'teacherId': 'tch-1',
      'scheduledAt': '2026-11-13T10:00:00.000Z',
      'durationMins': 45,
      'status': 'LIVE',
      'isRecurring': true,
      'origin': 'recurring',
      'meetLink': 'https://meet.example.com/abc',
    });

    expect(lesson.status, LessonStatus.live);
    expect(lesson.status.isLive, isTrue);
    expect(lesson.durationMins, 45);
    expect(lesson.meetLink, 'https://meet.example.com/abc');
  });

  test('LessonBoardModel filters teacher-only sections cleanly', () {
    final board = LessonBoardModel.fromJson({
      'id': 'brd-1',
      'lessonId': 'les-1',
      'orgId': 'org-1',
      'mode': 'classwork',
      'isLocked': true,
      'plan': {
        'learningObjectives': ['Factor quadratics'],
        'topicsCovered': ['Algebra'],
        'teachingNotes': 'Private pacing reminder',
        'homeworkDescription': 'Complete worksheet 3',
        'isCompleted': false,
      },
      'sections': [
        {
          'id': 'sec-2',
          'boardId': 'brd-1',
          'type': 'note',
          'content': 'Shared worked example',
          'position': 2,
          'createdBy': 'tch-1',
          'isTeacherOnly': false,
        },
        {
          'id': 'sec-1',
          'boardId': 'brd-1',
          'type': 'note',
          'content': 'Teacher answer key',
          'position': 1,
          'createdBy': 'tch-1',
          'isTeacherOnly': true,
        },
      ],
      'questions': const [],
    });

    expect(board.mode, BoardMode.classwork);
    expect(board.isLocked, isTrue);
    expect(board.visibleSections(includeTeacherOnly: true), hasLength(2));
    final learnerVisible = board.visibleSections(includeTeacherOnly: false);
    expect(learnerVisible, hasLength(1));
    expect(learnerVisible.first.id, 'sec-2');
  });

  test('LessonBoardModel parses canvasState and nested question details', () {
    final board = LessonBoardModel.fromJson({
      'id': 'brd-2',
      'lessonId': 'les-2',
      'orgId': 'org-1',
      'mode': 'teach',
      'isLocked': false,
      'plan': const {'isCompleted': true},
      'sections': const [],
      'canvasState': {
        'surfaceStyle': 'notebook',
        'boardBgColor': '#0b0c0e',
        'notebookWidthMode': 'full',
        'notebookPages': 3,
        'strokes': [
          {
            'id': 's-1',
            'colorIndex': 1,
            'strokeWidth': 4,
            'kind': 'freehand',
            'penStyle': 'fountain',
            'points': [
              {'x': 10, 'y': 20, 'p': 0.5},
              {'x': 50, 'y': 60, 'p': 0.7},
            ],
          },
        ],
      },
      'questions': [
        {
          'id': 'bq-1',
          'boardId': 'brd-2',
          'questionId': 'q-1',
          'position': 0,
          'mode': 'classwork',
          'assignedAt': '2026-11-13T10:00:00.000Z',
          'showOptions': true,
          'maxMarks': 5,
          'question': {
            'id': 'q-1',
            'type': 'mcq',
            'stem': 'Solve 2x = 8',
            'options': [
              {'id': 'o-1', 'label': 'A', 'text': '4', 'isCorrect': true},
              {'id': 'o-2', 'label': 'B', 'text': '2', 'isCorrect': false},
            ],
          },
        },
      ],
    });

    expect(board.canvasState, isNotNull);
    expect(board.canvasState!.surfaceStyle, BoardSurfaceStyle.notebook);
    expect(board.canvasState!.notebookPages, 3);
    expect(board.canvasState!.strokes, hasLength(1));
    expect(board.canvasState!.strokes.first.penStyle, BoardPenStyle.fountain);
    expect(board.questions.single.question?.stem, 'Solve 2x = 8');
    expect(board.questions.single.question?.options, hasLength(2));
  });
}

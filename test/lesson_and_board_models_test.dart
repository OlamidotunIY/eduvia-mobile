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
}

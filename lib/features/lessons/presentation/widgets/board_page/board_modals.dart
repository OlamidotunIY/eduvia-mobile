import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/question_bank_item.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/board_bloc.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_classwork_panels.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/question_bank_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Modal & bottom-sheet helpers invoked by [LessonBoardPage].
abstract final class BoardModals {
  static void openAttachQuestionSheet(
    BuildContext context,
    BoardLoaded state, {
    ValueChanged<QuestionBankItem>? onWriteQuestion,
    ValueChanged<QuestionBankItem>? onWriteSolution,
  }) {
    final bloc = context.read<BoardBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: QuestionBankSheet(
          organizationId: state.board.orgId,
          lessonId: state.board.lessonId,
          boardId: state.board.id,
          attachedQuestionIds:
              state.board.questions.map((q) => q.questionId).toSet(),
          strandNodeIds: state.board.plan.topicsCovered,
          onWriteQuestion: onWriteQuestion,
          onWriteSolution: onWriteSolution,
        ),
      ),
    );
  }

  static Future<void> openStickyNoteDialog(
    BuildContext context,
    BoardLoaded state, {
    BoardSection? editing,
  }) async {
    final bloc = context.read<BoardBloc>();
    final result = await showDialog<({String content, bool isTeacherOnly})>(
      context: context,
      builder: (_) => StickyNoteDialog(
        initialContent: editing?.content ?? '',
        initialTeacherOnly: editing?.isTeacherOnly ?? false,
        isEditing: editing != null,
      ),
    );
    if (result == null || !context.mounted) return;

    if (editing != null) {
      bloc.add(
        BoardSectionUpdated(
          organizationId: state.board.orgId,
          lessonId: state.board.lessonId,
          boardId: state.board.id,
          sectionId: editing.id,
          content: result.content,
        ),
      );
    } else {
      bloc.add(
        BoardSectionAdded(
          organizationId: state.board.orgId,
          lessonId: state.board.lessonId,
          boardId: state.board.id,
          type: 'note',
          content: result.content,
          isTeacherOnly: result.isTeacherOnly,
        ),
      );
    }
  }

  static void openImportSheet(
    BuildContext context,
    BoardLoaded state,
    Lesson? lesson,
  ) {
    final classroomId = lesson?.classroomId;
    if (classroomId == null || classroomId.isEmpty) {
      showSnackBar(
        context,
        'Open board from a classroom lesson to import earlier content.',
      );
      return;
    }

    final bloc = context.read<BoardBloc>();
    bloc.add(
      BoardImportLessonsRequested(
        organizationId: state.board.orgId,
        classroomId: classroomId,
      ),
    );

    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: BlocBuilder<BoardBloc, BoardState>(
          builder: (_, sheetState) {
            final loaded = sheetState is BoardLoaded ? sheetState : state;
            return ImportFromLessonSheet(
              lessons: loaded.importCandidateLessons,
              currentLessonId: state.board.lessonId,
              isLoading: loaded.isLoadingImportLessons,
              onSelectLesson: (sourceLessonId) {
                bloc.add(
                  BoardImportFromLessonRequested(
                    organizationId: state.board.orgId,
                    targetLessonId: state.board.lessonId,
                    targetBoardId: state.board.id,
                    sourceLessonId: sourceLessonId,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  static void openStudentAnswerSheet(
    BuildContext context,
    BoardLoaded state,
    BoardQuestion question,
    int index,
    bool isReadOnly,
  ) {
    final bloc = context.read<BoardBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => StudentAnswerSheet(
        orgId: state.board.orgId,
        question: question,
        index: index,
        questionDetail: state.questionDetailsById[question.questionId],
        existingResponse: state.myResponsesByQuestionId[question.id],
        isReadOnly: isReadOnly,
        onSubmit: ({
          required String responseType,
          String? textContent,
          String? selectedOption,
          String? imageUrl,
        }) {
          bloc.add(
            BoardResponseSubmitted(
              boardId: state.board.id,
              boardQuestionId: question.id,
              responseType: responseType,
              textContent: textContent,
              selectedOption: selectedOption,
              imageUrl: imageUrl,
            ),
          );
        },
      ),
    );
  }
}

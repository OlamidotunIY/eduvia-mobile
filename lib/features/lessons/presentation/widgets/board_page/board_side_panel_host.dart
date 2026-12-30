import 'dart:math' as math;
import 'dart:ui';

import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/board_bloc.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_classwork_panels.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_plan_panel.dart';
import 'package:flutter/material.dart';

/// Renders either [TeacherResponsesPanel] or [BoardPlanPanel] inside a docked
/// side panel (tablets) or modal slide-over drawer (phones).
class BoardSidePanelHost extends StatelessWidget {
  const BoardSidePanelHost({
    super.key,
    required this.loaded,
    required this.bloc,
    required this.isTeacher,
    required this.responsesTarget,
    required this.onClosePlan,
    required this.onCloseResponses,
  });

  final BoardLoaded loaded;
  final BoardBloc bloc;
  final bool isTeacher;
  final ({BoardQuestion question, int index})? responsesTarget;
  final VoidCallback onClosePlan;
  final VoidCallback onCloseResponses;

  @override
  Widget build(BuildContext context) {
    final target = responsesTarget;
    if (target != null) {
      return TeacherResponsesPanel(
        question: target.question,
        index: target.index,
        responses: loaded.responsesByQuestionId[target.question.id] ?? const [],
        isLoading: loaded.isSubmitting,
        onClose: onCloseResponses,
        onMark: ({required responseId, required marksAwarded, feedback}) {
          bloc.add(
            BoardResponseMarked(
              boardId: loaded.board.id,
              boardQuestionId: target.question.id,
              responseId: responseId,
              marksAwarded: marksAwarded,
              maxMarks: target.question.maxMarks,
              feedback: feedback,
            ),
          );
        },
      );
    }

    return BoardPlanPanel(
      plan: loaded.board.plan,
      isTeacher: isTeacher,
      isSubmitting: loaded.isSubmitting,
      onClose: onClosePlan,
      onSave: ({
        required learningObjectives,
        required topicsCovered,
        homeworkDescription,
        teachingNotes,
      }) {
        bloc.add(
          BoardPlanSaved(
            organizationId: loaded.board.orgId,
            lessonId: loaded.board.lessonId,
            boardId: loaded.board.id,
            learningObjectives: learningObjectives,
            topicsCovered: topicsCovered,
            homeworkDescription: homeworkDescription,
            teachingNotes: teachingNotes,
          ),
        );
      },
      onComplete: () => bloc.add(
        BoardPlanCompleted(
          organizationId: loaded.board.orgId,
          lessonId: loaded.board.lessonId,
          boardId: loaded.board.id,
        ),
      ),
    );
  }
}

/// Blurred modal backdrop + right-aligned overlay drawer (never pushes board).
class BoardCompactSideDrawerOverlay extends StatelessWidget {
  const BoardCompactSideDrawerOverlay({
    super.key,
    required this.maxWidth,
    required this.onDismiss,
    required this.child,
  });

  final double maxWidth;
  final VoidCallback onDismiss;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GestureDetector(
          onTap: onDismiss,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
            child: Container(
              color: Colors.black.withValues(alpha: 0.30),
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Material(
            elevation: 18,
            color: context.pallet.background,
            child: SizedBox(
              width: maxWidth < 600
                  ? maxWidth
                  : math.min(620.0, maxWidth * 0.56),
              height: double.infinity,
              child: child,
            ),
          ),
        ),
      ],
    );
  }
}

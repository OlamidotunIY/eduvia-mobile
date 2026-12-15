import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/lesson_detail_bloc.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/lesson_action_bar.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/lesson_detail/lesson_detail_cards.dart';
import 'package:flutter/material.dart';

/// Responsive two-column (or stacked) body for [LessonDetailPage].
class LessonDetailBody extends StatelessWidget {
  const LessonDetailBody({
    super.key,
    required this.user,
    required this.loaded,
    required this.isTeacher,
    required this.formatter,
    required this.boardCtaLabel,
    required this.onOpenBoard,
    required this.onStartLesson,
    required this.onCompleteLesson,
    required this.onRescheduleLesson,
    required this.onCancelLesson,
    required this.onMarkNoShow,
    required this.onRefresh,
  });

  final User? user;
  final LessonDetailLoaded loaded;
  final bool isTeacher;
  final String Function(DateTime) formatter;
  final String boardCtaLabel;
  final VoidCallback onOpenBoard;
  final VoidCallback onStartLesson;
  final VoidCallback onCompleteLesson;
  final VoidCallback onRescheduleLesson;
  final VoidCallback onCancelLesson;
  final VoidCallback onMarkNoShow;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final lesson = loaded.lesson;
    final board = loaded.board;

    final divider = Divider(
      height: 36,
      thickness: 0.7,
      color: pallet.border.withValues(alpha: 0.65),
    );

    final mainColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LessonHeroOverviewCard(
          lesson: lesson,
          formattedSchedule: formatter(lesson.scheduledAt),
          ctaLabel: boardCtaLabel,
          onOpenBoard: onOpenBoard,
        ),
        if (user != null) ...[
          divider,
          LessonActionBar(
            user: user!,
            lesson: lesson,
            isSubmitting: loaded.isSubmitting,
            onStartLesson: onStartLesson,
            onCompleteLesson: onCompleteLesson,
            onRescheduleLesson: onRescheduleLesson,
            onCancelLesson: onCancelLesson,
            onMarkStudentNoShow: onMarkNoShow,
            onOpenBoard: onOpenBoard,
          ),
        ],
        divider,
        LessonContentSummaryCard(
          board: board,
          isTeacher: isTeacher,
          onOpenBoard: onOpenBoard,
        ),
      ],
    );

    final sideColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LessonMetadataTimelineCard(
          lesson: lesson,
          board: board,
          formatter: formatter,
        ),
        if (lesson.meetLink != null && lesson.meetLink!.trim().isNotEmpty) ...[
          divider,
          LessonMeetLinkCard(meetLink: lesson.meetLink!),
        ],
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isExpanded = constraints.maxWidth >= 840;
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              isExpanded ? 28 : 20,
              16,
              isExpanded ? 28 : 20,
              36,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: isExpanded
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 8, child: mainColumn),
                          const SizedBox(width: 28),
                          Expanded(flex: 4, child: sideColumn),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          mainColumn,
                          divider,
                          sideColumn,
                        ],
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}

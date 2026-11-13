import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:flutter/material.dart';

/// Role-aware action controls for [LessonDetailPage].
class LessonActionBar extends StatelessWidget {
  const LessonActionBar({
    super.key,
    required this.user,
    required this.lesson,
    required this.isSubmitting,
    required this.onStartLesson,
    required this.onCompleteLesson,
    required this.onRescheduleLesson,
    required this.onCancelLesson,
    required this.onMarkStudentNoShow,
    required this.onOpenBoard,
  });

  final User user;
  final Lesson lesson;
  final bool isSubmitting;
  final VoidCallback onStartLesson;
  final VoidCallback onCompleteLesson;
  final VoidCallback onRescheduleLesson;
  final VoidCallback onCancelLesson;
  final VoidCallback onMarkStudentNoShow;
  final VoidCallback onOpenBoard;

  bool get _canManage =>
      (user.isTeacher || user.isAdmin) &&
      (user.hasPermission('lessons:manage') ||
          user.activeOrganizationPermissions.isEmpty);

  @override
  Widget build(BuildContext context) {
    if (user.isParent) {
      return EduviaButton(
        label: 'View Lesson Recap',
        variant: EduviaButtonVariant.outline,
        icon: Icons.menu_book_outlined,
        onPressed: onOpenBoard,
      );
    }

    if (user.isStudent) {
      final label = lesson.status.isLive
          ? 'Join Live Board'
          : lesson.status.isScheduled
          ? 'Preview Lesson Board'
          : 'Review Board & Homework';
      return EduviaButton(
        label: label,
        icon: Icons.draw_outlined,
        variant: lesson.status.isLive
            ? EduviaButtonVariant.primary
            : EduviaButtonVariant.outline,
        onPressed: onOpenBoard,
      );
    }

    if (!_canManage) {
      return EduviaButton(
        label: 'Open Lesson Board',
        icon: Icons.draw_outlined,
        variant: EduviaButtonVariant.outline,
        onPressed: onOpenBoard,
      );
    }

    // Teacher with lesson management permission.
    if (lesson.status.isScheduled) {
      return Column(
        children: [
          EduviaButton(
            label: 'Start Lesson',
            loadingLabel: 'Starting lesson...',
            icon: Icons.play_arrow_rounded,
            isLoading: isSubmitting,
            onPressed: onStartLesson,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: EduviaButton(
                  label: 'Reschedule',
                  icon: Icons.event_repeat_outlined,
                  variant: EduviaButtonVariant.outline,
                  size: EduviaButtonSize.sm,
                  onPressed: isSubmitting ? null : onRescheduleLesson,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: EduviaButton(
                  label: 'Prep Board',
                  icon: Icons.draw_outlined,
                  variant: EduviaButtonVariant.outline,
                  size: EduviaButtonSize.sm,
                  onPressed: isSubmitting ? null : onOpenBoard,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              EduviaButton(
                label: 'Student no-show',
                variant: EduviaButtonVariant.ghost,
                size: EduviaButtonSize.sm,
                fullWidth: false,
                onPressed: isSubmitting ? null : onMarkStudentNoShow,
              ),
              EduviaButton(
                label: 'Cancel lesson',
                variant: EduviaButtonVariant.ghost,
                size: EduviaButtonSize.sm,
                fullWidth: false,
                onPressed: isSubmitting ? null : onCancelLesson,
              ),
            ],
          ),
        ],
      );
    }

    if (lesson.status.isLive) {
      return Column(
        children: [
          EduviaButton(
            label: 'Open Live Board',
            icon: Icons.draw_outlined,
            onPressed: onOpenBoard,
          ),
          const SizedBox(height: 10),
          EduviaButton(
            label: 'End Lesson',
            loadingLabel: 'Completing lesson...',
            icon: Icons.stop_circle_outlined,
            variant: EduviaButtonVariant.outline,
            isLoading: isSubmitting,
            onPressed: onCompleteLesson,
          ),
        ],
      );
    }

    return EduviaButton(
      label: 'View Board & Classwork',
      icon: Icons.draw_outlined,
      variant: EduviaButtonVariant.outline,
      onPressed: onOpenBoard,
    );
  }
}

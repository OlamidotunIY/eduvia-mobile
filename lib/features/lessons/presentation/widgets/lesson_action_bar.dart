import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/rbac/app_feature.dart';
import 'package:eduvia_mobile/core/rbac/feature_gate.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';

/// Borderless, paddingless role-aware lifecycle controls for [LessonDetailPage].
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

  bool _canManage(BuildContext context) =>
      context.watchCanManage(AppFeature.teachingLessons);

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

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

    if (!_canManage(context)) {
      return EduviaButton(
        label: 'Open Lesson Board',
        icon: Icons.draw_outlined,
        variant: EduviaButtonVariant.outline,
        onPressed: onOpenBoard,
      );
    }

    if (lesson.status.isScheduled) {
      return EduviaCard(
        borderless: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Session controls', style: textTheme.titleMedium),
                ),
                PopupMenuButton<String>(
                  enabled: !isSubmitting,
                  tooltip: 'More session actions',
                  onSelected: (value) {
                    if (value == 'no-show') onMarkStudentNoShow();
                    if (value == 'cancel') onCancelLesson();
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'no-show',
                      child: Row(
                        children: [
                          Icon(
                            Icons.person_off_outlined,
                            size: 18,
                            color: pallet.foreground,
                          ),
                          const SizedBox(width: 10),
                          Text('Report No-Show', style: textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'cancel',
                      child: Row(
                        children: [
                          Icon(
                            Icons.cancel_outlined,
                            size: 18,
                            color: pallet.destructive,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Cancel lesson',
                            style: textTheme.bodyMedium?.copyWith(
                              color: pallet.destructive,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: pallet.muted,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.more_horiz_rounded,
                      size: 18,
                      color: pallet.foreground,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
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
          ],
        ),
      );
    }

    if (lesson.status.isLive) {
      return EduviaCard(
        borderless: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Live session active', style: textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: EduviaButton(
                    label: 'Open Live Board',
                    icon: Icons.draw_outlined,
                    onPressed: onOpenBoard,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: EduviaButton(
                    label: 'End Lesson',
                    loadingLabel: 'Completing…',
                    icon: Icons.stop_circle_outlined,
                    variant: EduviaButtonVariant.outline,
                    isLoading: isSubmitting,
                    onPressed: onCompleteLesson,
                  ),
                ),
              ],
            ),
          ],
        ),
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

import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:flutter/material.dart';

/// Semantic status pill for any [LessonStatus].
class LessonStatusBadge extends StatelessWidget {
  const LessonStatusBadge({super.key, required this.status});

  final LessonStatus status;

  @override
  Widget build(BuildContext context) {
    final (variant, icon) = switch (status) {
      LessonStatus.live => (
        EduviaBadgeVariant.primary,
        Icons.podcasts_rounded,
      ),
      LessonStatus.scheduled => (
        EduviaBadgeVariant.primarySoft,
        Icons.schedule_rounded,
      ),
      LessonStatus.cancelled ||
      LessonStatus.studentNoShow ||
      LessonStatus.teacherNoShow => (
        EduviaBadgeVariant.destructive,
        Icons.cancel_outlined,
      ),
      LessonStatus.completed ||
      LessonStatus.marking ||
      LessonStatus.reported ||
      LessonStatus.archived => (
        EduviaBadgeVariant.secondary,
        Icons.check_circle_outline_rounded,
      ),
      LessonStatus.pending => (
        EduviaBadgeVariant.outline,
        Icons.hourglass_empty_rounded,
      ),
    };

    return EduviaBadge(
      label: status.label,
      variant: variant,
      icon: icon,
    );
  }
}

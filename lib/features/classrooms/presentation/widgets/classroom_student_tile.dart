import 'package:eduvia_mobile/core/common/widgets/eduvia_avatar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom_student.dart';
import 'package:flutter/material.dart';

/// Read-only enrolled learner row for teacher-facing classroom views.
///
/// Designed to live cleanly inside a shared list container with hairline
/// dividers or standalone when [framed] is true.
class ClassroomStudentTile extends StatelessWidget {
  const ClassroomStudentTile({
    super.key,
    required this.student,
    this.framed = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  });

  final ClassroomStudent student;
  final bool framed;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    final row = Padding(
      padding: padding,
      child: Row(
        children: [
          EduviaAvatar(
            name: student.displayName,
            highlighted: student.isActive,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.displayName,
                  style: textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (student.email != null && student.email!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    student.email!,
                    style: textTheme.bodySmall?.copyWith(
                      color: pallet.mutedForeground,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          EduviaBadge(
            label: student.isActive ? 'Active' : student.status,
            variant: student.isActive
                ? EduviaBadgeVariant.primarySoft
                : EduviaBadgeVariant.secondary,
            compact: true,
          ),
        ],
      ),
    );

    if (!framed) return row;

    return EduviaCard(
      padding: EdgeInsets.zero,
      radius: 18,
      child: row,
    );
  }
}

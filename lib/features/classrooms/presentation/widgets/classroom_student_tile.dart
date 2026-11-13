import 'package:eduvia_mobile/core/common/widgets/eduvia_avatar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom_student.dart';
import 'package:flutter/material.dart';

/// Read-only enrolled learner row for teacher-facing classroom views.
class ClassroomStudentTile extends StatelessWidget {
  const ClassroomStudentTile({super.key, required this.student});

  final ClassroomStudent student;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return EduviaCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          EduviaAvatar(name: student.displayName),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(student.displayName, style: textTheme.titleMedium),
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
          ),
        ],
      ),
    );
  }
}

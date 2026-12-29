/// Purpose: Full-width justified page header row matching Web summary headers.
/// Responsibilities: Places title/subtitle block on the left and action buttons strictly flush-right (space-between) on wide screens, wrapping cleanly on narrow phones.
/// Non-responsibilities: Does not render top app bar navigation chrome (use EduviaHeader for that).
/// Collaborators: ClassroomDetailPage, LessonDetailBody.
import 'package:flutter/material.dart';

class EduviaPageHeaderRow extends StatelessWidget {
  const EduviaPageHeaderRow({
    super.key,
    required this.leading,
    this.trailing,
    this.breakpoint = 560,
    this.spacing = 12,
  });

  final Widget leading;
  final Widget? trailing;
  final double breakpoint;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (trailing == null) {
          return SizedBox(width: double.infinity, child: leading);
        }

        if (constraints.maxWidth >= breakpoint) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: leading),
              SizedBox(width: spacing),
              trailing!,
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            leading,
            SizedBox(height: spacing),
            Align(alignment: Alignment.centerLeft, child: trailing!),
          ],
        );
      },
    );
  }
}

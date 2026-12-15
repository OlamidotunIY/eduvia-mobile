import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/lesson_detail_bloc.dart';
import 'package:flutter/material.dart';

/// Formats a [DateTime] into a compact local schedule label (e.g. `Mon, 4 Dec 2026 · 14:30`).
String formatLessonDateTime(DateTime dateTime) {
  final local = dateTime.toLocal();
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final wd = weekdays[(local.weekday - 1).clamp(0, 6)];
  final mo = months[(local.month - 1).clamp(0, 11)];
  final hh = local.hour.toString().padLeft(2, '0');
  final mm = local.minute.toString().padLeft(2, '0');
  return '$wd, ${local.day} $mo ${local.year} · $hh:$mm';
}

Future<void> showLessonRescheduleDialog(
  BuildContext context,
  LessonDetailBloc bloc,
  Lesson lesson,
) async {
  var pickedDate = lesson.scheduledAt.toLocal();
  var duration = lesson.durationMins;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: const Text('Reschedule Lesson'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today_outlined),
              title: Text(formatLessonDateTime(pickedDate)),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: pickedDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 7)),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date == null || !context.mounted) return;
                final time = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.fromDateTime(pickedDate),
                );
                if (time == null) return;
                setDialogState(() {
                  pickedDate = DateTime(
                    date.year,
                    date.month,
                    date.day,
                    time.hour,
                    time.minute,
                  );
                });
              },
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              initialValue: duration,
              decoration: const InputDecoration(labelText: 'Duration'),
              items: const [30, 45, 60, 90, 120]
                  .map(
                    (m) => DropdownMenuItem(value: m, child: Text('$m mins')),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setDialogState(() => duration = v);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );

  if (confirmed == true) {
    bloc.add(
      LessonRescheduled(
        organizationId: lesson.orgId,
        lessonId: lesson.id,
        scheduledAt: pickedDate.toUtc(),
        durationMins: duration,
      ),
    );
  }
}

Future<void> showLessonCancelDialog(
  BuildContext context,
  LessonDetailBloc bloc,
  Lesson lesson,
) async {
  final reasonCtrl = TextEditingController();
  final reason = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Cancel Lesson'),
      content: TextField(
        controller: reasonCtrl,
        maxLines: 3,
        decoration: const InputDecoration(
          hintText: 'Reason for cancelling…',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Back'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(
            reasonCtrl.text.trim().isEmpty
                ? 'Cancelled by teacher'
                : reasonCtrl.text.trim(),
          ),
          child: const Text('Confirm Cancel'),
        ),
      ],
    ),
  );
  reasonCtrl.dispose();

  if (reason != null && reason.isNotEmpty) {
    bloc.add(
      LessonCancelled(
        organizationId: lesson.orgId,
        lessonId: lesson.id,
        reason: reason,
      ),
    );
  }
}

Future<void> showLessonNoShowDialog(
  BuildContext context,
  LessonDetailBloc bloc,
  Lesson lesson,
) async {
  final choice = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => SimpleDialog(
      title: const Text('Report No-Show'),
      children: [
        SimpleDialogOption(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Student No-Show'),
        ),
        SimpleDialogOption(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Teacher No-Show'),
        ),
      ],
    ),
  );

  if (choice != null) {
    bloc.add(
      LessonNoShowMarked(
        organizationId: lesson.orgId,
        lessonId: lesson.id,
        isStudentNoShow: choice,
      ),
    );
  }
}

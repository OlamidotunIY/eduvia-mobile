import 'package:eduvia_mobile/core/common/utils/lesson_date_formatter.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_tabs.dart';
import 'package:flutter/material.dart';

class ScheduleLessonResult {
  const ScheduleLessonResult({
    required this.scheduledAt,
    required this.durationMins,
  });

  final DateTime scheduledAt;
  final int durationMins;
}

/// Reusable modal sheet for teachers to schedule or reschedule a lesson.
class ScheduleLessonSheet extends StatefulWidget {
  const ScheduleLessonSheet({
    super.key,
    required this.title,
    required this.submitLabel,
    required this.initialDateTime,
    required this.initialDurationMins,
  });

  final String title;
  final String submitLabel;
  final DateTime initialDateTime;
  final int initialDurationMins;

  static Future<ScheduleLessonResult?> show(
    BuildContext context, {
    required String title,
    required String submitLabel,
    DateTime? initialDateTime,
    int initialDurationMins = 60,
  }) {
    return showModalBottomSheet<ScheduleLessonResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ScheduleLessonSheet(
        title: title,
        submitLabel: submitLabel,
        initialDateTime:
            initialDateTime ?? DateTime.now().add(const Duration(hours: 2)),
        initialDurationMins: initialDurationMins,
      ),
    );
  }

  @override
  State<ScheduleLessonSheet> createState() => _ScheduleLessonSheetState();
}

class _ScheduleLessonSheetState extends State<ScheduleLessonSheet> {
  static const _durations = [30, 45, 60, 90, 120];

  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  late int _durationMins;

  @override
  void initState() {
    super.initState();
    final local = widget.initialDateTime.toLocal();
    _selectedDate = DateTime(local.year, local.month, local.day);
    _selectedTime = TimeOfDay(hour: local.hour, minute: local.minute);
    _durationMins = _durations.contains(widget.initialDurationMins)
        ? widget.initialDurationMins
        : 60;
  }

  DateTime get _combinedDateTime => DateTime(
    _selectedDate.year,
    _selectedDate.month,
    _selectedDate.day,
    _selectedTime.hour,
    _selectedTime.minute,
  );

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(now) ? now : _selectedDate,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.title, style: textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            'Choose a start date, time, and session length.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          Text(
            'Date and start time',
            style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: EduviaButton(
                  label: LessonDateFormatter.formatShortDate(_selectedDate),
                  icon: Icons.calendar_today_outlined,
                  variant: EduviaButtonVariant.outline,
                  size: EduviaButtonSize.sm,
                  onPressed: _pickDate,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: EduviaButton(
                  label: LessonDateFormatter.formatTimeOnly(_combinedDateTime),
                  icon: Icons.access_time_outlined,
                  variant: EduviaButtonVariant.outline,
                  size: EduviaButtonSize.sm,
                  onPressed: _pickTime,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Duration',
            style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          EduviaChipGroup<int>(
            scrollable: false,
            padding: EdgeInsets.zero,
            selectedValue: _durationMins,
            options: _durations
                .map(
                  (mins) => EduviaChipOption(value: mins, label: '$mins min'),
                )
                .toList(),
            onSelected: (mins) => setState(() => _durationMins = mins),
          ),
          const SizedBox(height: 24),
          EduviaButton(
            label: widget.submitLabel,
            onPressed: () {
              Navigator.of(context).pop(
                ScheduleLessonResult(
                  scheduledAt: _combinedDateTime,
                  durationMins: _durationMins,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

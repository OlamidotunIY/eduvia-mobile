import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_filter_chip.dart';
import 'package:eduvia_mobile/core/responsive/app_breakpoints.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/calendar_bloc.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Calendar header bar (title, Today button, Week/Month toggle) and status filter bar.
class CalendarHeaderSection extends StatelessWidget {
  const CalendarHeaderSection({
    super.key,
    required this.state,
    required this.isExpanded,
    required this.onTodayPressed,
    required this.onViewModeChanged,
    required this.onStatusFilterChanged,
  });

  final CalendarState state;
  final bool isExpanded;
  final VoidCallback onTodayPressed;
  final ValueChanged<CalendarViewMode> onViewModeChanged;
  final ValueChanged<LessonStatus?> onStatusFilterChanged;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final hPad = context.pageHorizontalPadding;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Calendar',
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: pallet.foreground,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateFormat.yMMMM().format(state.anchorDate),
                      style: textTheme.bodySmall?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onTodayPressed,
                child: const Text('Today'),
              ),
              if (!isExpanded)
                SegmentedButton<CalendarViewMode>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                  ),
                  segments: const [
                    ButtonSegment(
                      value: CalendarViewMode.week,
                      label: Text('Week'),
                    ),
                    ButtonSegment(
                      value: CalendarViewMode.month,
                      label: Text('Month'),
                    ),
                  ],
                  selected: {state.viewMode},
                  onSelectionChanged: (set) => onViewModeChanged(set.first),
                ),
            ],
          ),
        ),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: hPad),
            children: [
              EduviaFilterChip(
                label: 'All',
                selected: state.statusFilter == null,
                onTap: () => onStatusFilterChanged(null),
              ),
              const SizedBox(width: 8),
              EduviaFilterChip(
                label: 'Live',
                selected: state.statusFilter == LessonStatus.live,
                onTap: () => onStatusFilterChanged(LessonStatus.live),
              ),
              const SizedBox(width: 8),
              EduviaFilterChip(
                label: 'Scheduled',
                selected: state.statusFilter == LessonStatus.scheduled,
                onTap: () => onStatusFilterChanged(LessonStatus.scheduled),
              ),
              const SizedBox(width: 8),
              EduviaFilterChip(
                label: 'Completed',
                selected: state.statusFilter == LessonStatus.completed,
                onTap: () => onStatusFilterChanged(LessonStatus.completed),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}

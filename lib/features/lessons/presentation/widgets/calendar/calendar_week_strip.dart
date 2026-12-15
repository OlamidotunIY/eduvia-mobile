import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/calendar_bloc.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Compact 7-day horizontal strip for phone Calendar week view.
class CalendarWeekStrip extends StatelessWidget {
  const CalendarWeekStrip({
    super.key,
    required this.state,
    required this.onSelectDay,
  });

  final CalendarState state;
  final ValueChanged<DateTime> onSelectDay;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final selected = state.selectedDay;
    final startOfWeek =
        selected.subtract(Duration(days: selected.weekday % 7));
    final days = List.generate(7, (i) => startOfWeek.add(Duration(days: i)));

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: pallet.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: pallet.surfaceSubtle),
      ),
      child: Row(
        children: [
          for (final day in days)
            Expanded(
              child: _WeekDayCell(
                day: day,
                isSelected: _isSameDay(day, selected),
                hasLessons: state.lessonsForDay(day).isNotEmpty,
                onTap: () => onSelectDay(day),
              ),
            ),
        ],
      ),
    );
  }
}

class _WeekDayCell extends StatelessWidget {
  const _WeekDayCell({
    required this.day,
    required this.isSelected,
    required this.hasLessons,
    required this.onTap,
  });

  final DateTime day;
  final bool isSelected;
  final bool hasLessons;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final isToday = _isSameDay(day, DateTime.now());
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? pallet.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              DateFormat.E().format(day).substring(0, 2),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.85)
                    : pallet.mutedForeground,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${day.day}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isSelected
                    ? Colors.white
                    : isToday
                        ? pallet.primary
                        : pallet.foreground,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: hasLessons
                    ? (isSelected ? Colors.white : pallet.primary)
                    : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

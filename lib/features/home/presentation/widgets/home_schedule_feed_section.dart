import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_pressable.dart';
import 'package:eduvia_mobile/core/common/widgets/lesson_card.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/router/paths/lessons_paths.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum HomeScheduleTab { upcoming, recent }

/// Tabbed Upcoming/Recent sessions feed displayed at the bottom of Home.
class HomeScheduleFeedSection extends StatelessWidget {
  const HomeScheduleFeedSection({
    super.key,
    required this.selectedTab,
    required this.onTabChanged,
    required this.upcomingLessons,
    required this.recentLessons,
  });

  final HomeScheduleTab selectedTab;
  final ValueChanged<HomeScheduleTab> onTabChanged;
  final List<Lesson> upcomingLessons;
  final List<Lesson> recentLessons;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final selectedTabLessons = selectedTab == HomeScheduleTab.upcoming
        ? upcomingLessons
        : recentLessons;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: pallet.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: pallet.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: _ScheduleTabButton(
                  label: 'Upcoming Next (${upcomingLessons.length})',
                  selected: selectedTab == HomeScheduleTab.upcoming,
                  onTap: () => onTabChanged(HomeScheduleTab.upcoming),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: _ScheduleTabButton(
                  label: 'Recent Sessions (${recentLessons.length})',
                  selected: selectedTab == HomeScheduleTab.recent,
                  onTap: () => onTabChanged(HomeScheduleTab.recent),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        EduviaStateTransition(
          child: selectedTabLessons.isEmpty
              ? Padding(
                  key: ValueKey('empty-$selectedTab'),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    selectedTab == HomeScheduleTab.upcoming
                        ? 'No additional upcoming sessions scheduled yet.'
                        : 'No completed or recent sessions recorded yet.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: pallet.mutedForeground,
                    ),
                    textAlign: TextAlign.center,
                  ),
                )
              : Column(
                  key: ValueKey('list-$selectedTab'),
                  children: [
                    for (var i = 0; i < selectedTabLessons.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 24,
                          thickness: 0.7,
                          color: pallet.border.withValues(alpha: 0.6),
                        ),
                      LessonCard(
                        lesson: selectedTabLessons[i],
                        borderless: true,
                        onTap: () => context.push(
                          LessonsPaths.detail(selectedTabLessons[i].id),
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _ScheduleTabButton extends StatelessWidget {
  const _ScheduleTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? pallet.primary : AppPallet.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelMedium?.copyWith(
              color: selected
                  ? pallet.primaryForeground
                  : pallet.mutedForeground,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

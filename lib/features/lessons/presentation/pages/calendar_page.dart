import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/responsive/app_breakpoints.dart';
import 'package:eduvia_mobile/core/responsive/responsive_scaffold_body.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/calendar_bloc.dart';
import 'package:eduvia_mobile/router/paths/lessons_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Responsive Lesson Calendar matching `eduvia-web`'s CalendarPage:
/// - Phones (`< 840dp`): Swipeable 7-day Week Strip (or Month Grid) + Day Agenda list.
/// - Tablets (`>= 840dp`): Two-pane `ResponsiveMasterDetail` with Month Grid on the left
///   and the Selected Day Agenda on the right.
class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  CalendarBloc? _bloc;
  String? _loadedOrgId;

  @override
  void dispose() {
    _bloc?.close();
    super.dispose();
  }

  CalendarBloc _ensureBloc(User? user) {
    final bloc = _bloc ??= sl<CalendarBloc>();
    final orgId = user?.activeOrganizationId;
    if (orgId != null && orgId.isNotEmpty && _loadedOrgId != orgId) {
      _loadedOrgId = orgId;
      bloc.add(CalendarLoadRequested(organizationId: orgId));
    }
    return bloc;
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select((AppUserCubit cubit) {
      final s = cubit.state;
      return s is AppUserAuthenticated ? s.user : null;
    });
    final bloc = _ensureBloc(user);
    final orgId = user?.activeOrganizationId;
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return BlocProvider.value(
      value: bloc,
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<CalendarBloc, CalendarState>(
            builder: (context, state) {
              final dayLessons = state.lessonsForDay(state.selectedDay);
              final isExpanded = context.isExpanded;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      context.pageHorizontalPadding,
                      14,
                      context.pageHorizontalPadding,
                      10,
                    ),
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
                          onPressed: () {
                            final now = DateTime.now();
                            bloc.add(CalendarDaySelected(now));
                            if (orgId != null) {
                              bloc.add(
                                CalendarLoadRequested(
                                  organizationId: orgId,
                                  anchorDate: now,
                                ),
                              );
                            }
                          },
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
                            onSelectionChanged: (set) => bloc.add(
                              CalendarViewModeChanged(set.first),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Status Filter Chips
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(
                        horizontal: context.pageHorizontalPadding,
                      ),
                      children: [
                        _FilterChipPill(
                          label: 'All',
                          selected: state.statusFilter == null,
                          onTap: () => bloc.add(
                            const CalendarStatusFilterChanged(null),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _FilterChipPill(
                          label: 'Live',
                          selected: state.statusFilter == LessonStatus.live,
                          onTap: () => bloc.add(
                            const CalendarStatusFilterChanged(
                              LessonStatus.live,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _FilterChipPill(
                          label: 'Scheduled',
                          selected:
                              state.statusFilter == LessonStatus.scheduled,
                          onTap: () => bloc.add(
                            const CalendarStatusFilterChanged(
                              LessonStatus.scheduled,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _FilterChipPill(
                          label: 'Completed',
                          selected:
                              state.statusFilter == LessonStatus.completed,
                          onTap: () => bloc.add(
                            const CalendarStatusFilterChanged(
                              LessonStatus.completed,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Main Calendar + Agenda Body
                  Expanded(
                    child: state.errorMessage != null && state.lessons.isEmpty
                        ? Center(
                            child: EduviaErrorState(
                              message: state.errorMessage!,
                              onRetry: orgId != null
                                  ? () => bloc.add(
                                        CalendarLoadRequested(
                                          organizationId: orgId,
                                        ),
                                      )
                                  : null,
                            ),
                          )
                        : isExpanded
                            ? Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: context.pageHorizontalPadding,
                                ),
                                child: ResponsiveMasterDetail(
                                  masterFlex: 5,
                                  detailFlex: 5,
                                  master: _MonthGridCard(
                                    state: state,
                                    onSelectDay: (d) =>
                                        bloc.add(CalendarDaySelected(d)),
                                    onChangeMonth: (next) {
                                      bloc.add(CalendarDaySelected(next));
                                      if (orgId != null) {
                                        bloc.add(
                                          CalendarLoadRequested(
                                            organizationId: orgId,
                                            anchorDate: next,
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                  detail: _DayAgendaPane(
                                    selectedDay: state.selectedDay,
                                    lessons: dayLessons,
                                    isLoading: state.isLoading,
                                    onRefresh: orgId != null
                                        ? () => bloc.add(
                                              CalendarLoadRequested(
                                                organizationId: orgId,
                                              ),
                                            )
                                        : null,
                                  ),
                                ),
                              )
                            : Column(
                                children: [
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: context.pageHorizontalPadding,
                                    ),
                                    child: state.viewMode ==
                                            CalendarViewMode.week
                                        ? _WeekStrip(
                                            state: state,
                                            onSelectDay: (d) => bloc.add(
                                              CalendarDaySelected(d),
                                            ),
                                          )
                                        : _MonthGridCard(
                                            state: state,
                                            compact: true,
                                            onSelectDay: (d) => bloc.add(
                                              CalendarDaySelected(d),
                                            ),
                                            onChangeMonth: (next) {
                                              bloc.add(
                                                CalendarDaySelected(next),
                                              );
                                              if (orgId != null) {
                                                bloc.add(
                                                  CalendarLoadRequested(
                                                    organizationId: orgId,
                                                    anchorDate: next,
                                                  ),
                                                );
                                              }
                                            },
                                          ),
                                  ),
                                  const SizedBox(height: 12),
                                  Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal:
                                            context.pageHorizontalPadding,
                                      ),
                                      child: _DayAgendaPane(
                                        selectedDay: state.selectedDay,
                                        lessons: dayLessons,
                                        isLoading: state.isLoading,
                                        onRefresh: orgId != null
                                            ? () => bloc.add(
                                                  CalendarLoadRequested(
                                                    organizationId: orgId,
                                                  ),
                                                )
                                            : null,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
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
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: pallet.primary.withValues(alpha: 0.16),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected ? pallet.primary : pallet.mutedForeground,
      ),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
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

class _MonthGridCard extends StatelessWidget {
  const _MonthGridCard({
    required this.state,
    required this.onSelectDay,
    required this.onChangeMonth,
    this.compact = false,
  });

  final CalendarState state;
  final ValueChanged<DateTime> onSelectDay;
  final ValueChanged<DateTime> onChangeMonth;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final firstOfMonth =
        DateTime(state.anchorDate.year, state.anchorDate.month, 1);
    final leadingEmpty = firstOfMonth.weekday % 7;
    final daysInMonth =
        DateTime(state.anchorDate.year, state.anchorDate.month + 1, 0).day;
    final totalCells = ((leadingEmpty + daysInMonth + 6) ~/ 7) * 7;

    return Container(
      padding: EdgeInsets.all(compact ? 10 : 14),
      decoration: BoxDecoration(
        color: pallet.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: pallet.surfaceSubtle),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: () => onChangeMonth(
                  DateTime(state.anchorDate.year, state.anchorDate.month - 1, 1),
                ),
              ),
              Expanded(
                child: Text(
                  DateFormat.yMMMM().format(state.anchorDate),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: () => onChangeMonth(
                  DateTime(state.anchorDate.year, state.anchorDate.month + 1, 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: const ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 6),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 1.1,
            ),
            itemCount: totalCells,
            itemBuilder: (context, index) {
              final dayNum = index - leadingEmpty + 1;
              if (dayNum < 1 || dayNum > daysInMonth) {
                return const SizedBox.shrink();
              }
              final date = DateTime(
                state.anchorDate.year,
                state.anchorDate.month,
                dayNum,
              );
              final selected = _isSameDay(date, state.selectedDay);
              final hasEvents = state.lessonsForDay(date).isNotEmpty;

              return InkWell(
                onTap: () => onSelectDay(date),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  decoration: BoxDecoration(
                    color: selected ? pallet.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$dayNum',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected ? Colors.white : pallet.foreground,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: hasEvents
                              ? (selected ? Colors.white : pallet.primary)
                              : Colors.transparent,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DayAgendaPane extends StatelessWidget {
  const _DayAgendaPane({
    required this.selectedDay,
    required this.lessons,
    required this.isLoading,
    this.onRefresh,
  });

  final DateTime selectedDay;
  final List<Lesson> lessons;
  final bool isLoading;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Text(
                DateFormat.yMMMEd().format(selectedDay),
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: pallet.foreground,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '(${lessons.length})',
                style: textTheme.bodySmall?.copyWith(
                  color: pallet.mutedForeground,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: isLoading && lessons.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : lessons.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.event_available_rounded,
                            size: 40,
                            color: pallet.mutedForeground.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'No lessons scheduled',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Select another day to view upcoming or past classes.',
                            style: textTheme.bodySmall?.copyWith(
                              color: pallet.mutedForeground,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () async => onRefresh?.call(),
                      child: ListView.separated(
                        padding: const EdgeInsets.only(bottom: 24),
                        itemCount: lessons.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) =>
                            _CalendarLessonCard(lesson: lessons[index]),
                      ),
                    ),
        ),
      ],
    );
  }
}

class _CalendarLessonCard extends StatelessWidget {
  const _CalendarLessonCard({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final start = lesson.scheduledAt.toLocal();
    final end = start.add(Duration(minutes: lesson.durationMins));
    final timeRange =
        '${DateFormat.jm().format(start)} – ${DateFormat.jm().format(end)}';
    final isLive = lesson.status.isLive;

    return InkWell(
      onTap: () => context.push(LessonsPaths.lessonDetailFor(lesson.id)),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: pallet.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isLive
                ? const Color(0xFF10B981).withValues(alpha: 0.6)
                : pallet.surfaceSubtle,
            width: isLive ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 48,
              decoration: BoxDecoration(
                color: isLive ? const Color(0xFF10B981) : pallet.primary,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: (isLive
                                  ? const Color(0xFF10B981)
                                  : pallet.primary)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          lesson.status.label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isLive
                                ? const Color(0xFF10B981)
                                : pallet.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${lesson.durationMins} min',
                        style: TextStyle(
                          fontSize: 11,
                          color: pallet.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    timeRange,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            ),
            if (isLive || lesson.status.isScheduled)
              FilledButton.tonalIcon(
                onPressed: () =>
                    context.push(LessonsPaths.lessonBoardFor(lesson.id)),
                icon: Icon(
                  isLive ? Icons.videocam_rounded : Icons.draw_rounded,
                  size: 16,
                ),
                label: Text(isLive ? 'Join' : 'Board'),
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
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

import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/responsive/app_breakpoints.dart';
import 'package:eduvia_mobile/core/responsive/responsive_scaffold_body.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/calendar_bloc.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/calendar/calendar_day_agenda.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/calendar/calendar_header_section.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/calendar/calendar_month_grid.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/calendar/calendar_week_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Responsive Lesson Calendar page:
/// - Renders [CalendarHeaderSection] (title, Today, Week/Month toggle, status filters),
///   [CalendarWeekStrip] / [CalendarMonthGrid], and [CalendarDayAgenda].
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

  void _jumpToMonth(CalendarBloc bloc, String? orgId, DateTime date) {
    bloc.add(CalendarDaySelected(date));
    if (orgId != null) {
      bloc.add(CalendarLoadRequested(organizationId: orgId, anchorDate: date));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select((AppUserCubit cubit) {
      final s = cubit.state;
      return s is AppUserAuthenticated ? s.user : null;
    });
    final bloc = _ensureBloc(user);
    final orgId = user?.activeOrganizationId;

    return BlocProvider.value(
      value: bloc,
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<CalendarBloc, CalendarState>(
            builder: (context, state) {
              final dayLessons = state.lessonsForDay(state.selectedDay);
              final isExpanded = context.isExpanded;
              final hPad = context.pageHorizontalPadding;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Header & Status Filter Bar
                  CalendarHeaderSection(
                    state: state,
                    isExpanded: isExpanded,
                    onTodayPressed: () =>
                        _jumpToMonth(bloc, orgId, DateTime.now()),
                    onViewModeChanged: (mode) =>
                        bloc.add(CalendarViewModeChanged(mode)),
                    onStatusFilterChanged: (status) =>
                        bloc.add(CalendarStatusFilterChanged(status)),
                  ),

                  // 2. Main Calendar Grid / Week Strip + Selected Day Agenda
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
                        : Padding(
                            padding: EdgeInsets.symmetric(horizontal: hPad),
                            child: isExpanded
                                ? ResponsiveMasterDetail(
                                    masterFlex: 5,
                                    detailFlex: 5,
                                    master: CalendarMonthGrid(
                                      state: state,
                                      onSelectDay: (d) =>
                                          bloc.add(CalendarDaySelected(d)),
                                      onChangeMonth: (next) =>
                                          _jumpToMonth(bloc, orgId, next),
                                    ),
                                    detail: CalendarDayAgenda(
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
                                  )
                                : Column(
                                    children: [
                                      if (state.viewMode ==
                                          CalendarViewMode.week)
                                        CalendarWeekStrip(
                                          state: state,
                                          onSelectDay: (d) =>
                                              bloc.add(CalendarDaySelected(d)),
                                        )
                                      else
                                        CalendarMonthGrid(
                                          state: state,
                                          compact: true,
                                          onSelectDay: (d) =>
                                              bloc.add(CalendarDaySelected(d)),
                                          onChangeMonth: (next) =>
                                              _jumpToMonth(bloc, orgId, next),
                                        ),
                                      const SizedBox(height: 12),
                                      Expanded(
                                        child: CalendarDayAgenda(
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
                                    ],
                                  ),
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

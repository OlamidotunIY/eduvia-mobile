import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_page_header_row.dart';
import 'package:eduvia_mobile/core/common/widgets/lesson_status_badge.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom_student.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/lesson_detail_bloc.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/lesson_detail/lesson_detail_cards.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Web-aligned Lesson Detail Body:
/// Header (title + status badges, formatted date/time, Join Live Class button +
/// `•••` menu for Reschedule / Student No-Show / Teacher No-Show / Cancel) ->
/// Horizontal divider -> Main (Lesson Plan + On Board) & Vertical-separated
/// Sidebar (Learning Board mode, People, Timeline — NO external meeting link).
class LessonDetailBody extends StatelessWidget {
  const LessonDetailBody({
    super.key,
    required this.user,
    required this.loaded,
    required this.isTeacher,
    required this.formatter,
    required this.boardCtaLabel,
    required this.onOpenBoard,
    required this.onStartLesson,
    required this.onCompleteLesson,
    required this.onRescheduleLesson,
    required this.onCancelLesson,
    required this.onMarkNoShow,
    required this.onRefresh,
  });

  final User? user;
  final LessonDetailLoaded loaded;
  final bool isTeacher;
  final String Function(DateTime) formatter;
  final String boardCtaLabel;
  final VoidCallback onOpenBoard;
  final VoidCallback onStartLesson;
  final VoidCallback onCompleteLesson;
  final VoidCallback onRescheduleLesson;
  final VoidCallback onCancelLesson;
  final VoidCallback onMarkNoShow;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final lesson = loaded.lesson;
    final board = loaded.board;

    final startLocal = lesson.scheduledAt.toLocal();
    final endLocal = startLocal.add(Duration(minutes: lesson.durationMins));
    final dateTimeLine =
        '${DateFormat('EEEE, MMM d, y').format(startLocal)} · ${DateFormat('h:mm a').format(startLocal)} – ${DateFormat('h:mm a').format(endLocal)} (${lesson.durationMins} min)';

    final isScheduled = lesson.status.isScheduled || (lesson.status.isLive && !lesson.isCurrentlyLiveNow());
    final isLive = lesson.isCurrentlyLiveNow();
    final hasMenuActions = isTeacher && (isScheduled || isLive);

    final headerSection = EduviaPageHeaderRow(
      breakpoint: 540,
      leading: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                lesson.isRecurring
                    ? 'Recurring Lesson Session'
                    : 'Lesson Session',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              LessonStatusBadge(
                status: isLive
                    ? lesson.status
                    : (lesson.status.isLive
                          ? LessonStatus.scheduled
                          : lesson.status),
              ),
              if (isLive)
                const EduviaBadge(
                  label: 'Live sync',
                  variant: EduviaBadgeVariant.primarySoft,
                  compact: true,
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            dateTimeLine,
            style: textTheme.bodySmall?.copyWith(
              color: pallet.mutedForeground,
            ),
          ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton.icon(
            onPressed: onOpenBoard,
            icon: const Icon(LucideIcons.video, size: 16),
            label: Text(
              isLive ? 'Join Live Class' : boardCtaLabel,
            ),
          ),
          if (hasMenuActions) ...[
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              tooltip: 'Lesson actions',
                    onSelected: (action) {
                      switch (action) {
                        case 'start':
                          onStartLesson();
                        case 'complete':
                          onCompleteLesson();
                        case 'reschedule':
                          onRescheduleLesson();
                        case 'student_no_show':
                        case 'teacher_no_show':
                          onMarkNoShow();
                        case 'cancel':
                          onCancelLesson();
                      }
                    },
                    itemBuilder: (_) => [
                      if (isScheduled)
                        const PopupMenuItem(
                          value: 'start',
                          child: Row(
                            children: [
                              Icon(LucideIcons.play, size: 15),
                              SizedBox(width: 8),
                              Text('Start lesson'),
                            ],
                          ),
                        ),
                      if (isLive)
                        const PopupMenuItem(
                          value: 'complete',
                          child: Row(
                            children: [
                              Icon(LucideIcons.circleCheck, size: 15),
                              SizedBox(width: 8),
                              Text('Complete lesson'),
                            ],
                          ),
                        ),
                      if (isScheduled)
                        const PopupMenuItem(
                          value: 'reschedule',
                          child: Row(
                            children: [
                              Icon(LucideIcons.rotateCcw, size: 15),
                              SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Reschedule lesson',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const PopupMenuDivider(),
                      PopupMenuItem(
                        value: 'student_no_show',
                        child: Row(
                          children: [
                            Icon(
                              LucideIcons.userX,
                              size: 15,
                              color: pallet.destructive,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Student no-show',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: pallet.destructive),
                              ),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'teacher_no_show',
                        child: Row(
                          children: [
                            Icon(
                              LucideIcons.userX,
                              size: 15,
                              color: pallet.destructive,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Teacher no-show',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: pallet.destructive),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isScheduled) ...[
                        const PopupMenuDivider(),
                        PopupMenuItem(
                          value: 'cancel',
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons.circleX,
                                size: 15,
                                color: pallet.destructive,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Cancel lesson',
                                style: TextStyle(color: pallet.destructive),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: pallet.border),
                      ),
                      child: Icon(
                        LucideIcons.ellipsis,
                        size: 16,
                        color: pallet.foreground,
                      ),
                    ),
                  ),
              ],
            ],
          ),
    );

    final mainColumn = LessonContentSummaryCard(
      board: board,
      isTeacher: isTeacher,
      onOpenBoard: onOpenBoard,
    );

    final sideColumn = _LessonWebSidebar(
      user: user,
      lesson: lesson,
      board: board,
      students: loaded.students.where((s) => s.isActive).toList(),
      teacherName: loaded.teacherName,
      coverTeacherName: loaded.coverTeacherName,
      formatter: formatter,
      onOpenBoard: onOpenBoard,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isExpanded = constraints.maxWidth >= 840;
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              isExpanded ? 28 : 20,
              18,
              isExpanded ? 28 : 20,
              40,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    headerSection,
                    Divider(
                      height: 36,
                      thickness: 1,
                      color: pallet.border.withValues(alpha: 0.75),
                    ),
                    if (isExpanded)
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 8, child: mainColumn),
                            VerticalDivider(
                              width: 48,
                              thickness: 1,
                              color: pallet.border.withValues(alpha: 0.75),
                            ),
                            Expanded(flex: 4, child: sideColumn),
                          ],
                        ),
                      )
                    else ...[
                      mainColumn,
                      Divider(
                        height: 36,
                        thickness: 1,
                        color: pallet.border.withValues(alpha: 0.75),
                      ),
                      sideColumn,
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LessonWebSidebar extends StatelessWidget {
  const _LessonWebSidebar({
    required this.user,
    required this.lesson,
    required this.board,
    required this.students,
    this.teacherName,
    this.coverTeacherName,
    required this.formatter,
    required this.onOpenBoard,
  });

  final User? user;
  final Lesson lesson;
  final dynamic board;
  final List<ClassroomStudent> students;
  final String? teacherName;
  final String? coverTeacherName;
  final String Function(DateTime) formatter;
  final VoidCallback onOpenBoard;

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final modeLabel = board?.mode?.label ?? 'Teach';
    final currentUserFullName = user != null
        ? '${user!.firstName} ${user!.lastName}'.trim()
        : '';
    final resolvedTeacher = teacherName?.trim().isNotEmpty == true
        ? teacherName!.trim()
        : ((user != null && lesson.teacherId == user!.id && currentUserFullName.isNotEmpty)
              ? currentUserFullName
              : (lesson.coverTeacherId != null ? 'Cover teacher' : 'Lead teacher'));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Learning board mode
        Text(
          'Learning board',
          style: textTheme.labelSmall?.copyWith(color: pallet.mutedForeground),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                '$modeLabel mode',
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            InkWell(
              onTap: onOpenBoard,
              child: Text(
                'Open →',
                style: textTheme.labelMedium?.copyWith(
                  color: pallet.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        Divider(height: 32, color: pallet.border.withValues(alpha: 0.7)),

        // People (real teacher + active learners matching Web LessonContextRail)
        Text(
          'People',
          style: textTheme.labelSmall?.copyWith(color: pallet.mutedForeground),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: pallet.primary.withValues(alpha: 0.14),
              child: Text(
                _initials(resolvedTeacher),
                style: textTheme.labelSmall?.copyWith(
                  color: pallet.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    resolvedTeacher,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Assigned teacher',
                    style: textTheme.labelSmall?.copyWith(
                      color: pallet.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (coverTeacherName != null && coverTeacherName!.isNotEmpty) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: pallet.muted,
                child: Text(
                  _initials(coverTeacherName!),
                  style: textTheme.labelSmall?.copyWith(
                    color: pallet.foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      coverTeacherName!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Cover teacher',
                      style: textTheme.labelSmall?.copyWith(
                        color: pallet.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        Text(
          '${students.length} learner${students.length == 1 ? '' : 's'}',
          style: textTheme.labelSmall?.copyWith(color: pallet.mutedForeground),
        ),
        const SizedBox(height: 8),
        if (students.isEmpty)
          Text(
            'No enrolled learners yet.',
            style: textTheme.bodySmall?.copyWith(color: pallet.mutedForeground),
          )
        else ...[
          for (final student in students.take(8))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: pallet.muted,
                    child: Text(
                      _initials(student.displayName),
                      style: textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      student.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (students.length > 8)
            Text(
              '+${students.length - 8} more enrolled',
              style: textTheme.labelSmall?.copyWith(
                color: pallet.mutedForeground,
              ),
            ),
        ],
        Divider(height: 32, color: pallet.border.withValues(alpha: 0.7)),

        // Timeline (NO video call link!)
        Text(
          'Timeline',
          style: textTheme.labelSmall?.copyWith(color: pallet.mutedForeground),
        ),
        const SizedBox(height: 10),
        LessonMetadataTimelineCard(
          lesson: lesson,
          board: board,
          formatter: formatter,
        ),
      ],
    );
  }
}

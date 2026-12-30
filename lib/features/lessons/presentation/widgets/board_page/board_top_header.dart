import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/responsive/app_breakpoints.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Top bar for [LessonBoardPage] mirroring `eduvia-web`'s `BoardTopBar`:
/// - Seamless status-bar color via [AnnotatedRegion]
/// - Left: Back button, lesson title, Live status badge, and save indicator
/// - Center: 4-mode segmented control (`Plan`, `Teach`, `Classwork`, `Assignment`)
/// - Right: Stylus toggle (tablets), Lock, Guide, Questions, Materials, and View/Fullscreen toggle
class BoardTopHeaderBar extends StatelessWidget {
  const BoardTopHeaderBar({
    super.key,
    this.lesson,
    required this.board,
    required this.canvasController,
    required this.isTeacher,
    required this.isCompact,
    required this.isSavingCanvas,
    required this.isRealtimeConnected,
    required this.isPlanOpen,
    required this.isFullscreen,
    required this.cardsCollapsed,
    required this.totalPinnedCount,
    required this.onBack,
    required this.onSwitchMode,
    required this.onToggleLock,
    required this.onAttachQuestion,
    required this.onAddStickyNote,
    required this.onImportFromLesson,
    required this.onTogglePlan,
    required this.onToggleCards,
    required this.onToggleFullscreen,
  });

  final Lesson? lesson;
  final LessonBoard board;
  final BoardCanvasController canvasController;
  final bool isTeacher;
  final bool isCompact;
  final bool isSavingCanvas;
  final bool isRealtimeConnected;
  final bool isPlanOpen;
  final bool isFullscreen;
  final bool cardsCollapsed;
  final int totalPinnedCount;
  final VoidCallback onBack;
  final ValueChanged<BoardMode> onSwitchMode;
  final VoidCallback onToggleLock;
  final VoidCallback onAttachQuestion;
  final VoidCallback onAddStickyNote;
  final VoidCallback onImportFromLesson;
  final VoidCallback onTogglePlan;
  final VoidCallback onToggleCards;
  final VoidCallback onToggleFullscreen;

  static const List<BoardMode> _modeTabs = [
    BoardMode.teach,
    BoardMode.classwork,
    BoardMode.assignment,
    BoardMode.review,
  ];

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final barBg = pallet.background.withValues(alpha: 0.96);

    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
    );

    final title = (lesson?.isRecurring ?? false)
        ? 'Recurring Lesson'
        : 'Lesson Board';
    final questionCount = board.questions.length;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Material(
        color: barBg,
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: pallet.border.withValues(alpha: 0.7)),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: 48,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: [
                    // Left: Back + Title + Status
                    IconButton(
                      onPressed: onBack,
                      tooltip: 'Back to lesson',
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 34,
                      ),
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        LucideIcons.arrowLeft,
                        size: 19,
                        color: pallet.foreground,
                      ),
                    ),
                    const SizedBox(width: 4),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isCompact ? 115 : 210,
                      ),
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: pallet.foreground,
                        ),
                      ),
                    ),
                    if (!isCompact) ...[
                      const SizedBox(width: 8),
                      _LiveStatusBadge(isConnected: isRealtimeConnected),
                      const SizedBox(width: 8),
                      _SaveStatusLabel(isSaving: isSavingCanvas),
                    ],

                    const Spacer(),

                    // Center: 4 Clean Modes (Teachers) or Mode Badge (Students)
                    if (isTeacher)
                      Flexible(
                        flex: 0,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: pallet.muted.withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: pallet.border.withValues(alpha: 0.7),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (final m in _modeTabs)
                                  _ModeSegmentButton(
                                    label: m.label,
                                    selected: board.mode == m,
                                    onTap: () => onSwitchMode(m),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: pallet.muted,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          board.mode == BoardMode.teach
                              ? 'Teach · View Only'
                              : board.mode.label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: pallet.foreground,
                          ),
                        ),
                      ),

                    const Spacer(),

                    // Right: Stylus + Lock + Guide + Questions + Materials + Fullscreen
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (context.isTabletDevice) ...[
                          _BoardStylusTogglePill(controller: canvasController),
                          const SizedBox(width: 4),
                        ],
                        if (isTeacher && !isCompact)
                          _TopActionIcon(
                            icon: board.isLocked
                                ? LucideIcons.lock
                                : LucideIcons.lockOpen,
                            tooltip: board.isLocked
                                ? 'Unlock board'
                                : 'Lock board',
                            active: board.isLocked,
                            activeColor: pallet.destructive,
                            onTap: onToggleLock,
                          ),
                        if (isTeacher || isPlanOpen)
                          _TopActionChip(
                            icon: LucideIcons.bookOpenText,
                            label: isCompact ? null : 'Guide',
                            tooltip: 'Open Lesson Guide',
                            active: isPlanOpen,
                            onTap: onTogglePlan,
                          ),
                        if (isTeacher)
                          _TopActionChip(
                            icon: LucideIcons.fileQuestionMark,
                            label: isCompact ? null : 'Questions',
                            badgeCount: questionCount,
                            tooltip: 'Attach or view questions',
                            active: false,
                            onTap: onAttachQuestion,
                          ),
                        if (!isCompact)
                          PopupMenuButton<String>(
                            tooltip: 'Materials & cards',
                            onSelected: (value) {
                              if (value == 'note') onAddStickyNote();
                              if (value == 'import') onImportFromLesson();
                              if (value == 'toggle_cards') onToggleCards();
                            },
                            itemBuilder: (_) => [
                              if (isTeacher) ...[
                                PopupMenuItem(
                                  value: 'note',
                                  child: Text(
                                    'Add sticky note',
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'import',
                                  child: Text(
                                    'Import from lesson',
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                              if (totalPinnedCount > 0)
                                PopupMenuItem(
                                  value: 'toggle_cards',
                                  child: Text(
                                    cardsCollapsed
                                        ? 'Show pinned cards ($totalPinnedCount)'
                                        : 'Collapse pinned cards ($totalPinnedCount)',
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ),
                            ],
                            child: _TopActionChipVisual(
                              icon: LucideIcons.layers,
                              label: 'Materials',
                              badgeCount: cardsCollapsed ? totalPinnedCount : 0,
                            ),
                          ),
                        _TopActionIcon(
                          icon: isFullscreen
                              ? LucideIcons.minimize2
                              : LucideIcons.maximize2,
                          tooltip: isFullscreen
                              ? 'Exit split/code view'
                              : 'Switch board/code view',
                          active: isFullscreen,
                          onTap: onToggleFullscreen,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LiveStatusBadge extends StatelessWidget {
  const _LiveStatusBadge({required this.isConnected});

  final bool isConnected;

  @override
  Widget build(BuildContext context) {
    final color = isConnected
        ? const Color(0xFF10B981)
        : const Color(0xFFF59E0B);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 5),
          Text(
            isConnected ? 'Live' : 'Reconnecting',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _SaveStatusLabel extends StatelessWidget {
  const _SaveStatusLabel({required this.isSaving});

  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isSaving) ...[
          SizedBox(
            width: 11,
            height: 11,
            child: CircularProgressIndicator(
              strokeWidth: 1.6,
              color: pallet.mutedForeground,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            'Saving…',
            style: TextStyle(fontSize: 11, color: pallet.mutedForeground),
          ),
        ] else ...[
          const Icon(
            LucideIcons.check,
            size: 13,
            color: Color(0xFF10B981),
          ),
          const SizedBox(width: 3),
          Text(
            'Saved',
            style: TextStyle(fontSize: 11, color: pallet.mutedForeground),
          ),
        ],
      ],
    );
  }
}

class _ModeSegmentButton extends StatelessWidget {
  const _ModeSegmentButton({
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
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? pallet.background : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? pallet.foreground : pallet.mutedForeground,
          ),
        ),
      ),
    );
  }
}

class _TopActionIcon extends StatelessWidget {
  const _TopActionIcon({
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.onTap,
    this.activeColor,
  });

  final IconData icon;
  final String tooltip;
  final bool active;
  final VoidCallback onTap;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final tint = active
        ? (activeColor ?? pallet.primary)
        : pallet.foreground;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: active ? tint.withValues(alpha: 0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 17, color: tint),
        ),
      ),
    );
  }
}

class _TopActionChip extends StatelessWidget {
  const _TopActionChip({
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.onTap,
    this.label,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String? label;
  final String tooltip;
  final bool active;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: _TopActionChipVisual(
          icon: icon,
          label: label,
          active: active,
          badgeCount: badgeCount,
        ),
      ),
    );
  }
}

class _TopActionChipVisual extends StatelessWidget {
  const _TopActionChipVisual({
    required this.icon,
    this.label,
    this.active = false,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String? label;
  final bool active;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final fg = active ? pallet.primary : pallet.foreground;
    return Container(
      height: 32,
      padding: EdgeInsets.symmetric(horizontal: label != null ? 8 : 7),
      decoration: BoxDecoration(
        color: active
            ? pallet.primary.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          if (label != null) ...[
            const SizedBox(width: 5),
            Text(
              label!,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ],
          if (badgeCount > 0) ...[
            const SizedBox(width: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: pallet.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$badgeCount',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: pallet.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BoardStylusTogglePill extends StatelessWidget {
  const _BoardStylusTogglePill({required this.controller});
  final BoardCanvasController controller;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Tooltip(
        message: controller.stylusOnly
            ? 'Stylus-only drawing ON (fingers pan)'
            : 'Enable Stylus-only drawing',
        child: Material(
          color: controller.stylusOnly
              ? pallet.primary
              : pallet.muted.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () => controller.setStylusOnly(!controller.stylusOnly),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.penTool,
                    size: 14,
                    color: controller.stylusOnly
                        ? Colors.white
                        : pallet.foreground,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Stylus',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: controller.stylusOnly
                          ? Colors.white
                          : pallet.foreground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

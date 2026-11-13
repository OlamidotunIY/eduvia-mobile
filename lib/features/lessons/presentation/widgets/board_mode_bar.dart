import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_info_banner.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_tabs.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:flutter/material.dart';

/// Role-aware top control strip for [LessonBoardPage].
class BoardModeBar extends StatelessWidget {
  const BoardModeBar({
    super.key,
    required this.board,
    required this.canControlBoard,
    required this.isParentView,
    required this.isSubmitting,
    required this.onModeSelected,
    required this.onToggleLock,
  });

  final LessonBoard board;
  final bool canControlBoard;
  final bool isParentView;
  final bool isSubmitting;
  final ValueChanged<BoardMode> onModeSelected;
  final ValueChanged<bool> onToggleLock;

  static const _teacherModes = [
    BoardMode.teach,
    BoardMode.classwork,
    BoardMode.assignment,
    BoardMode.review,
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EduviaCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        EduviaBadge(
                          label: '${board.mode.label} mode',
                          variant: EduviaBadgeVariant.primarySoft,
                          icon: Icons.layers_outlined,
                        ),
                        EduviaBadge(
                          label: board.isLocked ? 'Locked' : 'Unlocked',
                          variant: board.isLocked
                              ? EduviaBadgeVariant.destructive
                              : EduviaBadgeVariant.outline,
                          icon: board.isLocked
                              ? Icons.lock_outline
                              : Icons.lock_open_outlined,
                        ),
                      ],
                    ),
                  ),
                  if (canControlBoard) ...[
                    const SizedBox(width: 8),
                    EduviaButton(
                      label: board.isLocked ? 'Unlock' : 'Lock',
                      icon: board.isLocked
                          ? Icons.lock_open
                          : Icons.lock_outline,
                      variant: EduviaButtonVariant.ghost,
                      size: EduviaButtonSize.sm,
                      fullWidth: false,
                      onPressed: isSubmitting
                          ? null
                          : () => onToggleLock(!board.isLocked),
                    ),
                  ],
                ],
              ),
              if (canControlBoard) ...[
                const SizedBox(height: 10),
                Text(
                  'Switch board mode'.toUpperCase(),
                  style: textTheme.labelMedium,
                ),
                const SizedBox(height: 8),
                EduviaChipGroup<BoardMode>(
                  scrollable: false,
                  padding: EdgeInsets.zero,
                  selectedValue: board.mode,
                  disabled: isSubmitting,
                  options: _teacherModes
                      .map(
                        (mode) =>
                            EduviaChipOption(value: mode, label: mode.label),
                      )
                      .toList(),
                  onSelected: (mode) {
                    if (mode != board.mode) onModeSelected(mode);
                  },
                ),
              ],
            ],
          ),
        ),
        if (!canControlBoard && board.isLocked && !isParentView) ...[
          const SizedBox(height: 10),
          const EduviaInfoBanner(
            icon: Icons.lock_outline,
            title: 'Board locked by teacher',
            message:
                'You can still review lesson notes and feedback, while submissions are paused.',
          ),
        ] else if (isParentView) ...[
          const SizedBox(height: 10),
          const EduviaInfoBanner(
            icon: Icons.visibility_outlined,
            message:
                'Parent recap view: review covered objectives, topics, and assigned homework.',
          ),
        ],
      ],
    );
  }
}

/// Purpose:
///   Bottom-left mode switcher pill (`Teach` | `Classwork` | `Assignment`) for teachers,
///   or compact read-only mode badge for students on [BoardBottomOverlay].
library;

import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:flutter/material.dart';

class BoardModeSwitcherPill extends StatelessWidget {
  const BoardModeSwitcherPill({
    super.key,
    required this.board,
    required this.isTeacher,
    required this.compact,
    this.onSwitchMode,
  });

  final LessonBoard board;
  final bool isTeacher;
  final bool compact;
  final ValueChanged<BoardMode>? onSwitchMode;

  static const _tabs = [
    BoardMode.teach,
    BoardMode.classwork,
    BoardMode.assignment,
  ];

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Container(
      padding: EdgeInsets.all(compact ? 3 : 4),
      decoration: BoxDecoration(
        color: pallet.card.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: pallet.border.withValues(alpha: 0.85)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: isTeacher
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final m in _tabs)
                  GestureDetector(
                    onTap: () => onSwitchMode?.call(m),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 8 : 11,
                        vertical: compact ? 5 : 6,
                      ),
                      decoration: BoxDecoration(
                        color: board.mode == m
                            ? pallet.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        m.label,
                        style: TextStyle(
                          fontSize: compact ? 11 : 11.5,
                          fontWeight: FontWeight.w600,
                          color: board.mode == m
                              ? Colors.white
                              : pallet.mutedForeground,
                        ),
                      ),
                    ),
                  ),
              ],
            )
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: pallet.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                board.mode.label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: pallet.primary,
                ),
              ),
            ),
    );
  }
}

/// Purpose: Floating minimized call pill displayed while a user navigates away from an active Lesson Board.
/// Responsibilities: Shows session title, live timer, mic mute toggle, return-to-board tap target, and explicit hang-up button.
/// Non-responsibilities: Does not manage LiveKit connections directly; dispatches actions to ActiveLessonSessionCubit.
/// Collaborators: ActiveLessonSessionCubit, EduviaApp (root builder overlay).
import 'dart:async';

import 'package:eduvia_mobile/core/common/cubits/active_lesson_session/active_lesson_session_cubit.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class FloatingLessonSessionBar extends StatefulWidget {
  const FloatingLessonSessionBar({
    super.key,
    required this.onReturnToBoard,
  });

  final ValueChanged<String> onReturnToBoard;

  @override
  State<FloatingLessonSessionBar> createState() =>
      _FloatingLessonSessionBarState();
}

class _FloatingLessonSessionBarState extends State<FloatingLessonSessionBar> {
  Timer? _ticker;
  Duration _elapsed = Duration.zero;
  DateTime? _joinedAt;

  void _syncTimer(DateTime? joinedAt) {
    if (_joinedAt == joinedAt) return;
    _joinedAt = joinedAt;
    _ticker?.cancel();
    if (joinedAt == null) {
      _elapsed = Duration.zero;
      return;
    }
    _elapsed = DateTime.now().difference(joinedAt);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _joinedAt == null) return;
      setState(() {
        _elapsed = DateTime.now().difference(_joinedAt!);
      });
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _formatElapsed(Duration d) {
    final totalSecs = d.inSeconds < 0 ? 0 : d.inSeconds;
    final mins = (totalSecs ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSecs % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ActiveLessonSessionCubit, ActiveLessonSessionState>(
      listenWhen: (prev, next) => prev.joinedAt != next.joinedAt,
      listener: (_, state) => _syncTimer(state.joinedAt),
      builder: (context, state) {
        if (!state.isActive || !state.isMinimized || state.lessonId == null) {
          return const SizedBox.shrink();
        }
        _syncTimer(state.joinedAt);

        final pallet = context.pallet;
        final textTheme = Theme.of(context).textTheme;

        return SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 78),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Material(
                  color: pallet.card,
                  elevation: 10,
                  shadowColor: pallet.foreground.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                      border: Border.all(
                        color: pallet.primary.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            onTap: () {
                              final lessonId = state.lessonId!;
                              context.read<ActiveLessonSessionCubit>().restore();
                              widget.onReturnToBoard(lessonId);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 4,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: pallet.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          state.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.labelLarge?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          state.isConnecting
                                              ? 'Connecting...'
                                              : 'In lesson · ${_formatElapsed(_elapsed)} · Tap to return',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.labelSmall?.copyWith(
                                            color: pallet.mutedForeground,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          tooltip: state.isMicEnabled ? 'Mute mic' : 'Unmute mic',
                          onPressed: () =>
                              context.read<ActiveLessonSessionCubit>().toggleMic(),
                          style: IconButton.styleFrom(
                            backgroundColor: state.isMicEnabled
                                ? pallet.primary.withValues(alpha: 0.14)
                                : pallet.muted,
                            foregroundColor: state.isMicEnabled
                                ? pallet.primary
                                : pallet.foreground,
                          ),
                          icon: Icon(
                            state.isMicEnabled
                                ? LucideIcons.mic
                                : LucideIcons.micOff,
                            size: 17,
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          tooltip: 'Hang up',
                          onPressed: () =>
                              context.read<ActiveLessonSessionCubit>().hangUp(),
                          style: IconButton.styleFrom(
                            backgroundColor: pallet.destructive,
                            foregroundColor: pallet.destructiveForeground,
                          ),
                          icon: const Icon(LucideIcons.phoneOff, size: 17),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

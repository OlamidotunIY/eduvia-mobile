import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/board_livekit_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Floating Top-Right Participants Pill + Borderless Translucent Dropdown
/// mirroring `eduvia-web`'s `BoardParticipantsFloatingDock`.
class BoardVideoSidebar extends StatefulWidget {
  const BoardVideoSidebar({
    super.key,
    required this.boardId,
    required this.displayName,
    this.lessonId,
    this.sessionTitle,
    this.isDarkSurface = false,
  });

  final String boardId;
  final String displayName;
  final String? lessonId;
  final String? sessionTitle;
  final bool isDarkSurface;

  @override
  State<BoardVideoSidebar> createState() => _BoardVideoSidebarState();
}

class _BoardVideoSidebarState extends State<BoardVideoSidebar> {
  bool _isPanelOpen = false;
  bool _showSelfView = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BoardLiveKitCubit>().joinRoom(
            boardId: widget.boardId,
            displayName: widget.displayName,
            lessonId: widget.lessonId,
            sessionTitle: widget.sessionTitle,
          );
    });
  }

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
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
    final isDark = widget.isDarkSurface;
    final pillBg = isDark
        ? const Color(0xFF141820).withValues(alpha: 0.84)
        : pallet.card.withValues(alpha: 0.90);
    final fg = isDark ? Colors.white : pallet.foreground;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : pallet.border.withValues(alpha: 0.85);

    return BlocBuilder<BoardLiveKitCubit, BoardLiveKitState>(
      builder: (context, state) {
        final allParticipants = state.participants;
        final participants = _showSelfView
            ? allParticipants
            : allParticipants
                .where((p) => p is! LocalParticipant)
                .toList(growable: false);
        final visible = allParticipants.take(3).toList();
        final extra = (allParticipants.length - visible.length).clamp(0, 99);
        final statusDotColor = switch (state.status) {
          BoardLiveKitStatus.connected => const Color(0xFF10B981),
          BoardLiveKitStatus.connecting => const Color(0xFFF59E0B),
          _ => pallet.mutedForeground,
        };

        return Positioned(
          top: 12,
          right: 12,
          child: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Compact Avatar Group Pill
                Material(
                  color: pillBg,
                  borderRadius: BorderRadius.circular(999),
                  elevation: 6,
                  shadowColor: Colors.black.withValues(alpha: 0.2),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => setState(() => _isPanelOpen = !_isPanelOpen),
                    child: Container(
                      height: 38,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: _isPanelOpen
                              ? pallet.primary.withValues(alpha: 0.6)
                              : borderColor,
                          width: _isPanelOpen ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (visible.isEmpty)
                            Icon(
                              Icons.people_outline_rounded,
                              size: 16,
                              color: fg.withValues(alpha: 0.8),
                            )
                          else
                            SizedBox(
                              width: visible.length * 16.0 +
                                  (extra > 0 ? 22 : 8),
                              height: 24,
                              child: Stack(
                                children: [
                                  for (var i = 0; i < visible.length; i++)
                                    Positioned(
                                      left: i * 16.0,
                                      child: _AvatarDot(
                                        initials: _initials(
                                          visible[i].name.isNotEmpty
                                              ? visible[i].name
                                              : visible[i].identity,
                                        ),
                                        isSpeaking: visible[i].isSpeaking,
                                        ringColor: pillBg,
                                      ),
                                    ),
                                  if (extra > 0)
                                    Positioned(
                                      left: visible.length * 16.0,
                                      child: Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          color: pallet.muted,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: pillBg,
                                            width: 1.5,
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          '+$extra',
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w700,
                                            color: pallet.foreground,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          const SizedBox(width: 6),
                          Text(
                            '${allParticipants.length}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: fg,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: statusDotColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Translucent Dropdown Overlay
                if (_isPanelOpen) ...[
                  const SizedBox(height: 8),
                  Material(
                    color: pillBg,
                    borderRadius: BorderRadius.circular(18),
                    elevation: 14,
                    shadowColor: Colors.black.withValues(alpha: 0.28),
                    child: Container(
                      width: 276,
                      constraints: const BoxConstraints(maxHeight: 320),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 10, 10, 6),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.radio_button_checked_rounded,
                                  size: 13,
                                  color: statusDotColor,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    switch (state.status) {
                                      BoardLiveKitStatus.connected =>
                                        'In class (${allParticipants.length})',
                                      BoardLiveKitStatus.connecting =>
                                        'Joining audio…',
                                      _ => 'Audio offline',
                                    },
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: fg.withValues(alpha: 0.8),
                                    ),
                                  ),
                                ),
                                Tooltip(
                                  message: _showSelfView
                                      ? 'Hide self view'
                                      : 'Show self view',
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Self',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: fg.withValues(alpha: 0.65),
                                        ),
                                      ),
                                      Transform.scale(
                                        scale: 0.68,
                                        child: Switch(
                                          value: _showSelfView,
                                          onChanged: (v) =>
                                              setState(() => _showSelfView = v),
                                          materialTapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                InkWell(
                                  onTap: () =>
                                      setState(() => _isPanelOpen = false),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Icon(
                                      LucideIcons.x,
                                      size: 15,
                                      color: fg.withValues(alpha: 0.7),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (participants.isEmpty)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                              child: Column(
                                children: [
                                  Text(
                                    state.status == BoardLiveKitStatus.error
                                        ? 'LiveKit server unavailable'
                                        : state.status ==
                                                BoardLiveKitStatus.connected
                                            ? 'Waiting for other participants…'
                                            : 'Connecting to classroom audio…',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: fg.withValues(alpha: 0.65),
                                    ),
                                  ),
                                  if (state.status ==
                                      BoardLiveKitStatus.error) ...[
                                    const SizedBox(height: 6),
                                    TextButton(
                                      onPressed: () => context
                                          .read<BoardLiveKitCubit>()
                                          .joinRoom(
                                            boardId: widget.boardId,
                                            displayName: widget.displayName,
                                          ),
                                      child: const Text('Retry'),
                                    ),
                                  ],
                                ],
                              ),
                            )
                          else
                            Flexible(
                              child: ListView.separated(
                                shrinkWrap: true,
                                padding: const EdgeInsets.fromLTRB(
                                  10,
                                  2,
                                  10,
                                  10,
                                ),
                                itemCount: participants.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 8),
                                itemBuilder: (context, index) =>
                                    _ParticipantDropdownCard(
                                  participant: participants[index],
                                  isDarkSurface: isDark,
                                  initials: _initials(
                                    participants[index].name.isNotEmpty
                                        ? participants[index].name
                                        : participants[index].identity,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AvatarDot extends StatelessWidget {
  const _AvatarDot({
    required this.initials,
    required this.isSpeaking,
    required this.ringColor,
  });

  final String initials;
  final bool isSpeaking;
  final Color ringColor;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: pallet.primary.withValues(alpha: 0.2),
        shape: BoxShape.circle,
        border: Border.all(
          color: isSpeaking ? const Color(0xFF10B981) : ringColor,
          width: isSpeaking ? 2 : 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: pallet.primary,
        ),
      ),
    );
  }
}

class _ParticipantDropdownCard extends StatelessWidget {
  const _ParticipantDropdownCard({
    required this.participant,
    required this.isDarkSurface,
    required this.initials,
  });

  final Participant participant;
  final bool isDarkSurface;
  final String initials;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final videoPub = participant.videoTrackPublications
        .where((p) => p.subscribed && p.track != null && !p.muted)
        .firstOrNull;
    final videoTrack = videoPub?.track as VideoTrack?;
    final name = participant.name.isNotEmpty
        ? participant.name
        : participant.identity;
    final isLocal = participant is LocalParticipant;
    final isMicOn = participant.isMicrophoneEnabled();
    final cardBg = isDarkSurface
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.04);
    final fg = isDarkSurface ? Colors.white : pallet.foreground;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: participant.isSpeaking
            ? Border.all(color: const Color(0xFF10B981), width: 1.5)
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: videoTrack != null
          ? AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  VideoTrackRenderer(videoTrack, fit: VideoViewFit.cover),
                  Positioned(
                    left: 6,
                    right: 6,
                    bottom: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              isLocal ? '$name (You)' : name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Icon(
                            isMicOn ? Icons.mic_rounded : Icons.mic_off_rounded,
                            size: 13,
                            color: isMicOn
                                ? const Color(0xFF10B981)
                                : const Color(0xFFF43F5E),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: pallet.primary.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initials,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: pallet.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isLocal ? '$name (You)' : name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: fg,
                          ),
                        ),
                        Text(
                          participant.isSpeaking ? 'Speaking' : 'Connected',
                          style: TextStyle(
                            fontSize: 10,
                            color: fg.withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isMicOn ? Icons.mic_rounded : Icons.mic_off_rounded,
                    size: 15,
                    color: isMicOn
                        ? const Color(0xFF10B981)
                        : const Color(0xFFF43F5E),
                  ),
                ],
              ),
            ),
    );
  }
}

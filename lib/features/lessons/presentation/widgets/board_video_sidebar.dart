import 'package:eduvia_mobile/core/responsive/app_breakpoints.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/board_livekit_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:livekit_client/livekit_client.dart';

/// Right-edge collapsible LiveKit Audio/Video Participant Sidebar.
///
/// Mirrors `eduvia-web`'s `BoardVideoSidebar`:
/// - On tablets (`>= 840dp` wide): starts expanded (`208dp` right sidebar).
/// - On compact phones (`< 840dp` landscape): starts collapsed as a compact
///   floating PiP bubble (draggable) with 1-tap expand to a `168dp` rail.
class BoardVideoSidebar extends StatefulWidget {
  const BoardVideoSidebar({
    super.key,
    required this.boardId,
    required this.displayName,
  });

  final String boardId;
  final String displayName;

  @override
  State<BoardVideoSidebar> createState() => _BoardVideoSidebarState();
}

class _BoardVideoSidebarState extends State<BoardVideoSidebar> {
  bool? _expandedOverride;
  Offset _pipOffset = const Offset(16, 68);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BoardLiveKitCubit>().joinRoom(
            boardId: widget.boardId,
            displayName: widget.displayName,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isTabletWide = context.screenWidth >= AppBreakpoints.mediumMax;
    final isExpanded = _expandedOverride ?? isTabletWide;

    return BlocBuilder<BoardLiveKitCubit, BoardLiveKitState>(
      builder: (context, state) {
        if (!isExpanded) {
          return _CollapsedPipBubble(
            state: state,
            offset: _pipOffset,
            onDragDelta: (delta) {
              setState(() {
                _pipOffset = Offset(
                  (_pipOffset.dx - delta.dx).clamp(8.0, 260.0),
                  (_pipOffset.dy + delta.dy).clamp(8.0, 200.0),
                );
              });
            },
            onExpand: () => setState(() => _expandedOverride = true),
          );
        }

        final pallet = context.pallet;
        final sidebarWidth = isTabletWide ? 212.0 : 172.0;

        return Container(
          width: sidebarWidth,
          decoration: BoxDecoration(
            color: pallet.card,
            border: Border(
              left: BorderSide(color: pallet.surfaceSubtle),
            ),
          ),
          child: SafeArea(
            left: false,
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: switch (state.status) {
                            BoardLiveKitStatus.connected =>
                              const Color(0xFF10B981),
                            BoardLiveKitStatus.connecting =>
                              const Color(0xFFF59E0B),
                            _ => pallet.mutedForeground,
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Live (${state.participants.length})',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: pallet.foreground,
                              ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Collapse video sidebar',
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: pallet.mutedForeground,
                        ),
                        onPressed: () =>
                            setState(() => _expandedOverride = false),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: pallet.surfaceSubtle),

                // Participant video tiles
                Expanded(
                  child: switch (state.status) {
                    BoardLiveKitStatus.connecting => const Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    BoardLiveKitStatus.error => Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.videocam_off_outlined,
                              size: 26,
                              color: pallet.mutedForeground,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Video unavailable',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            TextButton(
                              onPressed: () =>
                                  context.read<BoardLiveKitCubit>().joinRoom(
                                        boardId: widget.boardId,
                                        displayName: widget.displayName,
                                      ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    _ => ListView.separated(
                        padding: const EdgeInsets.all(8),
                        itemCount: state.participants.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) => _ParticipantVideoTile(
                          participant: state.participants[index],
                        ),
                      ),
                  },
                ),

                // Bottom media controls
                Divider(height: 1, color: pallet.surfaceSubtle),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _MediaControlButton(
                        icon: state.isMicEnabled
                            ? Icons.mic_rounded
                            : Icons.mic_off_rounded,
                        active: state.isMicEnabled,
                        tooltip: state.isMicEnabled ? 'Mute mic' : 'Unmute mic',
                        onTap: () =>
                            context.read<BoardLiveKitCubit>().toggleMic(),
                      ),
                      _MediaControlButton(
                        icon: state.isCameraEnabled
                            ? Icons.videocam_rounded
                            : Icons.videocam_off_rounded,
                        active: state.isCameraEnabled,
                        tooltip: state.isCameraEnabled
                            ? 'Turn off camera'
                            : 'Turn on camera',
                        onTap: () =>
                            context.read<BoardLiveKitCubit>().toggleCamera(),
                      ),
                      if (state.isCameraEnabled)
                        _MediaControlButton(
                          icon: Icons.cameraswitch_rounded,
                          active: true,
                          tooltip: 'Flip camera',
                          onTap: () =>
                              context.read<BoardLiveKitCubit>().switchCamera(),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CollapsedPipBubble extends StatelessWidget {
  const _CollapsedPipBubble({
    required this.state,
    required this.offset,
    required this.onDragDelta,
    required this.onExpand,
  });

  final BoardLiveKitState state;
  final Offset offset;
  final ValueChanged<Offset> onDragDelta;
  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final primaryParticipant = state.participants.length > 1
        ? state.participants[1]
        : state.participants.firstOrNull;

    return Positioned(
      top: offset.dy,
      right: offset.dx,
      child: GestureDetector(
        onPanUpdate: (details) => onDragDelta(details.delta),
        onTap: onExpand,
        child: Material(
          elevation: 6,
          borderRadius: BorderRadius.circular(14),
          color: pallet.card,
          child: Container(
            width: 124,
            height: 86,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: pallet.primary.withValues(alpha: 0.45)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (primaryParticipant != null)
                  _ParticipantVideoTile(
                    participant: primaryParticipant,
                    compact: true,
                  )
                else
                  Center(
                    child: Icon(
                      Icons.videocam_rounded,
                      size: 24,
                      color: pallet.primary,
                    ),
                  ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.open_in_full_rounded,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ParticipantVideoTile extends StatelessWidget {
  const _ParticipantVideoTile({
    required this.participant,
    this.compact = false,
  });

  final Participant participant;
  final bool compact;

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

    return AspectRatio(
      aspectRatio: compact ? 124 / 86 : 16 / 10,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(compact ? 12 : 10),
          border: Border.all(
            color: participant.isSpeaking
                ? const Color(0xFF10B981)
                : pallet.surfaceSubtle,
            width: participant.isSpeaking ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (videoTrack != null)
              VideoTrackRenderer(
                videoTrack,
                fit: VideoViewFit.cover,
              )
            else
              Center(
                child: CircleAvatar(
                  radius: compact ? 16 : 20,
                  backgroundColor: pallet.primary.withValues(alpha: 0.2),
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: TextStyle(
                      color: pallet.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 6,
              right: 6,
              bottom: 5,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isLocal ? '$name (You)' : name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    participant.isMicrophoneEnabled()
                        ? Icons.mic_rounded
                        : Icons.mic_off_rounded,
                    size: 13,
                    color: participant.isMicrophoneEnabled()
                        ? const Color(0xFF34D399)
                        : const Color(0xFFF87171),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaControlButton extends StatelessWidget {
  const _MediaControlButton({
    required this.icon,
    required this.active,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final bool active;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active
                ? pallet.primary.withValues(alpha: 0.14)
                : const Color(0xFFEF4444).withValues(alpha: 0.16),
          ),
          child: Icon(
            icon,
            size: 18,
            color: active ? pallet.primary : const Color(0xFFEF4444),
          ),
        ),
      ),
    );
  }
}

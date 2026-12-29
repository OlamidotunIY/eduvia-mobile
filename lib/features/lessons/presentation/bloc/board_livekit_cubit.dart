import 'dart:async';

/// Purpose: Manages the LiveKit WebRTC room for a Lesson Board across navigation.
/// Responsibilities: Joins/leaves LiveKit rooms, applies DB-persisted A/V defaults, toggles mic/cam, and mirrors status into ActiveLessonSessionCubit.
/// Non-responsibilities: Does not own navigation or UI widgets.
/// Collaborators: ActiveLessonSessionCubit, UserSettingsCubit, ApiClient, BoardVideoSidebar.
import 'package:eduvia_mobile/core/common/cubits/active_lesson_session/active_lesson_session_cubit.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/features/profile/domain/entities/user_settings.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/user_settings_cubit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:permission_handler/permission_handler.dart';

enum BoardLiveKitStatus {
  idle,
  connecting,
  connected,
  error,
}

@immutable
class BoardLiveKitState {
  const BoardLiveKitState({
    this.status = BoardLiveKitStatus.idle,
    this.room,
    this.participants = const [],
    this.isMicEnabled = false,
    this.isCameraEnabled = false,
    this.isFrontCamera = true,
    this.errorMessage,
  });

  final BoardLiveKitStatus status;
  final Room? room;
  final List<Participant> participants;
  final bool isMicEnabled;
  final bool isCameraEnabled;
  final bool isFrontCamera;
  final String? errorMessage;

  BoardLiveKitState copyWith({
    BoardLiveKitStatus? status,
    Room? room,
    bool clearRoom = false,
    List<Participant>? participants,
    bool? isMicEnabled,
    bool? isCameraEnabled,
    bool? isFrontCamera,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BoardLiveKitState(
      status: status ?? this.status,
      room: clearRoom ? null : (room ?? this.room),
      participants: participants ?? this.participants,
      isMicEnabled: isMicEnabled ?? this.isMicEnabled,
      isCameraEnabled: isCameraEnabled ?? this.isCameraEnabled,
      isFrontCamera: isFrontCamera ?? this.isFrontCamera,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Manages the LiveKit WebRTC room for a Lesson Board, mirroring
/// `eduvia-web/src/features/board/presentation/components/livekit/board-video-sidebar.tsx`.
class BoardLiveKitCubit extends Cubit<BoardLiveKitState> {
  BoardLiveKitCubit(this._apiClient) : super(const BoardLiveKitState());

  BoardLiveKitCubit.idle()
      : _apiClient = null,
        super(const BoardLiveKitState());

  final ApiClient? _apiClient;
  Room? _room;
  EventsListener<RoomEvent>? _listener;
  String? _activeBoardId;

  String? get activeBoardId => _activeBoardId;

  void _syncActiveSession() {
    if (!sl.isRegistered<ActiveLessonSessionCubit>()) return;
    sl<ActiveLessonSessionCubit>().syncRoomStatus(
      isConnected: state.status == BoardLiveKitStatus.connected,
      isConnecting: state.status == BoardLiveKitStatus.connecting,
      isMicEnabled: state.isMicEnabled,
    );
  }

  Future<void> joinRoom({
    required String boardId,
    required String displayName,
    String? lessonId,
    String? sessionTitle,
  }) async {
    final apiClient = _apiClient;
    if (apiClient == null) return;
    if (_activeBoardId == boardId &&
        (state.status == BoardLiveKitStatus.connecting ||
            state.status == BoardLiveKitStatus.connected)) {
      if (sl.isRegistered<ActiveLessonSessionCubit>()) {
        sl<ActiveLessonSessionCubit>().restore();
      }
      return;
    }
    if (_activeBoardId != null && _activeBoardId != boardId) {
      await leaveRoom();
    }
    _activeBoardId = boardId;
    if (lessonId != null && sl.isRegistered<ActiveLessonSessionCubit>()) {
      sl<ActiveLessonSessionCubit>().attachSession(
        lessonId: lessonId,
        boardId: boardId,
        title: sessionTitle ?? 'Live Lesson',
        onToggleMic: toggleMic,
        onHangUp: leaveRoom,
      );
    }

    emit(
      state.copyWith(
        status: BoardLiveKitStatus.connecting,
        clearError: true,
      ),
    );

    try {
      // Read DB-persisted A/V preferences (default: mic OFF and camera OFF on join).
      final settingsState = sl.isRegistered<UserSettingsCubit>()
          ? sl<UserSettingsCubit>().state
          : null;
      final av = settingsState is UserSettingsLoaded
          ? settingsState.settings.audioVideo
          : const AudioVideoSettings();

      PermissionStatus? micStatus;
      PermissionStatus? camStatus;
      if (av.autoJoinAudio) {
        micStatus = await Permission.microphone.request();
      }
      if (av.autoJoinVideo) {
        camStatus = await Permission.camera.request();
      }

      final response = await apiClient.dio.post<dynamic>(
        '/boards/$boardId/livekit/token',
        data: {'displayName': displayName},
      );

      final raw = response.data;
      final payload = (raw is Map && raw['data'] is Map)
          ? Map<String, dynamic>.from(raw['data'] as Map)
          : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});

      final token = payload['token']?.toString() ?? '';
      final url = payload['url']?.toString() ?? '';
      if (token.isEmpty || url.isEmpty) {
        emit(
          state.copyWith(
            status: BoardLiveKitStatus.error,
            errorMessage: 'Live video credentials were not returned by the server.',
          ),
        );
        return;
      }

      final room = Room(
        roomOptions: RoomOptions(
          adaptiveStream: true,
          dynacast: true,
          defaultAudioCaptureOptions: AudioCaptureOptions(
            echoCancellation: av.echoCancellation,
            noiseSuppression: av.noiseSuppression,
            autoGainControl: av.autoGain,
          ),
          defaultAudioPublishOptions: const AudioPublishOptions(dtx: true),
          defaultVideoPublishOptions: const VideoPublishOptions(
            simulcast: true,
          ),
        ),
      );

      final listener = room.createListener();
      listener.listen((_) => _syncParticipants());
      _room = room;
      _listener = listener;

      await room.connect(url, token);

      bool micEnabled = false;
      bool camEnabled = false;
      if (av.autoJoinAudio && (micStatus?.isGranted ?? false)) {
        try {
          await room.localParticipant?.setMicrophoneEnabled(true);
          micEnabled = true;
        } catch (_) {}
      }
      if (av.autoJoinVideo && (camStatus?.isGranted ?? false)) {
        try {
          await room.localParticipant?.setCameraEnabled(true);
          camEnabled = true;
        } catch (_) {}
      }

      emit(
        state.copyWith(
          status: BoardLiveKitStatus.connected,
          room: room,
          isMicEnabled: micEnabled,
          isCameraEnabled: camEnabled,
        ),
      );
      _syncParticipants();
      _syncActiveSession();
    } catch (err) {
      emit(
        state.copyWith(
          status: BoardLiveKitStatus.error,
          errorMessage: 'Could not connect to live audio/video: $err',
        ),
      );
    }
  }

  void _syncParticipants() {
    final room = _room;
    if (room == null || isClosed) return;
    final list = <Participant>[
      if (room.localParticipant != null) room.localParticipant!,
      ...room.remoteParticipants.values,
    ];
    emit(
      state.copyWith(
        participants: list,
        isMicEnabled: room.localParticipant?.isMicrophoneEnabled() ?? false,
        isCameraEnabled: room.localParticipant?.isCameraEnabled() ?? false,
      ),
    );
    _syncActiveSession();
  }

  Future<void> toggleMic() async {
    final lp = _room?.localParticipant;
    if (lp == null) return;
    final next = !state.isMicEnabled;
    if (next) {
      final status = await Permission.microphone.request();
      if (!status.isGranted) return;
    }
    try {
      await lp.setMicrophoneEnabled(next);
      emit(state.copyWith(isMicEnabled: next));
      _syncActiveSession();
    } catch (_) {}
  }

  Future<void> toggleCamera() async {
    final lp = _room?.localParticipant;
    if (lp == null) return;
    final next = !state.isCameraEnabled;
    if (next) {
      final status = await Permission.camera.request();
      if (!status.isGranted) return;
    }
    try {
      await lp.setCameraEnabled(next);
      emit(state.copyWith(isCameraEnabled: next));
      _syncParticipants();
    } catch (_) {}
  }

  Future<void> switchCamera() async {
    final lp = _room?.localParticipant;
    if (lp == null || !state.isCameraEnabled) return;
    try {
      final nextFront = !state.isFrontCamera;
      final track = lp.videoTrackPublications.firstOrNull?.track;
      if (track is LocalVideoTrack) {
        await track.setCameraPosition(
          nextFront ? CameraPosition.front : CameraPosition.back,
        );
        emit(state.copyWith(isFrontCamera: nextFront));
      }
    } catch (_) {}
  }

  Future<void> leaveRoom() async {
    _activeBoardId = null;
    await _listener?.dispose();
    _listener = null;
    final room = _room;
    _room = null;
    if (room != null) {
      await room.disconnect();
      await room.dispose();
    }
    if (sl.isRegistered<ActiveLessonSessionCubit>()) {
      sl<ActiveLessonSessionCubit>().clear();
    }
    if (!isClosed) {
      emit(const BoardLiveKitState());
    }
  }

  @override
  Future<void> close() async {
    await leaveRoom();
    return super.close();
  }
}

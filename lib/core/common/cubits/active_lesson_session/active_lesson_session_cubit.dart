/// Purpose: App-wide Cubit tracking an active lesson/board call session across navigation.
/// Responsibilities: Stores session identity, minimized/expanded state, mic status, elapsed start time, and delegates mic/hang-up actions to the active room holder.
/// Non-responsibilities: Does not directly instantiate LiveKit Rooms or render UI widgets.
/// Collaborators: BoardLiveKitCubit, LessonBoardPage, FloatingLessonSessionBar.
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@immutable
class ActiveLessonSessionState {
  const ActiveLessonSessionState({
    this.lessonId,
    this.boardId,
    this.title = 'Live Lesson',
    this.joinedAt,
    this.isConnected = false,
    this.isConnecting = false,
    this.isMicEnabled = false,
    this.isMinimized = false,
  });

  final String? lessonId;
  final String? boardId;
  final String title;
  final DateTime? joinedAt;
  final bool isConnected;
  final bool isConnecting;
  final bool isMicEnabled;
  final bool isMinimized;

  bool get isActive =>
      lessonId != null &&
      boardId != null &&
      (isConnected || isConnecting);

  ActiveLessonSessionState copyWith({
    String? lessonId,
    String? boardId,
    String? title,
    DateTime? joinedAt,
    bool? isConnected,
    bool? isConnecting,
    bool? isMicEnabled,
    bool? isMinimized,
  }) {
    return ActiveLessonSessionState(
      lessonId: lessonId ?? this.lessonId,
      boardId: boardId ?? this.boardId,
      title: title ?? this.title,
      joinedAt: joinedAt ?? this.joinedAt,
      isConnected: isConnected ?? this.isConnected,
      isConnecting: isConnecting ?? this.isConnecting,
      isMicEnabled: isMicEnabled ?? this.isMicEnabled,
      isMinimized: isMinimized ?? this.isMinimized,
    );
  }
}

class ActiveLessonSessionCubit extends Cubit<ActiveLessonSessionState> {
  ActiveLessonSessionCubit() : super(const ActiveLessonSessionState());

  Future<void> Function()? _onToggleMic;
  Future<void> Function()? _onHangUp;

  void attachSession({
    required String lessonId,
    required String boardId,
    required String title,
    required Future<void> Function() onToggleMic,
    required Future<void> Function() onHangUp,
  }) {
    _onToggleMic = onToggleMic;
    _onHangUp = onHangUp;
    final isSame = state.boardId == boardId && state.lessonId == lessonId;
    emit(
      state.copyWith(
        lessonId: lessonId,
        boardId: boardId,
        title: title.trim().isEmpty ? 'Live Lesson' : title.trim(),
        joinedAt: isSame ? state.joinedAt : DateTime.now(),
        isMinimized: false,
      ),
    );
  }

  void syncRoomStatus({
    required bool isConnected,
    required bool isConnecting,
    required bool isMicEnabled,
  }) {
    if (state.lessonId == null || state.boardId == null) return;
    if (!isConnected && !isConnecting) {
      clear();
      return;
    }
    emit(
      state.copyWith(
        isConnected: isConnected,
        isConnecting: isConnecting,
        isMicEnabled: isMicEnabled,
        joinedAt: state.joinedAt ?? DateTime.now(),
      ),
    );
  }

  void minimize() {
    if (!state.isActive || state.isMinimized) return;
    emit(state.copyWith(isMinimized: true));
  }

  void restore() {
    if (!state.isMinimized) return;
    emit(state.copyWith(isMinimized: false));
  }

  Future<void> toggleMic() async {
    await _onToggleMic?.call();
  }

  Future<void> hangUp() async {
    final cb = _onHangUp;
    _onToggleMic = null;
    _onHangUp = null;
    emit(const ActiveLessonSessionState());
    if (cb != null) {
      await cb();
    }
  }

  void clear() {
    _onToggleMic = null;
    _onHangUp = null;
    emit(const ActiveLessonSessionState());
  }
}

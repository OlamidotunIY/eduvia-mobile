import 'package:eduvia_mobile/features/profile/domain/entities/user_settings.dart';
import 'package:eduvia_mobile/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@immutable
sealed class SecuritySessionsState {
  const SecuritySessionsState();
}

final class SecuritySessionsLoading extends SecuritySessionsState {
  const SecuritySessionsLoading();
}

final class SecuritySessionsLoaded extends SecuritySessionsState {
  const SecuritySessionsLoaded({
    required this.sessions,
    this.revokingId,
    this.revokingAllOthers = false,
    this.actionError,
  });

  final List<AuthSessionItem> sessions;
  final String? revokingId;
  final bool revokingAllOthers;
  final String? actionError;
}

final class SecuritySessionsFailure extends SecuritySessionsState {
  const SecuritySessionsFailure(this.message);

  final String message;
}

class SecuritySessionsCubit extends Cubit<SecuritySessionsState> {
  SecuritySessionsCubit(this._repository)
    : super(const SecuritySessionsLoading());

  final ProfileRepository _repository;

  Future<void> load() async {
    emit(const SecuritySessionsLoading());
    final result = await _repository.listSessions();
    result.fold(
      (failure) => emit(SecuritySessionsFailure(failure.message)),
      (sessions) => emit(SecuritySessionsLoaded(sessions: sessions)),
    );
  }

  Future<void> revokeSession(String sessionId) async {
    final current = state;
    if (current is! SecuritySessionsLoaded) return;

    emit(
      SecuritySessionsLoaded(
        sessions: current.sessions,
        revokingId: sessionId,
      ),
    );

    final result = await _repository.revokeSession(sessionId);
    result.fold(
      (failure) => emit(
        SecuritySessionsLoaded(
          sessions: current.sessions,
          actionError: failure.message,
        ),
      ),
      (_) => emit(
        SecuritySessionsLoaded(
          sessions: current.sessions
              .where((s) => s.id != sessionId)
              .toList(growable: false),
        ),
      ),
    );
  }

  Future<void> revokeOtherSessions() async {
    final current = state;
    if (current is! SecuritySessionsLoaded) return;

    final others = current.sessions.where((s) => !s.isCurrent).toList();
    if (others.isEmpty) return;

    emit(
      SecuritySessionsLoaded(
        sessions: current.sessions,
        revokingAllOthers: true,
      ),
    );

    for (final s in others) {
      await _repository.revokeSession(s.id);
    }

    await load();
  }
}

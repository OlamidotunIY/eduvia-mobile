import 'dart:async';

import 'package:dio/dio.dart';
import 'package:eduvia_mobile/core/config/app_config.dart';
import 'package:flutter/foundation.dart';

@immutable
class ServerWakePayload {
  const ServerWakePayload({
    this.displayName = 'Eduvia',
    this.ec2State = 'starting',
    this.retryAfterSeconds = 10,
  });

  final String displayName;
  final String ec2State;
  final int retryAfterSeconds;
}

@immutable
class ServerWakeState {
  const ServerWakeState({
    this.active = false,
    this.displayName = 'Eduvia',
    this.ec2State = 'starting',
    this.startedAt,
    this.timedOut = false,
    this.attempt = 0,
  });

  final bool active;
  final String displayName;
  final String ec2State;
  final DateTime? startedAt;
  final bool timedOut;
  final int attempt;

  ServerWakeState copyWith({
    bool? active,
    String? displayName,
    String? ec2State,
    DateTime? startedAt,
    bool clearStartedAt = false,
    bool? timedOut,
    int? attempt,
  }) {
    return ServerWakeState(
      active: active ?? this.active,
      displayName: displayName ?? this.displayName,
      ec2State: ec2State ?? this.ec2State,
      startedAt: clearStartedAt ? null : (startedAt ?? this.startedAt),
      timedOut: timedOut ?? this.timedOut,
      attempt: attempt ?? this.attempt,
    );
  }
}

/// Coordinates wake-on-request polling when the cloud backend is spinning up.
///
/// Multiple concurrent API requests that hit a `503 { status: "waking" }`
/// response share a single `/health` polling loop and automatically replay
/// once the backend returns `200 OK`.
class ServerWakeCoordinator {
  ServerWakeCoordinator({Dio? healthDio})
    : _healthDio =
          healthDio ??
          Dio(
            BaseOptions(
              baseUrl: AppConfig.apiBaseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
              headers: const {'Accept': 'application/json'},
              validateStatus: (_) => true,
            ),
          );

  static const _pollInterval = Duration(seconds: 5);
  static const _maxWait = Duration(seconds: 210);

  final Dio _healthDio;
  final ValueNotifier<ServerWakeState> state = ValueNotifier(
    const ServerWakeState(),
  );

  Future<bool>? _inFlight;
  Completer<void>? _manualRetrySignal;

  static const _wakingStatuses = {502, 503, 504, 530};

  /// Returns a [ServerWakePayload] if [error] indicates the server is waking.
  ServerWakePayload? extractWakingPayload(DioException error) {
    final status = error.response?.statusCode;
    final data = error.response?.data;

    if (status == 503 && data is Map && data['status'] == 'waking') {
      return ServerWakePayload(
        displayName: (data['displayName'] as String?) ?? 'Eduvia',
        ec2State: (data['ec2State'] as String?) ?? 'starting',
        retryAfterSeconds: (data['retryAfterSeconds'] as num?)?.toInt() ?? 10,
      );
    }

    // Treat plain proxy/ingress 503 ("no available server"), 502, 504, or
    // Cloudflare 530 as server-waking even without a JSON waking payload.
    if (status != null && _wakingStatuses.contains(status)) {
      return ServerWakePayload(
        ec2State: _inFlight != null ? 'running' : 'starting',
        retryAfterSeconds: 5,
      );
    }

    return null;
  }

  /// Displays the waking overlay and polls `/health` until the server is ready.
  Future<bool> waitForServerReady([ServerWakePayload? payload]) {
    final current = state.value;
    state.value = current.copyWith(
      active: true,
      displayName: payload?.displayName ?? current.displayName,
      ec2State: payload?.ec2State ?? current.ec2State,
      startedAt: current.startedAt ?? DateTime.now(),
      timedOut: false,
    );

    final existing = _inFlight;
    if (existing != null) return existing;

    final future = _pollHealthUntilReady().whenComplete(() {
      _inFlight = null;
    });
    _inFlight = future;
    return future;
  }

  /// Resets the timeout window and triggers an immediate `/health` check.
  void retryNow() {
    state.value = state.value.copyWith(
      startedAt: DateTime.now(),
      timedOut: false,
    );
    _signalManualRetry();
  }

  void dismiss() {
    state.value = const ServerWakeState();
    _signalManualRetry();
  }

  void _signalManualRetry() {
    final completer = _manualRetrySignal;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
    _manualRetrySignal = null;
  }

  Future<void> _sleepOrManualRetry(Duration duration) async {
    final completer = Completer<void>();
    _manualRetrySignal = completer;
    final timer = Timer(duration, () {
      if (!completer.isCompleted) {
        completer.complete();
      }
      if (identical(_manualRetrySignal, completer)) {
        _manualRetrySignal = null;
      }
    });
    await completer.future;
    timer.cancel();
  }

  Future<bool> _pollHealthUntilReady() async {
    while (state.value.active) {
      final startedAt = state.value.startedAt ?? DateTime.now();
      if (DateTime.now().difference(startedAt) >= _maxWait) {
        state.value = state.value.copyWith(timedOut: true);
        await _sleepOrManualRetry(const Duration(hours: 1));
        if (!state.value.active) return false;
        continue;
      }

      state.value = state.value.copyWith(attempt: state.value.attempt + 1);

      try {
        final response = await _healthDio.get<dynamic>('/health');
        final status = response.statusCode ?? 0;

        if (status >= 200 && status < 300) {
          state.value = state.value.copyWith(ec2State: 'ready');
          await Future<void>.delayed(const Duration(milliseconds: 450));
          state.value = const ServerWakeState();
          return true;
        }

        if (status == 503 && response.data is Map) {
          final ec2State = (response.data as Map)['ec2State'] as String?;
          if (ec2State != null && ec2State.isNotEmpty) {
            state.value = state.value.copyWith(ec2State: ec2State);
          }
        }
      } on Object {
        // Transient network/tunnel hiccup during boot — keep polling.
      }

      await _sleepOrManualRetry(_pollInterval);
    }

    return false;
  }

  void dispose() {
    _signalManualRetry();
    state.dispose();
  }
}

import 'dart:async';

import 'package:eduvia_mobile/core/config/app_config.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

/// Continuation-authenticated Socket.IO bridge for `/registration`, mirroring
/// `eduvia-web/src/features/authentication/application/queries/use-registration-status.query.ts`.
class RegistrationRealtimeDataSource {
  io.Socket? _socket;
  final _readyController = StreamController<String>.broadcast();

  Stream<String> get readyStream => _readyController.stream;

  void connect({
    required String registrationRequestId,
    required String registrationContinuation,
  }) {
    disconnect();

    final baseUrl = AppConfig.apiBaseUrl.replaceAll(RegExp(r'/+$'), '');
    final socket = io.io(
      '$baseUrl/registration',
      io.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .disableAutoConnect()
          .enableReconnection()
          .setAuth({
            'registrationRequestId': registrationRequestId,
            'registrationContinuation': registrationContinuation,
          })
          .build(),
    );

    socket.on('registration:ready', (data) {
      if (_readyController.isClosed) return;
      if (data is Map) {
        final readyId = data['registrationRequestId'] as String?;
        if (readyId != null && readyId.isNotEmpty) {
          _readyController.add(readyId);
          return;
        }
      }
      _readyController.add(registrationRequestId);
    });

    _socket = socket;
    socket.connect();
  }

  void disconnect() {
    _socket?.dispose();
    _socket = null;
  }

  Future<void> dispose() async {
    disconnect();
    await _readyController.close();
  }
}

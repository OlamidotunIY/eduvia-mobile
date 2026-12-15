import 'dart:async';

import 'package:eduvia_mobile/core/config/app_config.dart';
import 'package:eduvia_mobile/core/storage/secure_storage_service.dart';
import 'package:eduvia_mobile/features/messages/domain/entities/message_entities.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

/// Real-time Socket.IO bridge for the `/chat` namespace, mirroring
/// `eduvia-web/src/features/messages/application/services/messages-realtime.service.ts`.
class MessagesRealtimeDataSource {
  MessagesRealtimeDataSource(this._secureStorage);

  final SecureStorageService _secureStorage;

  io.Socket? _socket;
  final _incomingMessageController = StreamController<ChatMessage>.broadcast();

  Stream<ChatMessage> get incomingMessageStream =>
      _incomingMessageController.stream;

  Future<void> connect() async {
    if (_socket != null && _socket!.connected) return;
    final token = await _secureStorage.readAccessToken();
    final baseUrl = AppConfig.apiBaseUrl.replaceAll(RegExp(r'/+$'), '');

    final socket = io.io(
      '$baseUrl/chat',
      io.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .disableAutoConnect()
          .enableReconnection()
          .setAuth({'token': token ?? ''})
          .setExtraHeaders(
            token != null && token.isNotEmpty
                ? {'Authorization': 'Bearer $token'}
                : const {},
          )
          .build(),
    );

    socket.on('chat:new_message', (data) {
      if (data is Map) {
        final raw = data['message'] ?? data;
        if (raw is Map) {
          _incomingMessageController.add(
            ChatMessage.fromJson(Map<String, dynamic>.from(raw)),
          );
        }
      }
    });

    _socket = socket;
    socket.connect();
  }

  void joinConversation(String conversationId) {
    _socket?.emit('chat:join', {'conversationId': conversationId});
  }

  Future<void> dispose() async {
    _socket?.dispose();
    _socket = null;
    await _incomingMessageController.close();
  }
}

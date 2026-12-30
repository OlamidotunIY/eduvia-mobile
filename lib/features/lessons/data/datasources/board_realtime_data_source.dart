import 'dart:async';

import 'package:eduvia_mobile/core/config/app_config.dart';
import 'package:eduvia_mobile/core/storage/secure_storage_service.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

BoardCanvasStroke _strokeFromJson(Map<String, dynamic> s) {
  final rawPoints = s['points'] as List<dynamic>? ?? const [];
  final points = rawPoints
      .whereType<Map>()
      .map((rawPt) {
        final pt = Map<String, dynamic>.from(rawPt);
        return BoardCanvasPoint(
          x: (pt['x'] as num?)?.toDouble() ?? 0,
          y: (pt['y'] as num?)?.toDouble() ?? 0,
          p: (pt['p'] as num?)?.toDouble(),
        );
      })
      .toList(growable: false);

  return BoardCanvasStroke(
    id: s['id']?.toString() ?? '',
    points: points,
    colorIndex: (s['colorIndex'] as num?)?.toInt() ?? 0,
    colorHex: s['color']?.toString(),
    strokeWidth: (s['strokeWidth'] as num?)?.toDouble() ?? 3,
    isHighlighter: s['isHighlighter'] == true,
    kind: BoardStrokeKind.fromString(s['kind']?.toString()),
    penStyle: BoardPenStyle.fromString(s['penStyle']?.toString()),
    text: s['text'] as String?,
    fill: s['fill'] == true,
    workspaceKey: s['workspaceKey'] as String?,
    questionId: s['questionId'] as String?,
    revealAtMs: (s['revealAtMs'] as num?)?.toInt(),
  );
}

Map<String, dynamic> _strokeToJson(BoardCanvasStroke s) => {
      'id': s.id,
      'points': s.points
          .map((pt) => {
                'x': pt.x,
                'y': pt.y,
                if (pt.p != null) 'p': pt.p,
              })
          .toList(growable: false),
      'colorIndex': s.colorIndex,
      if (s.colorHex != null) 'color': s.colorHex,
      'strokeWidth': s.strokeWidth,
      'isHighlighter': s.isHighlighter,
      'kind': s.kind.name,
      'penStyle': s.penStyle.name,
      if (s.text != null) 'text': s.text,
      'fill': s.fill,
      if (s.workspaceKey != null) 'workspaceKey': s.workspaceKey,
      if (s.questionId != null) 'questionId': s.questionId,
      if (s.revealAtMs != null) 'revealAtMs': s.revealAtMs,
    };

/// Real-time Socket.IO bridge for the `/board` namespace, mirroring
/// `eduvia-web/src/features/board/application/services/board-realtime.service.ts`.
class BoardRealtimeDataSource {
  BoardRealtimeDataSource(this._secureStorage);

  final SecureStorageService _secureStorage;

  io.Socket? _socket;
  String? _joinedBoardId;

  final _connectionController = StreamController<bool>.broadcast();
  final _remoteStrokeController = StreamController<BoardCanvasStroke>.broadcast();
  final _remoteCanvasReplaceController =
      StreamController<List<BoardCanvasStroke>>.broadcast();
  final _remoteClearController = StreamController<void>.broadcast();
  final _remoteModeController = StreamController<BoardMode>.broadcast();

  Stream<bool> get connectionStream => _connectionController.stream;
  Stream<BoardCanvasStroke> get remoteStrokeStream =>
      _remoteStrokeController.stream;
  Stream<List<BoardCanvasStroke>> get remoteCanvasReplaceStream =>
      _remoteCanvasReplaceController.stream;
  Stream<void> get remoteClearStream => _remoteClearController.stream;
  Stream<BoardMode> get remoteModeStream => _remoteModeController.stream;

  bool get isConnected => _socket?.connected ?? false;

  Future<void> connectAndJoin({required String boardId}) async {
    if (_joinedBoardId == boardId && _socket != null && _socket!.connected) {
      return;
    }

    await disconnect();
    _joinedBoardId = boardId;

    final token = await _secureStorage.readAccessToken();
    final baseUrl = AppConfig.apiBaseUrl.replaceAll(RegExp(r'/+$'), '');
    final socketUrl = '$baseUrl/board';

    final socket = io.io(
      socketUrl,
      io.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .disableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(10)
          .setReconnectionDelay(1500)
          .setAuth({'token': token ?? ''})
          .setExtraHeaders(
            token != null && token.isNotEmpty
                ? {'Authorization': 'Bearer $token'}
                : const {},
          )
          .build(),
    );

    socket.onConnect((_) {
      _connectionController.add(true);
      socket.emit('board:join', {'boardId': boardId});
    });

    socket.onDisconnect((_) {
      _connectionController.add(false);
    });

    socket.onConnectError((_) {
      _connectionController.add(false);
    });

    void handleRemoteStroke(dynamic data) {
      if (data is Map) {
        final rawStroke = data['stroke'] ?? data;
        if (rawStroke is Map) {
          _remoteStrokeController.add(
            _strokeFromJson(Map<String, dynamic>.from(rawStroke)),
          );
        }
      }
    }

    void handleCanvasReplace(dynamic data) {
      if (data is Map && data['strokes'] is List) {
        final list = (data['strokes'] as List)
            .whereType<Map>()
            .map((m) => _strokeFromJson(Map<String, dynamic>.from(m)))
            .toList(growable: false);
        _remoteCanvasReplaceController.add(list);
      }
    }

    void handleModeChanged(dynamic data) {
      if (data is Map && data['mode'] is String) {
        final modeStr = (data['mode'] as String).toUpperCase();
        final parsed = switch (modeStr) {
          'CLASSWORK' => BoardMode.classwork,
          'ASSIGNMENT' => BoardMode.assignment,
          'REVIEW' => BoardMode.review,
          'LOCKED' => BoardMode.locked,
          _ => BoardMode.teach,
        };
        _remoteModeController.add(parsed);
      }
    }

    // Listen to canonical backend Socket.IO event names (plus legacy aliases)
    socket
      ..on('board:stroke_drawn', handleRemoteStroke)
      ..on('board:stroke', handleRemoteStroke)
      ..on('board:canvas_replaced', handleCanvasReplace)
      ..on('board:canvas_replace', handleCanvasReplace)
      ..on('board:canvas_cleared', (_) => _remoteClearController.add(null))
      ..on('board:clear', (_) => _remoteClearController.add(null))
      ..on('board:mode_changed', handleModeChanged)
      ..on('board:mode_switched', handleModeChanged);

    _socket = socket;
    socket.connect();
  }

  void emitStroke(String boardId, BoardCanvasStroke stroke) {
    if (!isConnected) return;
    _socket?.emit('board:stroke', {
      'boardId': boardId,
      'stroke': _strokeToJson(stroke),
    });
  }

  void emitCanvasReplace(String boardId, List<BoardCanvasStroke> strokes) {
    if (!isConnected) return;
    _socket?.emit('board:canvas_replace', {
      'boardId': boardId,
      'strokes': strokes.map(_strokeToJson).toList(),
    });
  }

  void emitClear(String boardId) {
    if (!isConnected) return;
    _socket?.emit('board:clear', {'boardId': boardId});
  }

  Future<void> disconnect() async {
    final current = _socket;
    _socket = null;
    _joinedBoardId = null;
    if (current != null) {
      current.dispose();
    }
    if (!_connectionController.isClosed) {
      _connectionController.add(false);
    }
  }

  Future<void> dispose() async {
    await disconnect();
    await _connectionController.close();
    await _remoteStrokeController.close();
    await _remoteCanvasReplaceController.close();
    await _remoteClearController.close();
    await _remoteModeController.close();
  }
}

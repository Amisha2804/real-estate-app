import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../config/app_config.dart';
import '../storage/local_storage.dart';

/// Incoming chat event from the server.
class IncomingMessage {
  final String conversationId;
  final Map<String, dynamic> message;
  const IncomingMessage(this.conversationId, this.message);
}

/// Thin wrapper over socket.io for real-time chat.
/// No-ops in mock mode so the app runs without a backend.
class SocketService {
  SocketService(this._storage);
  final LocalStorage _storage;

  io.Socket? _socket;
  final _controller = StreamController<IncomingMessage>.broadcast();

  Stream<IncomingMessage> get messages => _controller.stream;
  bool get isConnected => _socket?.connected ?? false;

  void connect() {
    if (AppConfig.useMockData || _socket != null) return;
    final token = _storage.accessToken;
    if (token == null) return;

    _socket = io.io(
      AppConfig.socketUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setAuth({'token': token})
          .build(),
    );

    _socket!
      ..connect()
      ..on('message:new', (data) {
        if (data is Map) {
          final map = Map<String, dynamic>.from(data);
          final convId = (map['conversationId'] ?? '') as String;
          final msg = Map<String, dynamic>.from(map['message'] as Map);
          _controller.add(IncomingMessage(convId, msg));
        }
      });
  }

  void joinConversation(String conversationId) {
    _socket?.emit('conversation:join', conversationId);
  }

  void leaveConversation(String conversationId) {
    _socket?.emit('conversation:leave', conversationId);
  }

  /// Optional: send via socket (REST is used as the primary path in the UI).
  void sendMessage(String conversationId, String content) {
    _socket?.emit('message:send', {'conversationId': conversationId, 'content': content});
  }

  void dispose() {
    _socket?.dispose();
    _socket = null;
    _controller.close();
  }
}

final socketServiceProvider = Provider<SocketService>((ref) {
  final service = SocketService(ref.watch(localStorageProvider));
  ref.onDispose(service.dispose);
  return service;
});

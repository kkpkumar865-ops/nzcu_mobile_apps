import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:nzcu_driver/services/baseurl/api_path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';

class SupportSocketService {
  static final SupportSocketService _instance =
      SupportSocketService._internal();

  factory SupportSocketService() => _instance;

  SupportSocketService._internal();

  IO.Socket? _socket;

  final Set<String> _joinedTicketIds = {};

  bool get isConnected => _socket?.connected ?? false;

  Function(Map<String, dynamic>)? onTicketUpdated;
  Function(Map<String, dynamic>)? onMessageReceived;
  Function(Map<String, dynamic>)? onTicketAssigned;
  Function(Map<String, dynamic>)? onMessagesRead;
  Function(Map<String, dynamic>)? onTyping;

  Map<String, dynamic>? _parseEventData(dynamic data) {
    if (data is! Map) return null;

    return data.map((key, value) => MapEntry(key.toString(), value));
  }

  void _handleEvent(
    String event,
    dynamic data,
    Function(Map<String, dynamic>)? callback,
  ) {
    final eventData = _parseEventData(data);

    if (eventData == null) {
      AppLogger.d('[SupportSocket] Invalid data received for $event: $data');
      return;
    }

    AppLogger.d('[SupportSocket] $event: $eventData');
    callback?.call(eventData);
  }

  Future<void> connect() async {
    try {
      if (_socket != null) {
        if (!_socket!.connected) {
          AppLogger.d('[SupportSocket] Reconnecting existing socket...');
          _socket!.connect();
        }
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null || token.trim().isEmpty) {
        AppLogger.d('[SupportSocket] Cannot connect: auth token missing.');
        return;
      }

      AppLogger.d('[SupportSocket] Connecting to ${ApiPath.SOCKET_URL}...');

      final socket = IO.io(
        ApiPath.SOCKET_URL,
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .disableAutoConnect()
            .setAuth({'token': token})
            .setExtraHeaders({'Authorization': 'Bearer $token'})
            .build(),
      );

      _socket = socket;

      socket.onConnect((_) {
        AppLogger.d('[SupportSocket] Connected successfully.');

        for (final ticketId in _joinedTicketIds) {
          socket.emit('support:joinRoom', {'ticketId': ticketId});
        }
      });

      socket.onDisconnect((_) {
        AppLogger.d('[SupportSocket] Disconnected.');
      });

      socket.on('support:ticketUpdated', (data) {
        _handleEvent('support:ticketUpdated', data, onTicketUpdated);
      });

      socket.on('support:receiveMessage', (data) {
        _handleEvent('support:receiveMessage', data, onMessageReceived);
      });

      socket.on('support:ticketAssigned', (data) {
        _handleEvent('support:ticketAssigned', data, onTicketAssigned);
      });

      socket.on('support:messagesRead', (data) {
        _handleEvent('support:messagesRead', data, onMessagesRead);
      });

      socket.on('support:typing', (data) {
        _handleEvent('support:typing', data, onTyping);
      });

      socket.on('support:error', (data) {
        AppLogger.d('[SupportSocket] Backend error: $data');
      });

      socket.onConnectError((error) {
        AppLogger.d('[SupportSocket] Connection error: $error');
      });

      socket.onError((error) {
        AppLogger.d('[SupportSocket] Socket error: $error');
      });

      AppLogger.d('[SupportSocket] Starting socket connection...');
      socket.connect();
    } catch (error, stackTrace) {
      AppLogger.d('[SupportSocket] Connection failed: $error');
      AppLogger.d('$stackTrace');
    }
  }

  void joinTicketRoom(String ticketId) {
    if (ticketId.trim().isEmpty) return;

    _joinedTicketIds.add(ticketId);

    final socket = _socket;

    if (socket == null || !socket.connected) {
      AppLogger.d('[SupportSocket] Room join queued. Socket is not connected.');
      return;
    }

    AppLogger.d('[SupportSocket] Joining ticket room: $ticketId');

    socket.emit('support:joinRoom', {'ticketId': ticketId});
  }

  void leaveTicketRoom(String ticketId) {
    if (ticketId.trim().isEmpty) return;

    _joinedTicketIds.remove(ticketId);

    final socket = _socket;

    if (socket == null || !socket.connected) return;

    AppLogger.d('[SupportSocket] Leaving ticket room: $ticketId');

    socket.emit('support:leaveRoom', {'ticketId': ticketId});
  }

  void sendMessage(String ticketId, String message) {
    final socket = _socket;

    if (socket == null || !socket.connected) {
      AppLogger.d(
        '[SupportSocket] Cannot send message: socket is disconnected.',
      );
      return;
    }

    if (ticketId.trim().isEmpty || message.trim().isEmpty) return;

    AppLogger.d(
      '[SupportSocket] Sending message to ticket: $ticketId '
      '(length: ${message.length})',
    );

    socket.emit('support:sendMessage', {
      'ticketId': ticketId,
      'message': message,
    });
  }

  void markRead(String ticketId) {
    final socket = _socket;

    if (socket == null || !socket.connected) return;
    if (ticketId.trim().isEmpty) return;

    AppLogger.d('[SupportSocket] Marking messages as read: $ticketId');

    socket.emit('support:markRead', {'ticketId': ticketId});
  }

  void setTyping(String ticketId, bool isTyping) {
    final socket = _socket;

    if (socket == null || !socket.connected) return;
    if (ticketId.trim().isEmpty) return;

    AppLogger.d('[SupportSocket] Typing: $isTyping for ticket: $ticketId');

    socket.emit('support:typing', {'ticketId': ticketId, 'isTyping': isTyping});
  }

  void disconnect() {
    final socket = _socket;

    if (socket == null) return;

    AppLogger.d('[SupportSocket] Disconnecting...');

    _joinedTicketIds.clear();
    socket.disconnect();
  }
}

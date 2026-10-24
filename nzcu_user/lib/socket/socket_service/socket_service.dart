import 'dart:async';
import 'dart:io';

import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:nzcu_user/utils/talker_service.dart';

import '../../services/api_path.dart';
import '../../services/dio_service.dart';

class UserSocketService {
  UserSocketService._();
  static final UserSocketService instance = UserSocketService._();
  static const _locationInterval = Duration(seconds: 2);

  IO.Socket? _socket;
  Timer? _locationTimer;

  bool _isConnected = false;
  bool _isRideRequested = false;
  bool _isDriverAssigned = false;

  String? _userId;
  String? _socketId;

  double _lat = 0;
  double _lng = 0;
  bool _isUpdatingLocation = false;

  Map<String, dynamic>? _currentRide;
  List<Map<String, dynamic>> _nearbyDrivers = [];

  final Map<String, List<void Function(dynamic)>> _listeners = {};

  // ===================== PUBLIC GETTERS =====================

  bool get isConnected => _isConnected;
  bool get isRideRequested => _isRideRequested;
  bool get isDriverAssigned => _isDriverAssigned;

  String? get socketId => _socketId;
  String? get userId => _userId;

  Map<String, dynamic>? get currentRide => _currentRide;
  List<Map<String, dynamic>> get nearbyDrivers => _nearbyDrivers;

  // ===================== CONNECTION =====================

  Future<bool> connect() async {
    TalkerService.instance.info('🔌 UserSocketService: Starting connection...');

    if (_socket != null && _isConnected) {
      TalkerService.instance.info(
        '✅ UserSocketService: Already connected (Socket ID: $_socketId)',
      );
      return true;
    }
    disconnect();

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    _userId = prefs.getString('userId');

    TalkerService.instance.info(
      '🔍 UserSocketService: Token length: ${token?.length ?? 0}',
    );
    TalkerService.instance.info('🔍 UserSocketService: User ID: $_userId');

    if (token == null || token.isEmpty) {
      TalkerService.instance.info(
        '❌ UserSocketService: Missing or empty auth token',
      );
      _notify('socket:error', 'Missing auth token');
      return false;
    }

    TalkerService.instance.info(
      '🔌 UserSocketService: Creating socket connection to $ApiPath.socketUrl',
    );
    final options = IO.OptionBuilder()
        .setTransports(['websocket'])
        .setAuth({'token': token})
        .setQuery({
          'userRole': 'User',
          'platform': Platform.operatingSystem,
          'userId': _userId,
        })
        .setReconnectionAttempts(50) // Increased for better background resilience
        .setTimeout(20000)
        .enableReconnection()
        .build();
    
    // CRITICAL: Force new socket, ignoring cached URL. 
    // Prevents Account B from reusing Account A's token.
    options['forceNew'] = true;

    _socket = IO.io(ApiPath.socketUrl, options);

    _registerListeners();
    TalkerService.instance.info('🔌 UserSocketService: Connecting socket...');
    _socket!.connect();

    return _waitForConnect();
  }

  Future<bool> _waitForConnect() {
    final completer = Completer<bool>();
    Timer(const Duration(seconds: 15), () {
      if (!completer.isCompleted) completer.complete(false);
    });

    _socket!.once('connect', (_) {
      if (!completer.isCompleted) completer.complete(true);
    });

    _socket!.once('connect_error', (_) {
      if (!completer.isCompleted) completer.complete(false);
    });

    return completer.future;
  }

  void disconnect() {
    TalkerService.instance.info(
      '🔌 UserSocketService: Disconnecting socket...',
    );
    _locationTimer?.cancel();
    _socket?.disconnect();
    _socket = null;

    _isConnected = false;
    _isDriverAssigned = false;
    _isRideRequested = false;
    _socketId = null;
    _userId = null;
    _currentRide = null;
    _nearbyDrivers = [];

    TalkerService.instance.info('✅ UserSocketService: Disconnected and State Cleared');
  }

  // ===================== SOCKET EVENTS =====================

  void _registerListeners() {
    final s = _socket!;
    s.onAny((e, d) => TalkerService.instance.info('👍 EVENT: $e | $d'));

    s.on('connect', (_) async {
      _isConnected = true;
      _socketId = s.id;
      TalkerService.instance.info(
        '✅ UserSocketService: Connected! Socket ID: $_socketId',
      );
      _notify('socket:connected', _socketId);

      await _updateLocation();
      emitUserOnline();

      // 🔑 Active order detection is now handled via 'ride:reconnected' event
      // sent by the server upon connection if a ride is active.
    });

    s.on('disconnect', (_) {
      _isConnected = false;
      _stopLocationUpdates();
      TalkerService.instance.info(
        '⚠️ UserSocketService: Disconnected from socket',
      );
      _notify('socket:disconnected', null);
    });

    s.on('connect_error', (error) {
      TalkerService.instance.info(
        '❌ UserSocketService: Connection error: $error',
      );
      _notify('socket:error', error);
    });

    s.on('ride:requested', (data) {
      final orderId = data?['orderId'];
      if (orderId == null) return;
      TalkerService.instance.info(
        '🎟️ UserSocketService: Joining ride room: ride:$orderId',
      );
      joinRideRoom(orderId.toString());
    });

    s.on('ride:accepted', (data) {
      final orderId = data['orderId'] ?? data['rideId'];
      TalkerService.instance.info(
        '🚗 UserSocketService: Ride accepted! ID: $orderId',
      );
      _isDriverAssigned = true;
      _stopLocationUpdates();

      // Merge into existing _currentRide to preserve totalFare, orderType,
      // paymentMethod, addresses, and other fields set during requestRide.
      _currentRide = {
        ...?_currentRide, // preserve existing data (totalFare, etc.)
        ...data, // overlay everything from the accepted event
        'orderId': orderId,
        'status': 'accepted',
      };

      // Ensure we are in the ride room to receive location updates
      if (orderId != null) {
        joinRideRoom(orderId.toString());
      }

      _notify('ride:accepted', data);
    });

    s.on('ride:arriving', (data) {
      TalkerService.instance.info('🕐 UserSocketService: Driver arriving');
      _notify('ride:arriving', data);
    });

    s.on('driver:arrived', (data) {
      TalkerService.instance.info('📍 UserSocketService: Driver arrived');
      _notify('driver:arrived', data);
    });

    s.on('ride:started', (data) {
      TalkerService.instance.info('🚗 UserSocketService: Ride started');
      _notify('ride:started', data);
    });

    s.on('ride:otp_verified', (data) {
      TalkerService.instance.info('🔐 UserSocketService: OTP verified');
      _notify('ride:otp_verified', data);
    });

    s.on('ride:location', (data) {
      // Driver location updates
      _notify('ride:location', data);
    });

    s.on('ride:status', (data) {
      final status = (data['status'] ?? data['orderStatus'] ?? '').toString();
      final message = (data['message'] ?? '').toString();
      final orderId = data['orderId'] ?? data['rideId'];

      TalkerService.instance.info(
        '📍 UserSocketService: Ride status update: $status',
      );

      // Soft cancellation handling: Driver cancelled, system searching for new one
      if (status == 'Cancelled' &&
          message.toLowerCase().contains('searching for a new driver')) {
        TalkerService.instance.info(
          '⚠️ UserSocketService: Soft cancellation detected - resetting driver assignment',
        );
        _isDriverAssigned = false;

        // Restart location updates specifically for "waiting" mode
        // We do NOT stop location updates here, effectively we might want to ensure they represent "waiting"
        // Actually emitUserOnline handles starting it if !isDriverAssigned.
        // But let's restart explicitly if we were stopped.
        if (_isConnected) {
          _startLocationUpdates();
        }

        if (_currentRide != null) {
          _currentRide!.remove('driver');
          _currentRide!.remove('vehicle');
          _currentRide!.remove('otp');
          _currentRide!['status'] = status; // Ensure status is updated
        }
      }

      // FALLBACK: If we missed ride:accepted, but driver is arriving/started, sync state
      if (!_isDriverAssigned &&
          [
            'accepted',
            'arriving',
            'arrived',
            'started',
            'progress',
          ].contains(status.toLowerCase())) {
        TalkerService.instance.info(
          '⚡ UserSocketService: Status fallback triggering state sync',
        );
        _isDriverAssigned = true;
        _stopLocationUpdates();
        _currentRide ??= {'orderId': orderId, 'status': status};
      }

      if (_currentRide != null && _currentRide?['orderId'] == orderId) {
        _currentRide!['status'] = status;
      }

      _notify('ride:status', data);
    });

    s.on('ride:completed', (d) {
      TalkerService.instance.info('✅ UserSocketService: Ride completed');
      clearCurrentRide();
      _notify('ride:completed', d);
    });

    s.on('ride:orderCancelled', (d) {
      TalkerService.instance.info('❌ UserSocketService: Ride cancelled');
      clearCurrentRide();
      _notify('ride:cancelled', d);
    });

    s.on('ride:reconnected', (d) {
      try {
        if (d != null && (d['orderId'] != null || d['rideId'] != null)) {
          final orderId = d['orderId'] ?? d['rideId'];
          final status = (d['status'] ?? d['orderStatus'] ?? 'Pending')
              .toString();

          // Don't restore cancelled rides
          if (status.toLowerCase() == 'cancelled') {
            _notify('ride:reconnected', null);
            return;
          }

          // Update internal state
          // Ensure we preserve the structure expected by the app
          _currentRide = Map<String, dynamic>.from(d);
          if (!_currentRide!.containsKey('orderId'))
            _currentRide!['orderId'] = orderId;
          if (!_currentRide!.containsKey('status'))
            _currentRide!['status'] = status;

          _isRideRequested = true;

          // Check if driver is assigned based on status
          final lowerStatus = status.toLowerCase();
          if ([
            'accepted',
            'arriving',
            'arrived',
            'started',
            'progress',
          ].contains(lowerStatus)) {
            _isDriverAssigned = true;
            _stopLocationUpdates();
          }

          // Join the ride room
          joinRideRoom(orderId.toString());
        }
      } catch (e) {
        TalkerService.instance.info(
          '❌ UserSocketService: Error processing ride:reconnected event: $e',
        );
      }

      // Notify listeners
      _notify('ride:reconnected', d);
    });

    s.on('rider:nearby-drivers', (data) {
      final count = (data as List?)?.length ?? 0;
      // TalkerService.instance.info('🚕 UserSocketService: Nearby drivers updated: $count drivers');
      _nearbyDrivers = List<Map<String, dynamic>>.from(data ?? []);
      _notify('nearbyDrivers', _nearbyDrivers);
    });

    // ===== CHAT =====
    s.on('chat:receiveMessage', (d) {
      TalkerService.instance.info('💬 UserSocketService: Message received');
      _notify('chat:message', d);
    });
    s.on('chat:history', (d) => _notify('chat:history', d));
    s.on('chat:messageSent', (d) => _notify('chat:sent', d));
    s.on('chat:error', (d) {
      TalkerService.instance.info('❌ UserSocketService: Chat error: $d');
      _notify('chat:error', d);
    });
    s.on('chat:messageRead', (d) {
      TalkerService.instance.info(
        '💬 UserSocketService: Messages marked as read',
      );
      _notify('chat:messageRead', d);
    });
  }

  // ===================== LOCATION =====================

  Future<void> _updateLocation() async {
    if (_isUpdatingLocation) return; // Prevent overlapping GPS requests
    _isUpdatingLocation = true;
    try {
      // Only check — never request (no system popup)
      final status = await Permission.location.status;
      if (!status.isGranted) return;

      // Fast fallback: use last-known position (instant, no timeout risk)
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        _lat = lastKnown.latitude;
        _lng = lastKnown.longitude;
      }

      // Attempt fresh position with shorter timeout
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
        timeLimit: const Duration(seconds: 10),
      );
      _lat = pos.latitude;
      _lng = pos.longitude;
    } on TimeoutException catch (_) {
      // GPS timed out — last-known position is already set above
    } catch (_) {
      // Silently handle other errors (permission, service disabled, etc.)
    } finally {
      _isUpdatingLocation = false;
    }
  }

  void _startLocationUpdates() {
    if (_isDriverAssigned) {
      TalkerService.instance.info(
        '⚠️ UserSocketService: Driver assigned, skipping location updates',
      );
      return;
    }

    _stopLocationUpdates();
    /*TalkerService.instance.info('🔄 UserSocketService: Location updates started (every 3 seconds)');*/

    _locationTimer = Timer.periodic(_locationInterval, (_) async {
      if (!_isConnected || _isDriverAssigned) return;

      await _updateLocation();
      /*TalkerService.instance.info('📤 UserSocketService: Sending rider:location event');*/

      _socket!.emit('rider:location', {
        'latitude': _lat,
        'longitude': _lng,
        'maxDistance': 5,
      });
    });
  }

  void _stopLocationUpdates() {
    _locationTimer?.cancel();
    _locationTimer = null;
  }

  // ===================== EMITS =====================

  void emitUserOnline() {
    if (!_isConnected) {
      TalkerService.instance.info(
        '⚠️ UserSocketService: Cannot emit user:online - not connected',
      );
      return;
    }

    TalkerService.instance.info(
      '📍 UserSocketService: Emitting user:online event',
    );
    TalkerService.instance.info('   📍 Location: ($_lat, $_lng)');

    _socket!.emit('user:online', {
      'latitude': _lat,
      'longitude': _lng,
      'timestamp': DateTime.now().toIso8601String(),
    });

    TalkerService.instance.info(
      '✅ UserSocketService: user:online event emitted successfully',
    );

    if (!_isDriverAssigned) {
      TalkerService.instance.info(
        '🔄 UserSocketService: Starting periodic location updates (every 3s)',
      );
      _startLocationUpdates();
    }
  }

  bool requestRide(Map<String, dynamic> data) {
    if (!_isConnected) {
      TalkerService.instance.info(
        '❌ UserSocketService: Cannot request ride - not connected',
      );
      return false;
    }

    // clearCurrentRide(); // Don't clear! We are starting a ride.

    data['pickupLocation'] ??= {'latitude': _lat, 'longitude': _lng};

    // Set local state immediately so UI updates
    _currentRide = Map<String, dynamic>.from(data);
    _currentRide!['status'] = 'searching';

    _socket!.emit('ride:request', data);
    _isRideRequested = true;

    // Join room immediately because the API already gave us the ID
    final orderId = data['orderId'] ?? data['rideId'];
    if (orderId != null) {
      TalkerService.instance.info(
        '🎟️ UserSocketService: Joining ride room immediately: $orderId',
      );
      joinRideRoom(orderId.toString());
    }

    TalkerService.instance.info('✅ UserSocketService: ride:request emitted');
    return true;
  }

  void cancelRide(String orderId, {String reason = ''}) {
    if (!_isConnected) return;

    _socket!.emit('ride:cancel', {'orderId': orderId, 'reason': reason});

    clearCurrentRide();
  }

  void joinRideRoom(String orderId) {
    _socket?.emit('join:room', {'roomName': 'ride:$orderId'});
  }

  // ===================== CHAT =====================

  void joinChatRoom(String rideId, String orderId, String chatId) {
    if (!_isConnected) return;
    TalkerService.instance.info(
      '💬 UserSocketService: Joining chat room: $chatId',
    );

    // Try standard room join pattern
    _socket!.emit('join:room', {'roomName': 'chat:$chatId'});

    // Also emit specific event just in case
    _socket!.emit('join:chat', {
      'rideId': rideId,
      'orderId': orderId,
      'chatId': chatId,
    });
  }

  void leaveChatRoom(String rideId) {
    if (!_isConnected) return;
    TalkerService.instance.info(
      '💬 UserSocketService: Leaving chat room for ride: $rideId',
    );
    _socket!.emit('leave:chat', {'rideId': rideId});
  }

  /// Emit read receipt to server. Graceful no-op if backend ignores it.
  void markMessagesRead(String chatId) {
    if (!_isConnected) return;
    _socket!.emit('chat:markRead', {'chatId': chatId});
  }

  void sendChatMessage({
    required String orderId,
    required String message,
    required String receiverId,
    String? chatId,
  }) {
    if (!_isConnected) return;

    final data = {
      'chatId': chatId,
      'rideId': orderId, // Mapped orderId to rideId as per requirement
      'message': message,
      'messageType': 'text',
      // Keeping these for safety but prioritizing the user's requested fields
      'senderId': _userId,
      'receiverId': receiverId,
      'timestamp': DateTime.now().toIso8601String(),
    };

    TalkerService.instance.info(
      '💬 UserSocketService: Sending message payload: $data',
    );
    _socket!.emit('chat:sendMessage', data);
  }

  // ===================== LISTENERS =====================

  void addListener(String event, void Function(dynamic) cb) {
    _listeners.putIfAbsent(event, () => []).add(cb);
  }

  void removeListener(String event, void Function(dynamic) cb) {
    _listeners[event]?.remove(cb);
  }

  void _notify(String event, dynamic data) {
    for (final cb in _listeners[event] ?? []) {
      cb(data);
    }
  }

  void clearCurrentRide() {
    _currentRide = null;
    _isRideRequested = false;
    _isDriverAssigned = false;
    // Restart location updates to see nearby drivers again
    emitUserOnline();
  }

  /// Fetch current order from API once (called on app resume for instant data)
  Future<void> fetchCurrentOrderOnce() async {
    if (_currentRide != null) return; // Already have ride data

    try {
      final dioService = Get.find<DioService>();
      final response = await dioService.get(ApiPath.getCurrentOrder);

      if (response != null && response.statusCode == 200) {
        final data = response.data;

        if (data['success'] == true && data['order'] != null) {
          final order = data['order'] as Map<String, dynamic>;
          final orderId = order['_id'] ?? order['id'];
          final status = order['orderStatus'] ?? 'Pending';

          // Don't restore cancelled rides
          if (status.toString().toLowerCase() == 'cancelled') {
            return;
          }

          // Update internal state
          _currentRide = order;
          _currentRide!['orderId'] = orderId;
          _currentRide!['status'] = status;
          _isRideRequested = true;

          // Join ride room
          joinRideRoom(orderId.toString());

          // Notify listeners
          _notify('ride:reconnected', order);
        }
      }
    } catch (e) {
      // Silent fail - socket events will handle ride state
    }
  }
}

/// global instance
final userSocketService = UserSocketService.instance;

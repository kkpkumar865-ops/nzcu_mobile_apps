import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';
import 'package:nzcu_user/socket/socket_service/socket_service.dart';

import 'package:nzcu_user/models/chat_message_model.dart';
import 'package:nzcu_user/controller/user_controller.dart';
import 'package:nzcu_user/controller/ride_history_controller.dart';
import 'package:nzcu_user/controller/ride/scheduled_ride_controller.dart';
import 'package:nzcu_user/controller/location/location_controller.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/notification/notification_service.dart';

class UserSocketController extends GetxController with WidgetsBindingObserver {
  final UserSocketService _service = userSocketService;

  // ===================== REACTIVE STATE =====================

  final isConnected = false.obs;
  final isRideRequested = false.obs;
  final isDriverAssigned = false.obs;

  final socketId = RxnString();
  final userId = RxnString();

  final currentRide = Rxn<Map<String, dynamic>>();
  final nearbyDrivers = <Map<String, dynamic>>[].obs;
  final rideStatus = Rxn<Map<String, dynamic>>(); // For ride status updates
  final messages = <ChatMessage>[].obs;
  final unreadCount = 0.obs;
  final isChatScreenOpen = false.obs;

  // Real-time driver tracking
  final driverLocation = Rxn<Map<String, dynamic>>(); // {lat, lng, heading}

  // Previous driver position for heading calculation
  double? _prevDriverLat;
  double? _prevDriverLng;

  // ===================== LIFECYCLE =====================

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    TalkerService.instance.info('🎮 UserSocketController: Initializing...');

    _service.addListener('socket:connected', _onConnected);
    _service.addListener('socket:disconnected', _onDisconnected);

    _service.addListener('ride:accepted', _onRideAccepted);
    _service.addListener('ride:status', _onRideStatus);
    _service.addListener('ride:completed', _onRideCompleted);
    _service.addListener('ride:cancelled', _onRideCancelled);
    _service.addListener('ride:reconnected', _onRideReconnected);
    _service.addListener(
      'ride:location',
      _onDriverLocationUpdate,
    ); // New listener

    _service.addListener('nearbyDrivers', _onNearbyDrivers);
    _service.addListener('chat:message', _onChatMessage);
    _service.addListener('chat:messageRead', _onChatMessageRead);

    TalkerService.instance.info(
      '✅ UserSocketController: Initialized with event listeners',
    );
  }

  @override
  void onClose() {
    TalkerService.instance.info('🎮 UserSocketController: Closing...');
    _service.disconnect();
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  // ===================== LIFECYCLE (WidgetsBindingObserver) =====================

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      TalkerService.instance.info(
        '🎮 UserSocketController: App resumed - checking connection...',
      );
      // 1. Force reconnect if disconnected
      if (!isConnected.value) {
        connect();
      }

      // 2. Force a state sync from the API (backup)
      syncActiveRide();
    }
  }

  // ===================== SOCKET =====================

  Future<bool> connect() async {
    TalkerService.instance.info(
      '🎮 UserSocketController: Requesting socket connection...',
    );
    final result = await _service.connect();

    if (result) {
      TalkerService.instance.info(
        '✅ UserSocketController: Connection successful',
      );
    } else {
      TalkerService.instance.info('❌ UserSocketController: Connection failed');
    }

    _syncState();
    TalkerService.instance.info(
      '🎮 UserSocketController: State synced after connection attempt',
    );
    TalkerService.instance.info('   📊 isConnected: ${isConnected.value}');
    TalkerService.instance.info('   📊 socketId: ${socketId.value}');

    return result;
  }

  void disconnect() {
    TalkerService.instance.info(
      '🎮 UserSocketController: Requesting disconnect...',
    );
    _service.disconnect();
    
    // Clear additional reactive state not covered by _syncState's first pass
    rideStatus.value = null;
    driverLocation.value = null;
    unreadCount.value = 0;
    messages.clear();
    _processedMessageIds.clear();
    
    _syncState();
    TalkerService.instance.info(
      '✅ UserSocketController: Disconnected and state synced',
    );
  }

  /// Clears only the ride-related data without disconnecting the socket.
  /// Useful after payment is completed.
  void clearRideData() {
    TalkerService.instance.info('🧹 UserSocketController: Clearing ride data...');
    _service.clearCurrentRide();
    currentRide.value = null;
    rideStatus.value = null;
    driverLocation.value = null;
    isRideRequested.value = false;
    isDriverAssigned.value = false;
    messages.clear();
    unreadCount.value = 0;
    _processedMessageIds.clear();

    TalkerService.instance.info('✅ UserSocketController: Ride data cleared');
  }

  // ===================== RIDE =====================

  bool requestRide(Map<String, dynamic> rideData) {
    TalkerService.instance.info('🎮 UserSocketController: Requesting ride...');
    TalkerService.instance.info('   📦 Ride data: $rideData');

    final success = _service.requestRide(rideData);
    _syncState();

    if (success) {
      TalkerService.instance.info(
        '✅ UserSocketController: Ride request emitted',
      );
    } else {
      TalkerService.instance.info(
        '❌ UserSocketController: Failed to emit ride request (disconnected)',
      );
    }
    return success;
  }

  void cancelRide(String orderId, {String reason = ''}) {
    TalkerService.instance.info(
      '🎮 UserSocketController: Cancelling ride $orderId',
    );
    TalkerService.instance.info('   📝 Reason: $reason');
    _service.cancelRide(orderId, reason: reason);
    _syncState();
    TalkerService.instance.info(
      '✅ UserSocketController: Ride cancelled, state synced',
    );
  }

  // ===================== CHAT =====================

  void sendChatMessage({
    required String orderId,
    required String message,
    required String receiverId,
  }) {
    TalkerService.instance.info(
      '🎮 UserSocketController: Sending chat message',
    );
    TalkerService.instance.info('   📦 Order ID: $orderId');
    TalkerService.instance.info('   📦 Receiver: $receiverId');
    TalkerService.instance.info('   📦 Chat ID: ${currentChatId.value}');
    _service.sendChatMessage(
      orderId: orderId,
      message: message,
      receiverId: receiverId,
      chatId: currentChatId.value,
    );

    // Optimistic UI update
    messages.add(
      ChatMessage(
        text: message,
        senderId: userId.value ?? '',
        receiverId: receiverId,
        timestamp: DateTime.now().toIso8601String(),
        isSender: true,
        status: MessageStatus.sent,
      ),
    );
  }

  // ===================== INTERNAL SYNC =====================

  void _syncState() {
    TalkerService.instance.info(
      '🔄 UserSocketController: Syncing state from service...',
    );

    // 1. Sync Data First
    socketId.value = _service.socketId;
    userId.value = _service.userId;
    currentRide.value = _service.currentRide;
    nearbyDrivers.assignAll(_service.nearbyDrivers);

    // 2. Sync Status Flags Second (Trigger listeners after data is ready)
    final wasConnected = isConnected.value;
    isConnected.value = _service.isConnected;
    isRideRequested.value = _service.isRideRequested;
    isDriverAssigned.value = _service.isDriverAssigned;

    // Detect Reconnection: transitioned from false -> true
    if (!wasConnected && isConnected.value) {
      _refreshDataOnReconnect();
    }

    TalkerService.instance.info('✅ UserSocketController: State synced');
    TalkerService.instance.info('   📊 Connected: ${isConnected.value}');
    TalkerService.instance.info(
      '   📊 Ride Requested: ${isRideRequested.value}',
    );
    TalkerService.instance.info(
      '   📊 Driver Assigned: ${isDriverAssigned.value}',
    );
    TalkerService.instance.info(
      '   📊 Nearby Drivers: ${nearbyDrivers.length}',
    );
  }

  // ===================== EVENT HANDLERS =====================

  void _onConnected(dynamic data) {
    TalkerService.instance.info(
      '🎮 UserSocketController: Socket connected event received',
    );
    _syncState();
  }

  void _onDisconnected(dynamic data) {
    TalkerService.instance.info(
      '🎮 UserSocketController: Socket disconnected event received',
    );
    _syncState();
  }

  void _onRideAccepted(dynamic data) {
    TalkerService.instance.info(
      '🎮 UserSocketController: Ride accepted event received',
    );
    _syncState();
  }

  void _onRideStatus(dynamic data) {
    TalkerService.instance.info(
      '🎮 UserSocketController: Ride status event received',
    );
    if (data is Map<String, dynamic>) {
      rideStatus.value = data;
      TalkerService.instance.info(
        '   📊 Status: ${data['status']}, Message: ${data['message']}',
      );
    }
    _syncState();
  }

  void _onRideCompleted(dynamic data) {
    TalkerService.instance.info(
      '🎮 UserSocketController: Ride completed event received',
    );
    rideStatus.value = null; // Clear status state
    _syncState();
  }

  void _onRideCancelled(dynamic data) {
    TalkerService.instance.info(
      '🎮 UserSocketController: Ride cancelled event received',
    );
    currentRide.value = null;
    rideStatus.value = null; // Clear status state
    isRideRequested.value = false;
    isDriverAssigned.value = false;
    TalkerService.instance.info('✅ UserSocketController: Ride state cleared');
  }

  /// Handle ride reconnection event - called when app reopens with active ride
  void _onRideReconnected(dynamic data) {
    TalkerService.instance.info(
      '🎮 UserSocketController: Ride reconnected event received',
    );

    if (data is! Map<String, dynamic>) {
      TalkerService.instance.info(
        '⚠️ UserSocketController: Invalid reconnect data type',
      );
      return;
    }

    // Normalize the data: ensure 'otp' key exists (from 'rideOtp')
    final normalizedData = Map<String, dynamic>.from(data);
    if (normalizedData['rideOtp'] != null && normalizedData['otp'] == null) {
      normalizedData['otp'] = normalizedData['rideOtp'];
      TalkerService.instance.info(
        '🔄 UserSocketController: Normalized rideOtp → otp',
      );
    }

    // Update current ride with normalized data
    currentRide.value = normalizedData;
    isRideRequested.value = true;

    // Determine driver assignment based on status
    final status =
        (normalizedData['status'] ?? normalizedData['orderStatus'] ?? '')
            .toString()
            .toLowerCase();

    TalkerService.instance.info('   📊 Order Status: $status');

    final driverAssignedStatuses = [
      'accepted',
      'arriving',
      'arrived',
      'started',
      'progress',
    ];
    if (driverAssignedStatuses.contains(status)) {
      isDriverAssigned.value = true;
      TalkerService.instance.info(
        '✅ UserSocketController: Driver is assigned (status: $status)',
      );
    } else {
      isDriverAssigned.value = false;
      TalkerService.instance.info(
        '⏳ UserSocketController: Waiting for driver (status: $status)',
      );
    }

    // Also update rideStatus for consistency
    rideStatus.value = {'status': status, ...normalizedData};

    TalkerService.instance.info(
      '✅ UserSocketController: Ride reconnection state synced',
    );
  }

  void _onNearbyDrivers(dynamic data) {
    // TalkerService.instance.info('🎮 UserSocketController: Nearby drivers event received');
    if (data is List) {
      nearbyDrivers.assignAll(List<Map<String, dynamic>>.from(data));
      // TalkerService.instance.info('   📊 Updated nearby drivers count: ${nearbyDrivers.length}');
    }
  }

  void _onDriverLocationUpdate(dynamic data) {
    if (data is Map<String, dynamic>) {
      // Print the updating location coming from the socket in debug console
      TalkerService.instance.info(
        '📍 RAW DRIVER LOCATION from Socket (Room): $data',
      );

      // Extract location from nested structure: data['location']['latitude']
      final location = data['location'];
      if (location is Map<String, dynamic>) {
        final double? newLat = double.tryParse(
          (location['latitude'] ?? location['lat']).toString(),
        );
        final double? newLng = double.tryParse(
          (location['longitude'] ?? location['lng']).toString(),
        );

        if (newLat == null || newLng == null) {
          TalkerService.instance.info('⚠️ Invalid driver location data');
          return;
        }

        // Calculate heading from previous position
        double calculatedHeading = 0;
        if (_prevDriverLat != null && _prevDriverLng != null) {
          calculatedHeading = _calculateBearing(
            _prevDriverLat!,
            _prevDriverLng!,
            newLat,
            newLng,
          );
        }

        // Use server heading if provided, otherwise use calculated
        final serverHeading = location['heading'];
        final double heading = (serverHeading != null && serverHeading != 0)
            ? double.tryParse(serverHeading.toString()) ?? calculatedHeading
            : calculatedHeading;

        driverLocation.value = {
          'latitude': newLat,
          'longitude': newLng,
          'heading': heading,
          'distance': data['distance'],
          'eta': data['eta'],
          'rideId': data['rideId'],
        };

        // Store current position for next calculation
        _prevDriverLat = newLat;
        _prevDriverLng = newLng;

        TalkerService.instance.info(
          '✅ Driver location: lat=$newLat, lng=$newLng, heading=${heading.toStringAsFixed(1)}°',
        );
      } else {
        // Fallback: maybe location is already flat
        driverLocation.value = data;
      }
    }
  }

  /// Calculate bearing/heading between two GPS coordinates
  /// Returns angle in degrees (0-360) where 0/360 is North
  double _calculateBearing(double lat1, double lng1, double lat2, double lng2) {
    // Skip calculation if positions are essentially the same
    if ((lat1 - lat2).abs() < 0.00001 && (lng1 - lng2).abs() < 0.00001) {
      // Return previous heading if no movement
      return driverLocation.value?['heading']?.toDouble() ?? 0.0;
    }

    // Convert to radians
    final dLng = _toRadians(lng2 - lng1);
    final lat1Rad = _toRadians(lat1);
    final lat2Rad = _toRadians(lat2);

    // Calculate bearing using spherical trigonometry
    final x = math.sin(dLng) * math.cos(lat2Rad);
    final y =
        math.cos(lat1Rad) * math.sin(lat2Rad) -
        math.sin(lat1Rad) * math.cos(lat2Rad) * math.cos(dLng);

    final bearing = math.atan2(x, y);

    // Convert to degrees and normalize to 0-360
    return (_toDegrees(bearing) + 360) % 360;
  }

  double _toRadians(double degrees) => degrees * math.pi / 180;
  double _toDegrees(double radians) => radians * 180 / math.pi;

  // ===================== CHAT LOGIC =====================

  final isLoadingChat = false.obs;
  final currentChatId = RxnString();
  final DioService _dioService = Get.find<DioService>();

  /// Main entry point for starting a chat
  Future<void> joinChat({
    required String rideId,
    required String receiverId,
    required String receiverRole,
  }) async {
    isLoadingChat.value = true;
    try {
      // 1. Try to fetch existing chat
      String? chatId = await _fetchChatId(rideId);

      // 2. If not found, create new chat
      if (chatId == null) {
        TalkerService.instance.info(
          '💬 UserSocketController: Chat not found, creating new one...',
        );
        chatId = await _createChat(
          rideId: rideId,
          receiverId: receiverId,
          receiverRole: receiverRole,
        );
      }

      if (chatId != null) {
        currentChatId.value = chatId;

        // 3. Join socket room
        // Use orderId/rideId as the same for now
        _service.joinChatRoom(rideId, rideId, chatId);

        // 4. Fetch history
        await _fetchChatHistory(chatId);
      } else {
        TalkerService.instance.info(
          '❌ UserSocketController: Failed to get or create chat ID',
        );
      }
    } catch (e) {
      TalkerService.instance.info(
        '❌ UserSocketController: Error joining chat: $e',
      );
    } finally {
      isLoadingChat.value = false;
    }
  }

  Future<String?> _fetchChatId(String rideId) async {
    try {
      final response = await _dioService.get(
        '${ApiPath.getChatByRideId}/$rideId',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        // Handle various response structures as per RN code
        if (data['_id'] != null) return data['_id'];
        if (data['chat'] != null && data['chat']['_id'] != null) {
          return data['chat']['_id'];
        }
        if (data['data'] != null && data['data']['_id'] != null) {
          return data['data']['_id'];
        }
        if (data['id'] != null) return data['id'];
      }
      return null;
    } catch (e) {
      TalkerService.instance.info(
        '⚠️ UserSocketController: Fetch chat ID error: $e',
      );
      return null;
    }
  }

  Future<String?> _createChat({
    required String rideId,
    required String receiverId,
    required String receiverRole,
  }) async {
    try {
      final response = await _dioService.post(
        ApiPath.createChat,
        data: {
          'rideId': rideId,
          'participants': [
            {'userId': userId.value, 'role': 'rider'}, // Self
            {'userId': receiverId, 'role': receiverRole}, // Driver
          ],
        },
      );

      if (response != null &&
          (response.statusCode == 200 || response.statusCode == 201)) {
        final data = response.data;
        if (data['_id'] != null) return data['_id'];
        if (data['data'] != null && data['data']['_id'] != null) {
          return data['data']['_id'];
        }
      }
      return null;
    } catch (e) {
      TalkerService.instance.info(
        '❌ UserSocketController: Create chat error: $e',
      );
      return null;
    }
  }

  Future<void> _fetchChatHistory(String chatId) async {
    try {
      final response = await _dioService.get(
        '${ApiPath.getChatHistory}/messages/$chatId',
      );

      if (response != null && response.statusCode == 200) {
        final List rawList = (response.data is List)
            ? response.data
            : (response.data['data'] ?? []);

        final parsedMessages = rawList
            .map((m) => ChatMessage.fromJson(m, userId.value ?? ''))
            .toList();

        // Replace existing messages
        messages.assignAll(parsedMessages);
      }
    } catch (e) {
      TalkerService.instance.info(
        '❌ UserSocketController: Fetch history error: $e',
      );
    }
  }

  void leaveChat(String rideId) {
    _service.leaveChatRoom(rideId);
    currentChatId.value = null;
    messages.clear();
    _processedMessageIds.clear();
  }

  /// Reset unread count — called when user opens the chat screen.
  void markChatAsRead() {
    unreadCount.value = 0;
    // Emit to server if backend supports it (graceful fallback: no-op if not)
    if (currentChatId.value != null) {
      _service.markMessagesRead(currentChatId.value!);
    }
  }

  /// Tracks already-processed message IDs to prevent duplicates.
  ///
  /// The socket fires `chat:receiveMessage` twice because we join both a
  /// `chat:` room and emit `join:chat`. This set deduplicates them.
  final Set<String> _processedMessageIds = {};

  void _onChatMessage(dynamic data) {
    TalkerService.instance.info(
      '🎮 UserSocketController: Chat message received',
    );
    if (data != null) {
      // Handle both raw map or wrapped 'message' object
      final msgData = (data is Map<String, dynamic> && data['message'] != null)
          ? data['message']
          : data;

      if (msgData is Map<String, dynamic>) {
        // ── Deduplication guard ──
        final messageId = msgData['_id']?.toString();
        if (messageId != null && _processedMessageIds.contains(messageId)) {
          TalkerService.instance.info(
            '⏩ UserSocketController: Skipping duplicate message: $messageId',
          );
          return;
        }
        if (messageId != null) {
          _processedMessageIds.add(messageId);
        }

        final chatMsg = ChatMessage.fromJson(msgData, userId.value ?? '');

        if (!chatMsg.isSender) {
          messages.add(chatMsg);
          // Increment unread count when user is NOT viewing the chat screen
          if (!isChatScreenOpen.value) {
            unreadCount.value++;

            // Show local notification with driver's name, profile pic, and message
            _showChatLocalNotification(data, chatMsg);
          }
        } else {
          // Self-echo from server: update optimistic message status to delivered
          final idx = messages.lastIndexWhere(
            (m) =>
                m.isSender &&
                m.text == chatMsg.text &&
                m.status == MessageStatus.sent,
          );
          if (idx != -1) {
            messages[idx] = messages[idx].copyWith(
              status: MessageStatus.delivered,
            );
          }
        }
      }
    }
  }

  /// Extracts driver info from the socket payload and triggers a local
  /// notification via [NotificationService].
  void _showChatLocalNotification(dynamic rawData, ChatMessage chatMsg) {
    try {
      // The raw socket data contains senderId as a nested object with name & image
      final Map<String, dynamic>? messagePayload =
          (rawData is Map<String, dynamic> && rawData['message'] != null)
          ? rawData['message'] as Map<String, dynamic>?
          : (rawData is Map<String, dynamic> ? rawData : null);

      String senderName = 'Driver';
      String? imageUrl;

      if (messagePayload != null) {
        final senderId = messagePayload['senderId'];
        if (senderId is Map<String, dynamic>) {
          senderName = senderId['name']?.toString() ?? 'Driver';
          final imagePath = senderId['image']?.toString();
          if (imagePath != null && imagePath.isNotEmpty) {
            imageUrl = '${ApiPath.baseImageUrl}/$imagePath';
          }
        }
      }

      NotificationService.instance.showChatNotification(
        senderName: senderName,
        messageText: chatMsg.text,
        imageUrl: imageUrl,
      );
    } catch (e) {
      TalkerService.instance.info(
        '⚠️ UserSocketController: Failed to show chat notification: $e',
      );
    }
  }

  /// Handle read receipt event from server (fallback: not called if backend doesn't emit).
  void _onChatMessageRead(dynamic data) {
    TalkerService.instance.info(
      '🎮 UserSocketController: Messages marked as read',
    );
    // Mark all sent messages as read
    for (int i = 0; i < messages.length; i++) {
      if (messages[i].isSender && messages[i].status != MessageStatus.read) {
        messages[i] = messages[i].copyWith(status: MessageStatus.read);
      }
    }
  }

  /// Sync active ride - fetches from API for instant data on resume
  void syncActiveRide() {
    _service.fetchCurrentOrderOnce();
    _syncState();
  }

  // ===================== RECONNECT REFRESH LOGIC =====================

  void _refreshDataOnReconnect() {
    TalkerService.instance.info(
      '🔄 UserSocketController: Global Data Refresh Triggered!',
    );

    // 1. Fetch User Data
    if (Get.isRegistered<UserController>()) {
      Get.find<UserController>().fetchUserById();
    }

    // 2. Fetch Active and History Rides
    if (Get.isRegistered<RideHistoryController>()) {
      // This internally triggers ActiveRideController refresh too
      Get.find<RideHistoryController>().fetchAll(isRefresh: true);
    }

    // 3. Fetch Scheduled Rides
    if (Get.isRegistered<ScheduledRideController>()) {
      Get.find<ScheduledRideController>().fetchScheduledRides();
    }

    // 4. Fetch City Data (Force Refresh on Reconnect)
    if (Get.isRegistered<LocationController>()) {
      Get.find<LocationController>().fetchCityData(forceRefresh: true);
    }
  }
} // End of class

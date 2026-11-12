import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nzcu_driver/controllers/chart_id_controller/chat_notification_controller.dart';
import 'package:nzcu_driver/controllers/chart_id_controller/chatid_controller.dart';
import 'package:nzcu_driver/core/network/dio_client.dart';
import 'package:nzcu_driver/services/apiservices/socket_manager.dart';
import 'package:nzcu_driver/services/baseurl/api_path.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';
import 'package:nzcu_driver/utilities/widgets/custom_images.dart';

class ChatScreen extends StatefulWidget {
  final Map<String, dynamic>? rideData;
  final dynamic profileImage;
  final dynamic driverName;

  const ChatScreen({
    super.key,
    required this.rideData,
    required this.profileImage,
    required this.driverName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ChatidController chartidController = Get.find<ChatidController>();
  final ChatNotificationController chatNotificationController =
      Get.find<ChatNotificationController>();
  final FocusNode _focusNode = FocusNode();

  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _isLoadingHistory = false;
  bool _isConnected = false;
  String? _chatId;
  SocketManager? _socketManager;
  bool _mounted = true;
  String? _driverId;
  String? _driverName;
  bool _isSending = false;
  Timer? _sendTimeoutTimer;

  @override
  void initState() {
    super.initState();
    _mounted = true;
    AppLogger.d('💬 ChatScreen initState');

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      chatNotificationController.setChatScreenActive(true);
      await _loadDriverInfo();
      await _initializeChat();
    });

    _focusNode.addListener(() {
      if (_focusNode.hasFocus && _mounted) {
        Future.delayed(const Duration(milliseconds: 300), () {
          _scrollToBottom();
        });
      }
    });
  }

  Future<void> _loadDriverInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _driverId = prefs.getString("driver_userid");

      final storedDriverData = prefs.getString('driverData');
      if (storedDriverData != null) {
        final driverData = Map<String, dynamic>.from(
          json.decode(storedDriverData),
        );
        _driverName =
            driverData['name'] ?? driverData['driverName'] ?? 'Driver';
      }

      AppLogger.d('👤 Driver info loaded: $_driverName (ID: $_driverId)');
    } catch (e) {
      AppLogger.d('❌ Error loading driver info: $e');
    }
  }

  @override
  void dispose() {
    AppLogger.d('💬 ChatScreen dispose');
    _mounted = false;

    _sendTimeoutTimer?.cancel();
    _sendTimeoutTimer = null;

    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();

    chatNotificationController.setChatScreenActive(false);
    if (_socketManager != null) {
      final orderId = widget.rideData?['orderId']?.toString();
      if (orderId != null) {
        try {
          _socketManager!.leaveChatRoom(orderId);
        } catch (e) {
          AppLogger.d("Error leaving chat room: $e");
        }
      }
    }

    super.dispose();
  }

  Future<void> _initializeChat() async {
    if (!_mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      AppLogger.d('💬 Initializing chat...');

      await _getchartidmethod();
      await Future.delayed(const Duration(milliseconds: 500));

      final chatId = chartidController.chatResponse.value?.data?.id;
      if (chatId != null) {
        _chatId = chatId;
        AppLogger.d("✅ Chat ID obtained: $_chatId");

        await _fetchChatHistory();

        try {
          _socketManager = Get.find<SocketManager>();
          AppLogger.d("✅ SocketManager found in GetX");
        } catch (e) {
          AppLogger.d("⚠️ SocketManager not found, creating new instance");
          _socketManager = SocketManager();
          Get.put(_socketManager!, permanent: true);
        }

        _setupSocketListeners();
        _joinChatRoom();
      } else {
        AppLogger.d("⚠️ No chat ID available");
        if (_mounted) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(
            const SnackBar(
              content: Text('Chat initialization failed. Please try again.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      AppLogger.d("❌ Error initializing chat: $e");
      if (_mounted) {
        ScaffoldMessenger.of(Get.context!).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (_mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _getchartidmethod() async {
    try {
      final orderId = widget.rideData?['orderId']?.toString();
      if (orderId != null) {
        AppLogger.d('💬 Getting chart ID for order: $orderId');
        await chartidController.getChatIdMethod(orderid: orderId);
      } else {
        throw Exception('No order ID in ride data');
      }
    } catch (e) {
      AppLogger.d('❌ Error in _getchartidmethod: $e');
      rethrow;
    }
  }

  Future<void> _fetchChatHistory() async {
    if (_chatId == null) {
      AppLogger.d('❌ No chat ID available for fetching history');
      return;
    }

    if (_isLoadingHistory) return;

    setState(() {
      _isLoadingHistory = true;
    });

    try {
      AppLogger.d('📡 Fetching chat history for chatId: $_chatId');

      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString("auth_token");

      if (token == null) {
        throw Exception('No authentication token found');
      }

      final url = '${ApiPath.baseUri}/chat/messages/$_chatId';
      final response = await DioClient.instance.get(url);
      final statusCode = response.statusCode ?? 500;

      if (statusCode == 200) {
        final Map<String, dynamic> responseData = response.data is String
            ? json.decode(response.data)
            : response.data;

        if (responseData['success'] == true) {
          final List<dynamic> messages = responseData['data'] ?? [];

          _messages.clear();

          for (var messageData in messages) {
            _addMessageFromApi(messageData);
          }

          _messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
          AppLogger.d('✅ Loaded ${_messages.length} messages from API');

          if (_mounted) {
            setState(() {});
            _scrollToBottom();
          }
        } else {
          throw Exception('API returned success: false');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.data}');
      }
    } catch (e) {
      AppLogger.d('❌ Error fetching chat history: $e');
    } finally {
      if (_mounted) {
        setState(() {
          _isLoadingHistory = false;
        });
      }
    }
  }

  void _addMessageFromApi(Map<String, dynamic> messageData) {
    try {
      final String messageId = messageData['_id']?.toString() ?? '';
      final String chatId = messageData['chatId']?.toString() ?? '';
      final String messageText = messageData['message']?.toString() ?? '';
      final String messageType =
          messageData['messageType']?.toString() ?? 'text';
      final String senderType = messageData['senderType']?.toString() ?? '';
      final String timestamp =
          messageData['createdAt']?.toString() ??
          DateTime.now().toIso8601String();
      final bool isRead = messageData['isRead'] ?? false;

      dynamic senderIdData = messageData['senderId'];
      String senderId = '';
      String senderName = '';

      if (senderIdData is Map<String, dynamic>) {
        senderId = senderIdData['_id']?.toString() ?? '';
        senderName =
            senderIdData['name']?.toString() ??
            (senderType == 'Driver' ? 'Driver' : 'Riderr');
      } else {
        senderId = senderIdData?.toString() ?? '';
        senderName = senderType == 'Driver' ? 'Driver' : 'Riderr';
      }

      final bool isRoleDriver = senderType.toLowerCase() == 'driver';
      final bool isSameDriverId = _driverId != null && senderId == _driverId;
      final bool isSameDriverName =
          senderName.isNotEmpty &&
          _driverName != null &&
          senderName == _driverName;

      final bool isSender = isRoleDriver || isSameDriverId || isSameDriverName;

      final message = ChatMessage(
        id: messageId,
        text: messageText,
        senderId: senderId,
        senderRole: senderType.toLowerCase(),
        receiverId: '',
        receiverRole: isSender ? 'rider' : 'driver',
        timestamp: timestamp,
        isRead: isRead,
        isSender: isSender,
        senderName: senderName,
        chatId: chatId,
        messageType: messageType,
      );

      if (_mounted) {
        setState(() {
          _messages.add(message);
        });
      }
    } catch (e) {
      AppLogger.d('❌ Error adding message from API: $e');
    }
  }

  void _setupSocketListeners() {
    if (_socketManager == null) return;

    _socketManager!.onConnectionStatusChange = (isConnected) {
      if (_mounted) {
        setState(() {
          _isConnected = isConnected;
          if (isConnected && _isSending) {
            _isSending = false;
          }
        });
      }
    };

    _socketManager!.onChatMessage = (data) {
      _handleIncomingMessage(data);
    };

    _socketManager!.onChatJoin = (data) {
      AppLogger.d("✅ Joined chat successfully: $data");
    };

    _socketManager!.onChatError = (data) {
      AppLogger.d("❌ Chat error: $data");
      if (_mounted) {
        setState(() {
          _isSending = false;
        });
        ScaffoldMessenger.of(Get.context!).showSnackBar(
          SnackBar(
            content: Text('Chat error: ${data.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    };

    _socketManager!.onChatMessageSent = (data) {
      AppLogger.d("✅ Message sent successfully via socket: $data");
      _sendTimeoutTimer?.cancel();
      _sendTimeoutTimer = null;

      if (_mounted) {
        setState(() {
          _isSending = false;
        });
      }
    };
  }

  void _joinChatRoom() {
    if (_socketManager == null) return;

    final orderId = widget.rideData?['orderId']?.toString();
    if (orderId != null) {
      AppLogger.d('💬 Joining chat room for order: $orderId');
      _socketManager!.joinChatRoom(orderId, userRole: 'driver');
    }
  }

  void _handleIncomingMessage(Map<String, dynamic> data) {
    if (!_mounted) return;

    try {
      final Map<String, dynamic>? messageData = data['message'];

      if (messageData == null) {
        final messageText =
            data['text']?.toString() ?? data['message']?.toString();
        if (messageText != null && messageText.isNotEmpty) {
          _addMessage(
            text: messageText,
            senderId: data['senderId']?.toString() ?? 'unknown',
            senderRole:
                data['senderRole']?.toString() ??
                data['senderType']?.toString() ??
                'rider',
            timestamp:
                data['timestamp']?.toString() ??
                DateTime.now().toIso8601String(),
            messageId: data['_id']?.toString() ?? UniqueKey().toString(),
          );
        }
        return;
      }

      dynamic senderIdData = messageData['senderId'];
      String senderId = '';
      String senderName = '';
      String senderType = messageData['senderType']?.toString() ?? '';

      if (senderIdData is Map<String, dynamic>) {
        senderId = senderIdData['_id']?.toString() ?? '';
        senderName = senderIdData['name']?.toString() ?? 'Riderr';
      } else {
        senderId = senderIdData?.toString() ?? '';
        senderName = senderType == 'Driver' ? 'Driver' : 'Riderr';
      }

      final messageText = messageData['message']?.toString() ?? '';

      if (messageText.isEmpty) return;

      _addMessage(
        text: messageText,
        senderId: senderId,
        senderRole: senderType.toLowerCase(),
        timestamp:
            messageData['createdAt']?.toString() ??
            DateTime.now().toIso8601String(),
        messageId: messageData['_id']?.toString() ?? UniqueKey().toString(),
        senderName: senderName,
      );
    } catch (e) {
      AppLogger.d("❌ Error handling incoming socket message: $e");
    }
  }

  void _addMessage({
    required String text,
    required String senderId,
    required String senderRole,
    required String timestamp,
    required String messageId,
    String? senderName,
    String? chatId,
    String messageType = 'text',
  }) {
    final bool isRoleDriver = senderRole.toLowerCase() == 'driver';
    final bool isSameDriverId = _driverId != null && senderId == _driverId;
    final bool isSameDriverName =
        senderName != null && _driverName != null && senderName == _driverName;

    final bool isSender = isRoleDriver || isSameDriverId || isSameDriverName;

    final String receiverId;
    if (isSender) {
      String? rId;
      if (widget.rideData?['riderId'] != null) {
        rId = widget.rideData?['riderId']?.toString();
      } else if (widget.rideData?['rider'] != null &&
          widget.rideData?['rider'] is Map) {
        rId =
            widget.rideData?['rider']?['id']?.toString() ??
            widget.rideData?['rider']?['_id']?.toString();
      } else if (widget.rideData?['userId'] != null) {
        if (widget.rideData?['userId'] is Map) {
          rId =
              widget.rideData?['userId']?['id']?.toString() ??
              widget.rideData?['userId']?['_id']?.toString();
        } else {
          rId = widget.rideData?['userId']?.toString();
        }
      }
      receiverId = rId ?? '';
    } else {
      receiverId = _driverId ?? '';
    }

    final String receiverRole = isSender ? 'rider' : 'driver';

    final bool messageExists = _messages.any((msg) => msg.id == messageId);
    if (messageExists) return;

    if (!messageId.startsWith('temp_') && isSender) {
      final int tempIndex = _messages.indexWhere((msg) {
        final bool isTemp = msg.id.startsWith('temp_');
        final bool isSameText = msg.text.trim() == text.trim();
        final bool isMe = msg.isSender;
        return isTemp && isSameText && isMe;
      });

      if (tempIndex != -1) {
        if (_mounted) {
          setState(() {
            _messages[tempIndex] = ChatMessage(
              id: messageId,
              text: text,
              senderId: senderId,
              senderRole: senderRole,
              receiverId: receiverId,
              receiverRole: receiverRole,
              timestamp: timestamp,
              isRead: false,
              isSender: isSender,
              senderName: senderName,
              chatId: chatId ?? _chatId,
              messageType: messageType,
            );
            _messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
          });
        }
        return;
      }
    }

    final message = ChatMessage(
      id: messageId,
      text: text,
      senderId: senderId,
      senderRole: senderRole,
      receiverId: receiverId,
      receiverRole: receiverRole,
      timestamp: timestamp,
      isRead: false,
      isSender: isSender,
      senderName: senderName,
      chatId: chatId ?? _chatId,
      messageType: messageType,
    );

    if (_mounted) {
      setState(() {
        _messages.add(message);
        _messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      });
    }

    _scrollToBottom();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients && _mounted) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients && _mounted) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  void _sendMessage() {
    if (_isSending) return;

    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    if (_socketManager == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Not connected to chat server'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final orderId = widget.rideData?['orderId']?.toString();
    String? riderId;

    if (widget.rideData?['riderId'] != null) {
      riderId = widget.rideData?['riderId']?.toString();
    } else if (widget.rideData?['rider'] != null &&
        widget.rideData?['rider'] is Map) {
      riderId =
          widget.rideData?['rider']?['id']?.toString() ??
          widget.rideData?['rider']?['_id']?.toString();
    } else if (widget.rideData?['userId'] != null) {
      if (widget.rideData?['userId'] is Map) {
        riderId =
            widget.rideData?['userId']?['id']?.toString() ??
            widget.rideData?['userId']?['_id']?.toString();
      } else {
        riderId = widget.rideData?['userId']?.toString();
      }
    }

    if (orderId != null && riderId != null && _driverId != null) {
      setState(() {
        _isSending = true;
      });

      final tempMessageId = 'temp_${DateTime.now().millisecondsSinceEpoch}';

      final success = _socketManager!.sendChatMessage(
        orderId,
        text,
        receiverId: riderId,
        chatId: _chatId,
      );

      _isSending = false;
      if (!success) {
        if (_mounted) {
          setState(() {
            _messages.removeWhere((msg) => msg.id == tempMessageId);
            _isSending = false;
          });
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to send message'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      _messageController.clear();
      _scrollToBottom();

      _sendTimeoutTimer?.cancel();
      _sendTimeoutTimer = Timer(const Duration(seconds: 10), () {
        if (_mounted && _isSending) {
          setState(() {
            _isSending = false;
          });

          final tempIndex = _messages.indexWhere(
            (msg) => msg.id == tempMessageId,
          );
          if (tempIndex != -1 && _mounted) {
            setState(() {
              _messages[tempIndex] = ChatMessage(
                id: tempMessageId,
                text: text,
                senderId: _driverId!,
                senderRole: 'driver',
                receiverId: riderId.toString(),
                receiverRole: 'rider',
                timestamp: DateTime.now().toIso8601String(),
                isRead: false,
                isSender: true,
                senderName: _driverName,
                chatId: _chatId,
                messageType: 'text',
              );
            });
          }

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Message may not have been delivered'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      });
    } else {
      if (_mounted) {
        setState(() {
          _isSending = false;
        });
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot send message: Missing ride information'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _formatTime(String timestamp) {
    try {
      final date = DateTime.parse(timestamp).toLocal();
      return DateFormat('h:mm a').format(date);
    } catch (e) {
      return '';
    }
  }

  String _formatDate(String timestamp) {
    try {
      final date = DateTime.parse(timestamp).toLocal();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final dateOnly = DateTime(date.year, date.month, date.day);

      if (dateOnly == today) return 'Today';
      if (dateOnly == yesterday) return 'Yesterday';
      return DateFormat('d MMM yyyy').format(date);
    } catch (e) {
      return '';
    }
  }

  Widget _buildProfileImage(double w) {
    final String imagePath = widget.profileImage?.toString() ?? '';

    return Container(
      width: w * 0.1,
      height: w * 0.1,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey.shade200,
      ),
      child: ClipOval(
        child: CustomNetworkImage(
          imageUrl: imagePath.isNotEmpty
              ? ApiPath.imagebaseUrl + imagePath
              : "",
          width: w * 0.1,
          height: w * 0.1,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        elevation: 1,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Padding(
          padding: EdgeInsets.symmetric(horizontal: w * 0.02),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Icon(
                  Icons.arrow_back,
                  color: Colors.black,
                  size: w * 0.06,
                ),
              ),
              SizedBox(width: w * 0.03),
              _buildProfileImage(w),
              SizedBox(width: w * 0.03),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppFonts.textPoppins(
                    context,
                    "${widget.driverName}",
                    w * 0.04,
                    FontWeight.w600,
                    Colors.black,
                    TextAlign.start,
                    TextOverflow.ellipsis,
                  ),
                  AppFonts.textPoppins(
                    context,
                    _isConnected ? 'Online' : 'Online',
                    w * 0.03,
                    FontWeight.w400,
                    _isConnected ? Colors.green : Colors.grey,
                    TextAlign.start,
                    TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          if (_isLoadingHistory)
            Padding(
              padding: EdgeInsets.only(right: w * 0.04),
              child: const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'No messages yet',
                          style: TextStyle(
                            fontSize: w * 0.045,
                            color: Colors.grey[400],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: w * 0.02),
                        Text(
                          'Start a conversation',
                          style: TextStyle(
                            fontSize: w * 0.035,
                            color: Colors.grey[400],
                          ),
                        ),
                      ],
                    ),
                  )
                : _buildChatList(w),
          ),
          _buildInputBar(w),
        ],
      ),
    );
  }

  Widget _buildChatList(double w) {
    List<Widget> listItems = [];
    String? lastDate;

    for (var msg in _messages) {
      final msgDate = _formatDate(msg.timestamp);

      if (msgDate != lastDate) {
        listItems.add(_buildDateSeparator(msgDate, w));
        lastDate = msgDate;
      }
      listItems.add(_buildMessageBubble(msg, w));
    }

    return ListView(
      controller: _scrollController,
      padding: EdgeInsets.symmetric(horizontal: w * 0.04, vertical: w * 0.02),
      children: listItems,
    );
  }

  Widget _buildDateSeparator(String date, double w) {
    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(vertical: w * 0.04),
        padding: EdgeInsets.symmetric(horizontal: w * 0.04, vertical: w * 0.01),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F0F0),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          date,
          style: TextStyle(fontSize: w * 0.03, color: Colors.grey[600]),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg, double w) {
    final bool isMe = msg.isSender;
    final senderName = msg.senderName ?? (isMe ? 'You' : 'Riderr');

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(bottom: w * 0.04),
        constraints: BoxConstraints(maxWidth: w * 0.75),
        child: Column(
          crossAxisAlignment: isMe
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            if (!isMe && senderName.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(left: w * 0.02, bottom: w * 0.01),
                child: Text(
                  senderName,
                  style: TextStyle(
                    fontSize: w * 0.03,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            Container(
              padding: EdgeInsets.all(w * 0.03),
              decoration: BoxDecoration(
                color: isMe ? const Color(0xFFC6EFC8) : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(isMe ? 15 : 5),
                  topRight: Radius.circular(isMe ? 5 : 15),
                  bottomLeft: const Radius.circular(15),
                  bottomRight: const Radius.circular(15),
                ),
                boxShadow: isMe
                    ? []
                    : [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 1,
                          offset: const Offset(0, 1),
                        ),
                      ],
              ),
              child: Text(
                msg.text,
                style: TextStyle(
                  fontSize: w * 0.038,
                  color: Colors.black,
                  height: 1.2,
                ),
              ),
            ),
            SizedBox(height: w * 0.01),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatTime(msg.timestamp),
                  style: TextStyle(
                    fontSize: w * 0.028,
                    color: Colors.grey[600],
                  ),
                ),
                if (isMe) ...[
                  SizedBox(width: w * 0.01),
                  Icon(
                    msg.isRead ? Icons.done_all : Icons.done,
                    size: w * 0.035,
                    color: msg.isRead ? Colors.blue : Colors.grey,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar(double w) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: w * 0.04, vertical: w * 0.02),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: _isSending ? Colors.grey.shade100 : Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: TextField(
                  controller: _messageController,
                  focusNode: _focusNode,
                  decoration: InputDecoration(
                    hintText: _isSending ? "Sending..." : "Type a message...",
                    hintStyle: TextStyle(
                      color: _isSending ? Colors.grey.shade400 : Colors.grey,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    suffixIcon: _isSending
                        ? Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.grey.shade400,
                                ),
                              ),
                            ),
                          )
                        : null,
                  ),
                  minLines: 1,
                  maxLines: 4,
                  onSubmitted: (_) => _sendMessage(),
                  enabled: !_isSending,
                ),
              ),
            ),
            SizedBox(width: w * 0.02),
            GestureDetector(
              onTap: _isSending ? null : _sendMessage,
              child: Container(
                width: w * 0.12,
                height: w * 0.12,
                decoration: BoxDecoration(
                  color: _isSending
                      ? Colors.grey.shade300
                      : const Color(0xFF007AFF),
                  shape: BoxShape.circle,
                ),
                child: _isSending
                    ? Center(
                        child: SizedBox(
                          width: w * 0.04,
                          height: w * 0.04,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                      )
                    : Icon(Icons.send, color: Colors.white, size: w * 0.05),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChatMessage {
  final String id;
  final String text;
  final String senderId;
  final String senderRole;
  final String receiverId;
  final String receiverRole;
  final String timestamp;
  final bool isRead;
  final bool isSender;
  final String? senderName;
  final String? chatId;
  final String messageType;

  ChatMessage({
    required this.id,
    required this.text,
    required this.senderId,
    required this.senderRole,
    required this.receiverId,
    required this.receiverRole,
    required this.timestamp,
    required this.isRead,
    required this.isSender,
    this.senderName,
    this.chatId,
    this.messageType = 'text',
  });
}

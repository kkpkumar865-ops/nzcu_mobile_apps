import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nzcu_user/models/chat_message_model.dart';
import 'package:nzcu_user/socket/socket_controller/socket_controller.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';
import 'package:nzcu_user/utils/custom_images.dart';

class ChatScreen extends StatefulWidget {
  final String orderId;
  final String driverId;
  final String driverName;
  final String? driverImage;

  const ChatScreen({
    super.key,
    required this.orderId,
    required this.driverId,
    required this.driverName,
    this.driverImage,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final UserSocketController _socketController =
      Get.find<UserSocketController>();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        Future.delayed(const Duration(milliseconds: 300), () {
          _scrollToBottom();
        });
      }
    });

    // Initialize chat (Fetch ID -> Join Room -> Fetch History)
    _socketController.joinChat(
      rideId: widget.orderId,
      receiverId: widget.driverId,
      receiverRole: 'Driver',
    );

    // Mark chat as open & clear unread count
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _socketController.isChatScreenOpen.value = true;
      _socketController.markChatAsRead();
    });

    // Auto-scroll when messages change
    ever(_socketController.messages, (_) => _scrollToBottom());
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    // Mark chat as closed so incoming messages increment unread count
    _socketController.isChatScreenOpen.value = false;
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    _socketController.sendChatMessage(
      orderId: widget.orderId,
      message: text,
      receiverId: widget.driverId,
    );

    _messageController.clear();
    _scrollToBottom();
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

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA), // Match RN styles.root
      appBar: AppBar(
        elevation: 1,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Padding(
          padding: EdgeInsets.symmetric(horizontal: w * 0.02),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => CustomNavigator.pop(context),
                child: Icon(
                  Icons.arrow_back,
                  color: Colors.black,
                  size: w * 0.06,
                ),
              ),
              SizedBox(width: w * 0.03),
              CircleAvatar(
                radius: w * 0.05,
                backgroundColor: Colors.grey.shade200,
                backgroundImage:
                    (widget.driverImage != null &&
                        widget.driverImage!.isNotEmpty)
                    ? NetworkImage(
                        CustomImages.getFullImageUrl(widget.driverImage!),
                      )
                    : null,
                child:
                    (widget.driverImage == null || widget.driverImage!.isEmpty)
                    ? Icon(Icons.person, color: Colors.grey, size: w * 0.06)
                    : null,
              ),
              SizedBox(width: w * 0.03),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppFonts.textPoppins(
                    context,
                    widget.driverName,
                    w * 0.04,
                    FontWeight.w600,
                    Colors.black,
                    TextAlign.start,
                    TextOverflow.ellipsis,
                  ),
                  Obx(
                    () => AppFonts.textPoppins(
                      context,
                      _socketController.isConnected.value
                          ? 'Online'
                          : 'Offline',
                      w * 0.03,
                      FontWeight.w400,
                      _socketController.isConnected.value
                          ? Colors.green
                          : Colors.grey,
                      TextAlign.start,
                      TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          // Chat Area
          Expanded(
            child: Obx(() {
              if (_socketController.isLoadingChat.value) {
                return const Center(child: CircularProgressIndicator());
              }

              // Group Messages Logic (Simulating RN useEffect logic)
              final messages = _socketController.messages;
              if (messages.isEmpty) {
                return Center(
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
                );
              }

              // Convert simple list to grouped list item structure for rendering
              List<Widget> listItems = [];
              String? lastDate;

              for (var msg in messages) {
                final msgDate = _formatDate(msg.timestamp);

                if (msgDate != lastDate) {
                  listItems.add(_buildDateSeparator(msgDate, w));
                  lastDate = msgDate;
                }
                listItems.add(_buildMessageBubble(msg, w));
              }

              return ListView(
                controller: _scrollController,
                padding: EdgeInsets.symmetric(
                  horizontal: w * 0.04,
                  vertical: w * 0.02,
                ),
                children: listItems,
              );
            }),
          ),

          // Input Bar
          _buildInputBar(w),
        ],
      ),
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

  Widget _buildMessageBubble(dynamic msg, double w) {
    // msg is ChatMessage model
    final bool isMe = msg.isSender;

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
            Container(
              padding: EdgeInsets.all(w * 0.03),
              decoration: BoxDecoration(
                color: isMe
                    ? const Color(0xFFC6EFC8)
                    : Colors.white, // Match RN colors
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
                  _buildStatusTick(msg, w),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Tick icon based on message delivery status.
  Widget _buildStatusTick(dynamic msg, double w) {
    final MessageStatus status = msg.status;
    switch (status) {
      case MessageStatus.read:
        return Icon(Icons.done_all, size: w * 0.035, color: Colors.blue);
      case MessageStatus.delivered:
        return Icon(Icons.done_all, size: w * 0.035, color: Colors.grey);
      case MessageStatus.sent:
        return Icon(Icons.done, size: w * 0.035, color: Colors.grey);
    }
  }

  Widget _buildInputBar(double w) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: w * 0.04, vertical: w * 0.02),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: SafeArea(
        // Handle bottom notch
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: TextField(
                  controller: _messageController,
                  focusNode: _focusNode,
                  decoration: const InputDecoration(
                    hintText: "Type a message...",
                    hintStyle: TextStyle(color: Colors.grey),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                  minLines: 1,
                  maxLines: 4,
                ),
              ),
            ),
            SizedBox(width: w * 0.02),
            GestureDetector(
              onTap: _sendMessage,
              child: Container(
                width: w * 0.12,
                height: w * 0.12,
                decoration: const BoxDecoration(
                  color: Color(0xFF007AFF),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.send, color: Colors.white, size: w * 0.05),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

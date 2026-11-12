import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nzcu_driver/controllers/support_controllers/support_controller.dart';
import 'package:nzcu_driver/modals/support_modals/support_ticket_model.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/widgets/custom_text.dart';
import 'package:nzcu_driver/views/support_screens/ticket_rating_popup.dart';

class TicketChatScreen extends StatefulWidget {
  final SupportTicketModel ticket;

  const TicketChatScreen({super.key, required this.ticket});

  @override
  State<TicketChatScreen> createState() => _TicketChatScreenState();
}

class _TicketChatScreenState extends State<TicketChatScreen> {
  late final SupportController supportController;

  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  Worker? _messageWorker;
  Worker? _ticketWorker;

  bool _isTyping = false;
  bool _ratingDialogShown = false;

  @override
  void initState() {
    super.initState();

    supportController = Get.find<SupportController>();

    _messageWorker = ever(
      supportController.activeMessages,
      (_) => _scrollToBottom(),
    );

    _ticketWorker = ever(
      supportController.activeTicket,
      (_) => _checkResolutionStatus(),
    );

    _msgController.addListener(_handleTyping);

    supportController.openTicketChat(widget.ticket);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _checkResolutionStatus();
      }
    });
  }

  void _handleTyping() {
    final currentlyTyping = _msgController.text.trim().isNotEmpty;

    if (_isTyping == currentlyTyping) return;

    _isTyping = currentlyTyping;
    supportController.setTyping(_isTyping);
  }

  void _checkResolutionStatus() {
    if (!mounted || _ratingDialogShown) return;

    final status =
        (supportController.activeTicket.value?.status ??
                widget.ticket.status ??
                '')
            .toLowerCase()
            .trim();

    if (status != 'resolved' && status != 'closed') return;

    final ticketId = widget.ticket.id;

    if (ticketId == null || ticketId.isEmpty) {
      return;
    }

    _ratingDialogShown = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => TicketRatingPopup(ticketId: ticketId),
      );
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _messageWorker?.dispose();
    _ticketWorker?.dispose();

    _msgController.removeListener(_handleTyping);

    if (_isTyping) {
      supportController.setTyping(false);
    }

    supportController.closeTicketChat();

    _msgController.dispose();
    _scrollController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: ColorsList.scaffoldColor,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              text: widget.ticket.subject ?? 'Support Chat',
              textFontSize: width * 0.045,
              textFontWeight: FontWeight.w600,
            ),
            Obx(() {
              final status =
                  supportController.activeTicket.value?.status ??
                  widget.ticket.status ??
                  'open';

              return CustomText(
                text: 'Status: ${_formatStatus(status)}',
                textFontSize: width * 0.03,
                textColor: _getStatusColor(status),
              );
            }),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (supportController.isLoadingMessages.value &&
                  supportController.activeMessages.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (supportController.activeMessages.isEmpty) {
                return Center(
                  child: CustomText(
                    text: 'No messages yet. Say hi!',
                    textFontSize: width * 0.04,
                    textColor: Colors.grey,
                  ),
                );
              }

              return ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.all(width * 0.04),
                itemCount: supportController.activeMessages.length,
                itemBuilder: (context, index) {
                  final message = supportController.activeMessages[index];

                  final isSystem =
                      message.isSystem == true ||
                      message.messageType == 'system' ||
                      message.senderType == 'system';

                  final isMe = message.senderType == 'user';

                  if (isSystem) {
                    return _buildSystemMessage(message.message ?? '', width);
                  }

                  return _buildChatMessage(
                    message: message.message ?? '',
                    isMe: isMe,
                    width: width,
                  );
                },
              );
            }),
          ),
          _buildMessageInput(width),
        ],
      ),
    );
  }

  Widget _buildSystemMessage(String message, double width) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: width * 0.03),
      child: Center(
        child: Container(
          constraints: BoxConstraints(maxWidth: width * 0.75),
          padding: EdgeInsets.symmetric(
            horizontal: width * 0.04,
            vertical: width * 0.022,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFF3CD), Color(0xFFFFE69C)],
            ),
            borderRadius: BorderRadius.circular(50),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFCA28).withValues(alpha: 0.35),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                size: 13,
                color: Color(0xFF7B5800),
              ),
              SizedBox(width: width * 0.015),
              Flexible(
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: width * 0.029,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                    color: const Color(0xFF7B5800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChatMessage({
    required String message,
    required bool isMe,
    required double width,
  }) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(bottom: width * 0.03),
        padding: EdgeInsets.all(width * 0.035),
        constraints: BoxConstraints(maxWidth: width * 0.75),
        decoration: BoxDecoration(
          color: isMe ? ColorsList.mainButtonColor : Colors.white,
          borderRadius: BorderRadius.circular(12).copyWith(
            bottomRight: isMe
                ? const Radius.circular(0)
                : const Radius.circular(12),
            bottomLeft: !isMe
                ? const Radius.circular(0)
                : const Radius.circular(12),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: CustomText(
          text: message,
          textFontSize: width * 0.038,
          textColor: isMe ? Colors.white : Colors.black87,
        ),
      ),
    );
  }

  Widget _buildMessageInput(double width) {
    return Obx(() {
      final status =
          supportController.activeTicket.value?.status ??
          widget.ticket.status ??
          'open';

      final normalizedStatus = status.toLowerCase().trim();
      final isClosed =
          normalizedStatus == 'closed' || normalizedStatus == 'resolved';

      if (isClosed) {
        return Container(
          padding: EdgeInsets.all(width * 0.04),
          color: Colors.white,
          child: Center(
            child: CustomText(
              text: 'This ticket is closed. You can no longer send messages.',
              textFontSize: width * 0.035,
              textColor: Colors.grey,
            ),
          ),
        );
      }

      final isSending = supportController.isSendingMessage.value;

      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: width * 0.02,
          vertical: width * 0.02,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: const Offset(0, -1),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _msgController,
                  enabled: !isSending,
                  decoration: InputDecoration(
                    hintText: 'Type a message...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: width * 0.04,
                      vertical: width * 0.03,
                    ),
                  ),
                  maxLines: 3,
                  minLines: 1,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
              SizedBox(width: width * 0.02),
              GestureDetector(
                onTap: isSending ? null : _sendMessage,
                child: CircleAvatar(
                  radius: width * 0.06,
                  backgroundColor: ColorsList.mainButtonColor,
                  child: isSending
                      ? SizedBox(
                          width: width * 0.05,
                          height: width * 0.05,
                          child: const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Icon(
                          Icons.send,
                          color: Colors.white,
                          size: width * 0.05,
                        ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  void _sendMessage() {
    final text = _msgController.text.trim();

    if (text.isEmpty || supportController.isSendingMessage.value) {
      return;
    }

    supportController.sendMessage(text);
    _msgController.clear();
  }

  String _formatStatus(String status) {
    return status.replaceAll('_', ' ').replaceAll('-', ' ').toUpperCase();
  }

  Color _getStatusColor(String status) {
    final normalizedStatus = status
        .toLowerCase()
        .replaceAll('_', '')
        .replaceAll('-', '')
        .replaceAll(' ', '');

    switch (normalizedStatus) {
      case 'open':
        return Colors.green;

      case 'assigned':
      case 'inprogress':
        return Colors.blue;

      case 'waitingonuser':
        return Colors.orange;

      case 'resolved':
      case 'closed':
        return Colors.grey;

      default:
        return Colors.black;
    }
  }
}

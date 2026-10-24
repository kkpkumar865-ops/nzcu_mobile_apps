/// Message delivery status for tick display.
enum MessageStatus { sent, delivered, read }

class ChatMessage {
  final String text;
  final String senderId;
  final String receiverId;
  final String timestamp;
  final bool isSender;
  final MessageStatus status;

  ChatMessage({
    required this.text,
    required this.senderId,
    required this.receiverId,
    required this.timestamp,
    required this.isSender,
    this.status = MessageStatus.sent,
  });

  factory ChatMessage.fromJson(
    Map<String, dynamic> json,
    String currentUserId,
  ) {
    final sId = (json['senderId'] is Map)
        ? (json['senderId']['_id'] ?? json['senderId']['id'] ?? '')
        : (json['senderId'] ?? '');

    final rId = (json['receiverId'] is Map)
        ? (json['receiverId']['_id'] ?? json['receiverId']['id'] ?? '')
        : (json['receiverId'] ?? '');

    final isOwn = sId == currentUserId;

    // Parse status from API if available; default: read for history,
    // sent for own messages added optimistically.
    MessageStatus parsedStatus;
    final rawStatus = json['status']?.toString().toLowerCase();
    if (rawStatus == 'read') {
      parsedStatus = MessageStatus.read;
    } else if (rawStatus == 'delivered') {
      parsedStatus = MessageStatus.delivered;
    } else if (rawStatus == 'sent') {
      parsedStatus = MessageStatus.sent;
    } else {
      // History messages from API are assumed delivered/read already.
      parsedStatus = isOwn ? MessageStatus.delivered : MessageStatus.read;
    }

    return ChatMessage(
      text: json['message'] ?? '',
      senderId: sId,
      receiverId: rId,
      timestamp: json['timestamp'] ?? DateTime.now().toIso8601String(),
      isSender: isOwn,
      status: parsedStatus,
    );
  }

  /// Create a copy with updated status.
  ChatMessage copyWith({MessageStatus? status}) {
    return ChatMessage(
      text: text,
      senderId: senderId,
      receiverId: receiverId,
      timestamp: timestamp,
      isSender: isSender,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': text,
      'senderId': senderId,
      'receiverId': receiverId,
      'timestamp': timestamp,
    };
  }
}

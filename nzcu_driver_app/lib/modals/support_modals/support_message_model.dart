class SupportMessageModel {
  final String? id;
  final String? ticketId;
  final String? senderId;
  final String? senderModel;
  final String? senderType;
  final String? message;
  final String? messageType;
  final String? createdAt;
  final bool? isSystem;

  const SupportMessageModel({
    this.id,
    this.ticketId,
    this.senderId,
    this.senderModel,
    this.senderType,
    this.message,
    this.messageType,
    this.createdAt,
    this.isSystem = false,
  });

  factory SupportMessageModel.fromJson(Map<String, dynamic> json) {
    return SupportMessageModel(
      id: _parseId(json['_id'] ?? json['id']),
      ticketId: _parseId(json['ticketId']),
      senderId: _parseId(json['senderId']),
      senderModel: json['senderModel']?.toString(),
      senderType: json['senderType']?.toString(),
      message: json['message']?.toString(),
      messageType: json['messageType']?.toString(),
      createdAt: json['createdAt']?.toString(),
      isSystem: _parseBool(json['isSystem']),
    );
  }

  static String? _parseId(dynamic value) {
    if (value == null) return null;

    if (value is Map) {
      return (value['_id'] ?? value['id'])?.toString();
    }

    return value.toString();
  }

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    return false;
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      if (ticketId != null) 'ticketId': ticketId,
      if (senderId != null) 'senderId': senderId,
      if (senderModel != null) 'senderModel': senderModel,
      if (senderType != null) 'senderType': senderType,
      if (message != null) 'message': message,
      if (messageType != null) 'messageType': messageType,
      if (createdAt != null) 'createdAt': createdAt,
      'isSystem': isSystem ?? false,
    };
  }
}

class SupportMessageListResponse {
  final bool? success;
  final List<SupportMessageModel>? messages;

  const SupportMessageListResponse({this.success, this.messages});

  factory SupportMessageListResponse.fromJson(Map<String, dynamic> json) {
    final rawMessages = json['messages'];

    return SupportMessageListResponse(
      success: json['success'] as bool?,
      messages: rawMessages is List
          ? rawMessages
                .whereType<Map>()
                .map(
                  (item) => SupportMessageModel.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
          : null,
    );
  }
}

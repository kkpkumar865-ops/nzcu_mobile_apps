class SupportTicketModel {
  final String? id;
  final String? ticketNumber;
  final String? userId;
  final String? userModel;
  final String? category;
  final String? subject;
  final String? priority;
  final String? status;
  final String? relatedOrderId;
  final String? createdAt;
  final String? updatedAt;

  const SupportTicketModel({
    this.id,
    this.ticketNumber,
    this.userId,
    this.userModel,
    this.category,
    this.subject,
    this.priority,
    this.status,
    this.relatedOrderId,
    this.createdAt,
    this.updatedAt,
  });

  factory SupportTicketModel.fromJson(Map<String, dynamic> json) {
    return SupportTicketModel(
      id: _parseId(json['_id'] ?? json['id']),
      ticketNumber: json['ticketNumber']?.toString(),
      userId: _parseId(json['userId']),
      userModel: json['userModel']?.toString(),
      category: json['category']?.toString(),
      subject: json['subject']?.toString(),
      priority: json['priority']?.toString(),
      status: json['status']?.toString(),
      relatedOrderId: _parseId(json['relatedOrderId']),
      createdAt: json['createdAt']?.toString(),
      updatedAt: json['updatedAt']?.toString(),
    );
  }

  static String? _parseId(dynamic value) {
    if (value == null) return null;

    if (value is Map) {
      return (value['_id'] ?? value['id'])?.toString();
    }

    return value.toString();
  }

  SupportTicketModel copyWith({String? status, String? updatedAt}) {
    return SupportTicketModel(
      id: id,
      ticketNumber: ticketNumber,
      userId: userId,
      userModel: userModel,
      category: category,
      subject: subject,
      priority: priority,
      status: status ?? this.status,
      relatedOrderId: relatedOrderId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      if (ticketNumber != null) 'ticketNumber': ticketNumber,
      if (userId != null) 'userId': userId,
      if (userModel != null) 'userModel': userModel,
      if (category != null) 'category': category,
      if (subject != null) 'subject': subject,
      if (priority != null) 'priority': priority,
      if (status != null) 'status': status,
      if (relatedOrderId != null) 'relatedOrderId': relatedOrderId,
      if (createdAt != null) 'createdAt': createdAt,
      if (updatedAt != null) 'updatedAt': updatedAt,
    };
  }
}

class SupportTicketResponse {
  final bool? success;
  final String? message;
  final SupportTicketModel? data;
  final bool? isNew;

  const SupportTicketResponse({
    this.success,
    this.message,
    this.data,
    this.isNew,
  });

  factory SupportTicketResponse.fromJson(Map<String, dynamic> json) {
    return SupportTicketResponse(
      success: json['success'] as bool?,
      message: json['message']?.toString(),
      data: json['data'] is Map
          ? SupportTicketModel.fromJson(Map<String, dynamic>.from(json['data']))
          : null,
      isNew: json['isNew'] as bool?,
    );
  }
}

class SupportTicketListResponse {
  final bool? success;
  final List<SupportTicketModel>? tickets;

  const SupportTicketListResponse({this.success, this.tickets});

  factory SupportTicketListResponse.fromJson(Map<String, dynamic> json) {
    final rawTickets = json['tickets'];

    return SupportTicketListResponse(
      success: json['success'] as bool?,
      tickets: rawTickets is List
          ? rawTickets
                .whereType<Map>()
                .map(
                  (item) => SupportTicketModel.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
          : null,
    );
  }
}

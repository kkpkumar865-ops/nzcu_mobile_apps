class UserNotificationModel {
  final String? sId;
  final String? title;
  final String? body;
  final Map<String, dynamic>? dataPayload;
  final String? createdAt;
  final bool? seen;
  final String? topic;
  final String? userModel;

  const UserNotificationModel({
    this.sId,
    this.title,
    this.body,
    this.dataPayload,
    this.createdAt,
    this.seen,
    this.topic,
    this.userModel,
  });

  factory UserNotificationModel.fromJson(Map<String, dynamic> json) {
    return UserNotificationModel(
      sId: json['_id']?.toString(),
      title: json['title']?.toString(),
      body: json['body']?.toString(),
      dataPayload: json['data'] as Map<String, dynamic>?,
      createdAt: json['createdAt']?.toString(),
      seen: json['seen'] as bool?,
      topic: json['topic']?.toString(),
      userModel: json['userModel']?.toString(),
    );
  }

  UserNotificationModel copyWith({
    String? sId,
    String? title,
    String? body,
    Map<String, dynamic>? dataPayload,
    String? createdAt,
    bool? seen,
    String? topic,
    String? userModel,
  }) {
    return UserNotificationModel(
      sId: sId ?? this.sId,
      title: title ?? this.title,
      body: body ?? this.body,
      dataPayload: dataPayload ?? this.dataPayload,
      createdAt: createdAt ?? this.createdAt,
      seen: seen ?? this.seen,
      topic: topic ?? this.topic,
      userModel: userModel ?? this.userModel,
    );
  }
}

/// Pagination metadata for user notifications.
class NotificationPaginationModel {
  final int page;
  final int limit;
  final int total;
  final int pages;

  const NotificationPaginationModel({
    this.page = 1,
    this.limit = 10,
    this.total = 0,
    this.pages = 1,
  });

  factory NotificationPaginationModel.fromJson(Map<String, dynamic> json) {
    return NotificationPaginationModel(
      page: int.tryParse(json['page']?.toString() ?? '1') ?? 1,
      limit: json['limit'] ?? 10,
      total: json['total'] ?? 0,
      pages: json['pages'] ?? 1,
    );
  }

  bool get hasNextPage => page < pages;
}

/// Wrapper for the GET /userNotifications API response.
class UserNotificationResponseModel {
  final bool? success;
  final List<UserNotificationModel> data;
  final NotificationPaginationModel? pagination;

  const UserNotificationResponseModel({
    this.success,
    this.data = const [],
    this.pagination,
  });

  factory UserNotificationResponseModel.fromJson(Map<String, dynamic> json) {
    final List<UserNotificationModel> notifications = [];
    if (json['data'] != null && json['data'] is List) {
      for (final item in json['data'] as List) {
        if (item is Map<String, dynamic>) {
          notifications.add(UserNotificationModel.fromJson(item));
        }
      }
    }
    return UserNotificationResponseModel(
      success: json['success'] as bool?,
      data: notifications,
      pagination: json['pagination'] != null
          ? NotificationPaginationModel.fromJson(json['pagination'])
          : null,
    );
  }
}

class NotificationResponse {
  bool? success;
  String? message;
  List<NotificationItem>? data;

  NotificationResponse({this.success, this.message, this.data});

  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];

    return NotificationResponse(
      success: _notificationParseBool(json['success']),
      message: _notificationParseString(json['message']),
      data: rawData is List
          ? rawData
                .whereType<Map>()
                .map(
                  (item) => NotificationItem.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data?.map((item) => item.toJson()).toList(),
    };
  }
}

class NotificationItem {
  String? id;
  String? title;
  String? body;
  User? userModel;
  bool? seen;
  String? topic;
  String? createdAt;
  String? updatedAt;
  int? v;
  dynamic data;

  NotificationItem({
    this.id,
    this.title,
    this.body,
    this.userModel,
    this.seen,
    this.topic,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.data,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    final rawUser = json['userModel'];

    return NotificationItem(
      id: _notificationParseString(json['_id']),
      title: _notificationParseString(json['title']),
      body: _notificationParseString(json['body']),
      userModel: rawUser is Map
          ? User.fromJson(Map<String, dynamic>.from(rawUser))
          : null,
      seen: _notificationParseBool(json['seen']),
      topic: _notificationParseString(json['topic']),
      createdAt: _notificationParseString(json['createdAt']),
      updatedAt: _notificationParseString(json['updatedAt']),
      v: _notificationParseInt(json['__v']),
      data: json['data'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'body': body,
      'userModel': userModel?.toJson(),
      'seen': seen,
      'topic': topic,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      '__v': v,
      'data': data,
    };
  }
}

class User {
  String? id;
  String? name;
  String? phone;

  User({this.id, this.name, this.phone});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: _notificationParseString(json['_id']),
      name: _notificationParseString(json['name']),
      phone: _notificationParseString(json['phone']),
    );
  }

  Map<String, dynamic> toJson() {
    return {'_id': id, 'name': name, 'phone': phone};
  }
}

// Safe parsing helpers

String? _notificationParseString(dynamic value) {
  if (value == null) return null;
  return value.toString();
}

int? _notificationParseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();

  if (value is String) {
    return int.tryParse(value) ?? double.tryParse(value)?.toInt();
  }

  return null;
}

bool? _notificationParseBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;

  if (value is String) {
    switch (value.toLowerCase().trim()) {
      case 'true':
      case '1':
        return true;
      case 'false':
      case '0':
        return false;
    }
  }

  return null;
}

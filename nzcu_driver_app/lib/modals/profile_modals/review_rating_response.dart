class ReviewRatingResponse {
  bool? success;
  String? message;
  List<ReviewRating>? data;

  ReviewRatingResponse({this.success, this.message, this.data});

  factory ReviewRatingResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];

    return ReviewRatingResponse(
      success: _reviewParseBool(json['success']),
      message: _reviewParseString(json['message']),
      data: rawData is List
          ? rawData
                .whereType<Map>()
                .map(
                  (item) =>
                      ReviewRating.fromJson(Map<String, dynamic>.from(item)),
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

class ReviewRating {
  String? id;
  String? orderId;
  User? user;
  String? driverId;
  String? experienceType;
  String? experienceDescription;
  int? rating;

  ReviewRating({
    this.id,
    this.orderId,
    this.user,
    this.driverId,
    this.experienceType,
    this.experienceDescription,
    this.rating,
  });

  factory ReviewRating.fromJson(Map<String, dynamic> json) {
    final rawUser = json['userId'];

    return ReviewRating(
      id: _reviewParseString(json['_id']),
      orderId: _reviewParseString(json['orderId']),
      user: rawUser is Map
          ? User.fromJson(Map<String, dynamic>.from(rawUser))
          : null,
      driverId: _reviewParseString(json['driverId']),
      experienceType: _reviewParseString(json['expreienceType']),
      experienceDescription: _reviewParseString(json['exprerienceDescription']),
      rating: _reviewParseInt(json['rating']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'orderId': orderId,
      'userId': user?.toJson(),
      'driverId': driverId,
      'expreienceType': experienceType,
      'exprerienceDescription': experienceDescription,
      'rating': rating,
    };
  }
}

class User {
  String? id;
  String? name;
  String? phone;
  String? image;

  User({this.id, this.name, this.phone, this.image});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: _reviewParseString(json['_id']),
      name: _reviewParseString(json['name']),
      phone: _reviewParseString(json['phone']),
      image: _reviewParseString(json['image']),
    );
  }

  Map<String, dynamic> toJson() {
    return {'_id': id, 'name': name, 'phone': phone, 'image': image};
  }
}

// Safe parsing helpers

String? _reviewParseString(dynamic value) {
  if (value == null) return null;
  return value.toString();
}

int? _reviewParseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();

  if (value is String) {
    return int.tryParse(value) ?? double.tryParse(value)?.toInt();
  }

  return null;
}

bool? _reviewParseBool(dynamic value) {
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

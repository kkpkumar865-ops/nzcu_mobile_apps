class Getpromocodedata {
  bool? success;
  List<Datum>? data;
  String? message;

  Getpromocodedata({this.success, this.data, this.message});

  factory Getpromocodedata.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];

    return Getpromocodedata(
      success: _promoParseBool(json['success']),
      data: rawData is List
          ? rawData
                .whereType<Map>()
                .map((item) => Datum.fromJson(Map<String, dynamic>.from(item)))
                .toList()
          : null,
      message: _promoParseString(json['message']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'data': data?.map((item) => item.toJson()).toList(),
      'message': message,
    };
  }
}

class Datum {
  String? id;
  String? code;
  String? description;
  int? discountInPercentage;
  dynamic flatDiscountAmount;
  String? userType;
  int? minAmount;
  int? maxDiscountAmount;
  String? category;
  dynamic cityId;
  DateTime? startDate;
  DateTime? expiryDate;
  bool? disabled;
  int? allowedTimes;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  Datum({
    this.id,
    this.code,
    this.description,
    this.discountInPercentage,
    this.flatDiscountAmount,
    this.userType,
    this.minAmount,
    this.maxDiscountAmount,
    this.category,
    this.cityId,
    this.startDate,
    this.expiryDate,
    this.disabled,
    this.allowedTimes,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory Datum.fromJson(Map<String, dynamic> json) {
    return Datum(
      id: _promoParseString(json['_id']),
      code: _promoParseString(json['code']),
      description: _promoParseString(json['description']),
      discountInPercentage: _promoParseInt(json['discountInPercentage']),
      flatDiscountAmount: json['flatDiscountAmount'],
      userType: _promoParseString(json['userType']),
      minAmount: _promoParseInt(json['minAmount']),
      maxDiscountAmount: _promoParseInt(json['maxDiscountAmount']),
      category: _promoParseString(json['category']),
      cityId: json['cityId'],
      startDate: _promoParseDateTime(json['startDate']),
      expiryDate: _promoParseDateTime(json['expiryDate']),
      disabled: _promoParseBool(json['disabled']),
      allowedTimes: _promoParseInt(json['allowedTimes']),
      createdAt: _promoParseDateTime(json['createdAt']),
      updatedAt: _promoParseDateTime(json['updatedAt']),
      v: _promoParseInt(json['__v']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'code': code,
      'description': description,
      'discountInPercentage': discountInPercentage,
      'flatDiscountAmount': flatDiscountAmount,
      'userType': userType,
      'minAmount': minAmount,
      'maxDiscountAmount': maxDiscountAmount,
      'category': category,
      'cityId': cityId,
      'startDate': startDate?.toIso8601String(),
      'expiryDate': expiryDate?.toIso8601String(),
      'disabled': disabled,
      'allowedTimes': allowedTimes,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      '__v': v,
    };
  }
}

// Safe parsing helpers

String? _promoParseString(dynamic value) {
  if (value == null) return null;
  return value.toString();
}

int? _promoParseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();

  if (value is String) {
    return int.tryParse(value) ?? double.tryParse(value)?.toInt();
  }

  return null;
}

bool? _promoParseBool(dynamic value) {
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

DateTime? _promoParseDateTime(dynamic value) {
  if (value is DateTime) return value;

  if (value is String && value.trim().isNotEmpty) {
    return DateTime.tryParse(value);
  }

  return null;
}

class Drivertoggledutyresponse {
  bool? success;
  String? message;
  Driver? driver;

  Drivertoggledutyresponse({this.success, this.message, this.driver});

  factory Drivertoggledutyresponse.fromJson(Map<String, dynamic> json) {
    return Drivertoggledutyresponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      driver: json['driver'] is Map<String, dynamic>
          ? Driver.fromJson(json['driver'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'success': success, 'message': message, 'driver': driver?.toJson()};
  }
}

class Driver {
  dynamic phoneOtp;
  String? id;
  String? phone;
  String? gender;
  String? imageVerificationStatus;
  bool? startDuty;
  double? rating;
  String? verificationStatus;
  bool? isCancelledAnyOrder;
  bool? disable;
  bool? isProfileCompleted;
  String? preference;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  String? dlImage;
  String? panImage;
  String? aadharImageBack;
  String? aadharImageFront;
  String? aadharNumber;
  String? email;
  String? name;
  String? panNumber;
  String? image;
  int? totalRating;
  String? driverId;

  Driver({
    this.phoneOtp,
    this.id,
    this.phone,
    this.gender,
    this.imageVerificationStatus,
    this.startDuty,
    this.rating,
    this.verificationStatus,
    this.isCancelledAnyOrder,
    this.disable,
    this.isProfileCompleted,
    this.preference,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.dlImage,
    this.panImage,
    this.aadharImageBack,
    this.aadharImageFront,
    this.aadharNumber,
    this.email,
    this.name,
    this.panNumber,
    this.image,
    this.totalRating,
    this.driverId,
  });

  // Safe DateTime parsing
  static DateTime? _parseDate(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return null;
    }

    return DateTime.tryParse(value.toString());
  }

  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      phoneOtp: json['phoneOtp'],
      id: json['_id'] as String?,
      phone: json['phone'] as String?,
      gender: json['gender'] as String?,
      imageVerificationStatus: json['imageVerificationStatus'] as String?,
      startDuty: json['startDuty'] as bool?,
      rating: (json['rating'] as num?)?.toDouble(),
      verificationStatus: json['verificationStatus'] as String?,
      isCancelledAnyOrder: json['isCancelledAnyOrder'] as bool?,
      disable: json['disable'] as bool?,
      isProfileCompleted: json['isProfileCompleted'] as bool?,
      preference: json['preference'] as String?,
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
      v: (json['__v'] as num?)?.toInt(),
      dlImage: json['dlImage'] as String?,
      panImage: json['panImage'] as String?,
      aadharImageBack: json['aadharImageBack'] as String?,
      aadharImageFront: json['aadharImageFront'] as String?,
      aadharNumber: json['aadharNumber'] as String?,
      email: json['email'] as String?,
      name: json['name'] as String?,
      panNumber: json['panNumber'] as String?,
      image: json['image'] as String?,
      totalRating: (json['totalRating'] as num?)?.toInt(),
      driverId: json['driverId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'phoneOtp': phoneOtp,
      '_id': id,
      'phone': phone,
      'gender': gender,
      'imageVerificationStatus': imageVerificationStatus,
      'startDuty': startDuty,
      'rating': rating,
      'verificationStatus': verificationStatus,
      'isCancelledAnyOrder': isCancelledAnyOrder,
      'disable': disable,
      'isProfileCompleted': isProfileCompleted,
      'preference': preference,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      '__v': v,
      'dlImage': dlImage,
      'panImage': panImage,
      'aadharImageBack': aadharImageBack,
      'aadharImageFront': aadharImageFront,
      'aadharNumber': aadharNumber,
      'email': email,
      'name': name,
      'panNumber': panNumber,
      'image': image,
      'totalRating': totalRating,
      'driverId': driverId,
    };
  }
}

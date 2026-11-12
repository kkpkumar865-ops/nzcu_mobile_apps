class DriverImageUploadRes {
  final bool? success;
  final String? message;
  final Driver? driver;

  const DriverImageUploadRes({this.success, this.message, this.driver});

  factory DriverImageUploadRes.fromJson(Map<String, dynamic> json) {
    final driverData = json['driver'];

    return DriverImageUploadRes(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      driver: driverData is Map<String, dynamic>
          ? Driver.fromJson(driverData)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'success': success, 'message': message, 'driver': driver?.toJson()};
  }
}

class Driver {
  final String? id;
  final String? phone;
  final String? gender;
  final String? email;
  final String? name;
  final String? image;

  final String? dlImage;
  final String? panImage;
  final String? aadharImageFront;
  final String? aadharImageBack;

  final String? imageVerificationStatus;
  final String? verificationStatus;
  final String? preference;

  final bool? startDuty;
  final bool? isCancelledAnyOrder;
  final bool? disable;
  final bool? isProfileCompleted;

  final double? rating;
  final String? createdAt;
  final String? updatedAt;
  final int? v;

  const Driver({
    this.id,
    this.phone,
    this.gender,
    this.email,
    this.name,
    this.image,
    this.dlImage,
    this.panImage,
    this.aadharImageFront,
    this.aadharImageBack,
    this.imageVerificationStatus,
    this.verificationStatus,
    this.preference,
    this.startDuty,
    this.isCancelledAnyOrder,
    this.disable,
    this.isProfileCompleted,
    this.rating,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      id: (json['_id'] ?? json['id'])?.toString(),
      phone: json['phone']?.toString(),
      gender: json['gender']?.toString(),
      email: json['email']?.toString(),
      name: json['name']?.toString(),
      image: json['image']?.toString(),

      dlImage: json['DLImage']?.toString(),
      panImage: json['PANImage']?.toString(),
      aadharImageFront: json['aadharImageFront']?.toString(),
      aadharImageBack: json['aadharImageBack']?.toString(),

      imageVerificationStatus: json['imageVerificationStatus']?.toString(),
      verificationStatus: json['verificationStatus']?.toString(),
      preference: json['preference']?.toString(),

      startDuty: json['startDuty'] as bool?,
      isCancelledAnyOrder: json['isCancelledAnyOrder'] as bool?,
      disable: json['disable'] as bool?,
      isProfileCompleted: json['isProfileCompleted'] as bool?,

      rating: (json['rating'] as num?)?.toDouble(),
      createdAt: json['createdAt']?.toString(),
      updatedAt: json['updatedAt']?.toString(),
      v: (json['__v'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'phone': phone,
      'gender': gender,
      'email': email,
      'name': name,
      'image': image,
      'DLImage': dlImage,
      'PANImage': panImage,
      'aadharImageFront': aadharImageFront,
      'aadharImageBack': aadharImageBack,
      'imageVerificationStatus': imageVerificationStatus,
      'verificationStatus': verificationStatus,
      'preference': preference,
      'startDuty': startDuty,
      'isCancelledAnyOrder': isCancelledAnyOrder,
      'disable': disable,
      'isProfileCompleted': isProfileCompleted,
      'rating': rating,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      '__v': v,
    };
  }
}

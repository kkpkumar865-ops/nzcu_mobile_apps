class RegisterProfileRes {
  final bool? success;
  final String? message;
  final DriverProfile? data;

  const RegisterProfileRes({this.success, this.message, this.data});

  factory RegisterProfileRes.fromJson(Map<String, dynamic> json) {
    final profileData = json['data'];

    return RegisterProfileRes(
      success: json['success'] as bool?,
      message: json['message']?.toString(),
      data: profileData is Map<String, dynamic>
          ? DriverProfile.fromJson(profileData)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'success': success, 'message': message, 'data': data?.toJson()};
  }
}

class DriverProfile {
  final String? id;
  final String? phone;
  final String? name;
  final String? email;
  final String? gender;

  final String? imageVerificationStatus;
  final String? verificationStatus;

  final bool? startDuty;
  final bool? disable;
  final bool? isProfileCompleted;
  final bool? isCancelledAnyOrder;

  final double? rating;
  final String? preference;

  final String? dlImage;
  final String? panImage;
  final String? aadharImageFront;
  final String? aadharImageBack;

  final String? createdAt;
  final String? updatedAt;

  const DriverProfile({
    this.id,
    this.phone,
    this.name,
    this.email,
    this.gender,
    this.imageVerificationStatus,
    this.verificationStatus,
    this.startDuty,
    this.disable,
    this.isProfileCompleted,
    this.isCancelledAnyOrder,
    this.rating,
    this.preference,
    this.dlImage,
    this.panImage,
    this.aadharImageFront,
    this.aadharImageBack,
    this.createdAt,
    this.updatedAt,
  });

  factory DriverProfile.fromJson(Map<String, dynamic> json) {
    return DriverProfile(
      id: (json['_id'] ?? json['id'])?.toString(),
      phone: json['phone']?.toString(),
      name: json['name']?.toString(),
      email: json['email']?.toString(),
      gender: json['gender']?.toString(),

      imageVerificationStatus: json['imageVerificationStatus']?.toString(),
      verificationStatus: json['verificationStatus']?.toString(),

      startDuty: json['startDuty'] as bool?,
      disable: json['disable'] as bool?,
      isProfileCompleted: json['isProfileCompleted'] as bool?,
      isCancelledAnyOrder: json['isCancelledAnyOrder'] as bool?,

      rating: (json['rating'] as num?)?.toDouble(),
      preference: json['preference']?.toString(),

      dlImage: json['DLImage']?.toString(),
      panImage: json['PANImage']?.toString(),
      aadharImageFront: json['aadharImageFront']?.toString(),
      aadharImageBack: json['aadharImageBack']?.toString(),

      createdAt: json['createdAt']?.toString(),
      updatedAt: json['updatedAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'phone': phone,
      'name': name,
      'email': email,
      'gender': gender,
      'imageVerificationStatus': imageVerificationStatus,
      'verificationStatus': verificationStatus,
      'startDuty': startDuty,
      'disable': disable,
      'isProfileCompleted': isProfileCompleted,
      'isCancelledAnyOrder': isCancelledAnyOrder,
      'rating': rating,
      'preference': preference,
      'DLImage': dlImage,
      'PANImage': panImage,
      'aadharImageFront': aadharImageFront,
      'aadharImageBack': aadharImageBack,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}

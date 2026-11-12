class OtpverifyRes {
  final bool? success;
  final String? message;
  final String? token;
  final String? refreshToken;
  final Driver? driver;

  const OtpverifyRes({
    this.success,
    this.message,
    this.token,
    this.refreshToken,
    this.driver,
  });

  factory OtpverifyRes.fromJson(Map<String, dynamic> json) {
    return OtpverifyRes(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      token: json['token'] as String?,
      refreshToken: json['refreshToken'] as String?,
      driver: json['driver'] is Map<String, dynamic>
          ? Driver.fromJson(json['driver'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'token': token,
      'refreshToken': refreshToken,
      'driver': driver?.toJson(),
    };
  }
}

class Driver {
  final String? id;
  final String? name;
  final String? phone;
  final String? email;
  final String? image;
  final String? imageVerificationStatus;
  final String? profileVerificationStatus;
  final String? vehicleVerificationStatus;
  final String? isCompleteVerified;
  final Object? isProfileCompleted;

  const Driver({
    this.id,
    this.name,
    this.phone,
    this.email,
    this.image,
    this.imageVerificationStatus,
    this.profileVerificationStatus,
    this.vehicleVerificationStatus,
    this.isCompleteVerified,
    this.isProfileCompleted,
  });

  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      id: (json['id'] ?? json['_id'])?.toString(),
      name: json['name'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      image: json['image'] as String?,
      imageVerificationStatus: json['imageVerificationStatus'] as String?,
      profileVerificationStatus: json['profileVerificationStatus'] as String?,
      vehicleVerificationStatus: json['vehicleVerificationStatus'] as String?,
      isCompleteVerified: json['isCompleteVerified']?.toString(),
      isProfileCompleted: json['isProfileCompleted'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      '_id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'image': image,
      'imageVerificationStatus': imageVerificationStatus,
      'profileVerificationStatus': profileVerificationStatus,
      'vehicleVerificationStatus': vehicleVerificationStatus,
      'isCompleteVerified': isCompleteVerified,
      'isProfileCompleted': isProfileCompleted,
    };
  }
}

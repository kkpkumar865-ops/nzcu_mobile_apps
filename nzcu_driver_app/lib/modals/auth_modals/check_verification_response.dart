class CheckVerificationResponse {
  bool? success;
  String? message;
  String? status; // draft | pending | verified | rejected
  bool? isDriver;
  String? token;
  String? driverId;

  CheckVerificationResponse({
    this.success,
    this.message,
    this.status,
    this.isDriver,
    this.token,
    this.driverId,
  });

  factory CheckVerificationResponse.fromJson(Map<String, dynamic> json) {
    return CheckVerificationResponse(
      success: json['success'] as bool?,
      message: json['message']?.toString(),
      status: json['status']?.toString().toLowerCase(),
      isDriver: json['isDriver'] as bool?,
      token: json['token']?.toString(),
      driverId: (json['driverId'] ?? json['driver_id'] ?? json['_id'])
          ?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'status': status,
      'isDriver': isDriver,
      'token': token,
      'driverId': driverId,
    };
  }
}

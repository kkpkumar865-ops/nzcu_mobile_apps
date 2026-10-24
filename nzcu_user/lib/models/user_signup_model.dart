class UserSignupModel {
  bool? success;
  String? message;
  String? error;
  dynamic data; // Can be user object or token depending on API

  int? otp;

  UserSignupModel({this.success, this.message, this.error, this.data, this.otp});

  UserSignupModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    error = json['error'];
    data = json['data'];
    // Handle OTP as both String and int since API may return either
    final otpValue = json['otp'];
    if (otpValue is int) {
      otp = otpValue;
    } else if (otpValue is String) {
      otp = int.tryParse(otpValue);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;
    data['error'] = error;
    data['data'] = this.data;
    data['otp'] = otp;
    return data;
  }
}

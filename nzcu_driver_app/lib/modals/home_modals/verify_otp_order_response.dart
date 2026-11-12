class VerifyOtpResponse {
  final bool? success;
  final String? orderId;
  final String? message;

  const VerifyOtpResponse({this.success, this.orderId, this.message});

  factory VerifyOtpResponse.fromJson(Map<String, dynamic> json) {
    return VerifyOtpResponse(
      success: json['success'] is bool ? json['success'] as bool : null,
      orderId: json['orderId']?.toString(),
      message: json['message']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'success': success, 'orderId': orderId, 'message': message};
  }

  VerifyOtpResponse copyWith({
    bool? success,
    String? orderId,
    String? message,
  }) {
    return VerifyOtpResponse(
      success: success ?? this.success,
      orderId: orderId ?? this.orderId,
      message: message ?? this.message,
    );
  }
}

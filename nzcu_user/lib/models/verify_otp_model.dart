class VerifyOtpModel {
  bool? success;
  String? message;
  String? token;
  dynamic user;

  VerifyOtpModel({this.success, this.message, this.token, this.user});

  VerifyOtpModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'] ?? json['error'];
    token = json['token'];
    user = json['user'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;
    data['token'] = token;
    data['user'] = user;
    return data;
  }
}

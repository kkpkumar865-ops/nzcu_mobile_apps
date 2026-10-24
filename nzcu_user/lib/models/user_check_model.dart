class UserCheckModel {
  bool? success;
  String? error;
  String? message;
  Map<String, dynamic>? data;

  UserCheckModel({this.success, this.error, this.message, this.data});

  UserCheckModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    error = json['error'];
    message = json['message'];
    data = json['data'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    data['message'] = message;
    data['data'] = this.data;
    return data;
  }
}

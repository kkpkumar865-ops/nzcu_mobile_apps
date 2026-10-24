/// Model for the pending dues API response.
class PendingDuesModel {
  final bool? success;
  final String? message;
  final PendingDuesData? data;

  PendingDuesModel({this.success, this.message, this.data});

  factory PendingDuesModel.fromJson(Map<String, dynamic> json) {
    return PendingDuesModel(
      success: json['success'],
      message: json['message'],
      data: json['data'] != null
          ? PendingDuesData.fromJson(json['data'])
          : null,
    );
  }
}

class PendingDuesData {
  final num? totalPendingDues;

  PendingDuesData({this.totalPendingDues});

  factory PendingDuesData.fromJson(Map<String, dynamic> json) {
    return PendingDuesData(totalPendingDues: json['totalPendingDues']);
  }
}

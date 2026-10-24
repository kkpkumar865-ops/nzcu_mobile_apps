class PromocodeResponseModel {
  bool? success;
  String? message;
  List<PromocodeModel>? data;

  PromocodeResponseModel({this.success, this.message, this.data});

  PromocodeResponseModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    if (json['data'] != null) {
      data = <PromocodeModel>[];
      if (json['data'] is List) {
        json['data'].forEach((v) {
          data!.add(PromocodeModel.fromJson(v));
        });
      } else if (json['data'] is Map<String, dynamic>) {
        data!.add(PromocodeModel.fromJson(json['data']));
      }
    }
  }
}

class PromocodeModel {
  String? sId;
  String? code;
  String? description;
  num? discountInPercentage;
  num? flatDiscountAmount;
  num? minAmount;
  num? maxDiscountAmount;
  String? startDate;
  String? expiryDate;
  bool? disabled;
  num? allowedTimes;

  PromocodeModel({
    this.sId,
    this.code,
    this.description,
    this.discountInPercentage,
    this.flatDiscountAmount,
    this.minAmount,
    this.maxDiscountAmount,
    this.startDate,
    this.expiryDate,
    this.disabled,
    this.allowedTimes,
  });

  PromocodeModel.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    code = json['code'];
    description = json['description'];
    discountInPercentage = json['discountInPercentage'];
    flatDiscountAmount = json['flatDiscountAmount'];
    minAmount = json['minAmount'];
    maxDiscountAmount = json['maxDiscountAmount'];
    startDate = json['startDate'];
    expiryDate = json['expiryDate'];
    disabled = json['disabled'];
    allowedTimes = json['allowedTimes'];
  }
}

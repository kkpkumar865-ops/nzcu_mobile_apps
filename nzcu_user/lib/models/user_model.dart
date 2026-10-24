class UserResponseModel {
  bool? success;
  String? message;
  UserModel? user;

  UserResponseModel({this.success, this.message, this.user});

  UserResponseModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    user = json['user'] != null ? UserModel.fromJson(json['user']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;
    if (user != null) {
      data['user'] = user!.toJson();
    }
    return data;
  }
}

class UserModel {
  String? phoneOtp;
  String? sId;
  String? name;
  int? phone;
  String? email;
  bool? isCancelledAnyOrder;
  bool? disable;
  bool? referralRewardClaimed;
  String? referredBy;
  String? createdAt;
  String? updatedAt;
  String? referralCode;
  int? iV;
  String? image;
  String? gender;
  String? dateOfBirth;

  UserModel({
    this.phoneOtp,
    this.sId,
    this.name,
    this.phone,
    this.email,
    this.isCancelledAnyOrder,
    this.disable,
    this.referralRewardClaimed,
    this.referredBy,
    this.createdAt,
    this.updatedAt,
    this.referralCode,
    this.iV,
    this.image,
    this.gender,
    this.dateOfBirth,
  });

  UserModel.fromJson(Map<String, dynamic> json) {
    phoneOtp = json['phoneOtp'];
    sId = json['_id'];
    name = json['name'];
    phone = json['phone'];
    email = json['email'];
    isCancelledAnyOrder = json['isCancelledAnyOrder'];
    disable = json['disable'];
    referralRewardClaimed = json['referralRewardClaimed'];
    referredBy = json['referredBy'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    referralCode = json['referralCode'];
    iV = json['__v'];
    image = json['image'];
    gender = json['gender'];
    dateOfBirth = json['dateOfBirth'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['phoneOtp'] = phoneOtp;
    data['_id'] = sId;
    data['name'] = name;
    data['phone'] = phone;
    data['email'] = email;
    data['isCancelledAnyOrder'] = isCancelledAnyOrder;
    data['disable'] = disable;
    data['referralRewardClaimed'] = referralRewardClaimed;
    data['referredBy'] = referredBy;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['referralCode'] = referralCode;
    data['__v'] = iV;
    data['image'] = image;
    data['gender'] = gender;
    data['dateOfBirth'] = dateOfBirth;
    return data;
  }
}

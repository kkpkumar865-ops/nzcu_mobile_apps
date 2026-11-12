String? _asString(dynamic value) => value?.toString();

bool? _asBool(dynamic value) => value is bool ? value : null;

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

double? _asDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '');
}

DateTime? _asDate(dynamic value) {
  return DateTime.tryParse(value?.toString() ?? '');
}

Map<String, dynamic>? _asMap(dynamic value) {
  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }
  return null;
}

List<dynamic> _asList(dynamic value) {
  return value is List ? value : [];
}

List<String> _asStringList(dynamic value) {
  return _asList(value).map(_asString).whereType<String>().toList();
}

class Updateorderresposne {
  bool? success;
  Data? data;
  String? message;

  Updateorderresposne({this.success, this.data, this.message});

  factory Updateorderresposne.fromJson(Map<String, dynamic> json) {
    final dataMap = _asMap(json['data']);

    return Updateorderresposne(
      success: _asBool(json['success']),
      data: dataMap == null ? null : Data.fromJson(dataMap),
      message: _asString(json['message']),
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'data': data?.toJson(),
    'message': message,
  };
}

class Data {
  Location? startLocation;
  Location? endLocation;
  RentalBillingDetails? rentalBillingDetails;
  String? id;
  UserId? userId;
  String? vehicleType;
  bool? otpVerified;
  String? orderStatus;
  double? distance;
  double? duration;
  double? totalFare;
  String? paymentMethod;
  String? orderType;
  dynamic rentalPackageId;
  dynamic rentalStartTime;
  dynamic rentalEndTime;
  dynamic bookedDurationHours;
  dynamic actualDurationMinutes;
  dynamic totalDistanceKm;
  dynamic rentalMetrics;
  List<String>? rejectedByDrivers;
  List<String>? notifiedDrivers;
  dynamic promoCodeId;
  dynamic cityId;
  bool? isScheduled;
  dynamic scheduledStartTime;
  dynamic scheduledSearchStartTime;
  List<dynamic>? cancellationHistory;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  DriverId? driverId;
  String? rideOtp;
  String? dataId;

  Data({
    this.startLocation,
    this.endLocation,
    this.rentalBillingDetails,
    this.id,
    this.userId,
    this.vehicleType,
    this.otpVerified,
    this.orderStatus,
    this.distance,
    this.duration,
    this.totalFare,
    this.paymentMethod,
    this.orderType,
    this.rentalPackageId,
    this.rentalStartTime,
    this.rentalEndTime,
    this.bookedDurationHours,
    this.actualDurationMinutes,
    this.totalDistanceKm,
    this.rentalMetrics,
    this.rejectedByDrivers,
    this.notifiedDrivers,
    this.promoCodeId,
    this.cityId,
    this.isScheduled,
    this.scheduledStartTime,
    this.scheduledSearchStartTime,
    this.cancellationHistory,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.driverId,
    this.rideOtp,
    this.dataId,
  });

  factory Data.fromJson(Map<String, dynamic> json) {
    final startLocationMap = _asMap(json['startLocation']);
    final endLocationMap = _asMap(json['endLocation']);
    final billingMap = _asMap(json['rentalBillingDetails']);
    final userMap = _asMap(json['userId']);
    final driverMap = _asMap(json['driverId']);

    return Data(
      startLocation: startLocationMap == null
          ? null
          : Location.fromJson(startLocationMap),
      endLocation: endLocationMap == null
          ? null
          : Location.fromJson(endLocationMap),
      rentalBillingDetails: billingMap == null
          ? null
          : RentalBillingDetails.fromJson(billingMap),
      id: _asString(json['_id']),
      userId: userMap == null ? null : UserId.fromJson(userMap),
      vehicleType: _asString(json['vehicleType']),
      otpVerified: _asBool(json['otpVerified']),
      orderStatus: _asString(json['orderStatus']),
      distance: _asDouble(json['distance']),
      duration: _asDouble(json['duration']),
      totalFare: _asDouble(json['totalFare']),
      paymentMethod: _asString(json['paymentMethod']),
      orderType: _asString(json['orderType']),
      rentalPackageId: json['rentalPackageId'],
      rentalStartTime: json['rentalStartTime'],
      rentalEndTime: json['rentalEndTime'],
      bookedDurationHours: json['bookedDurationHours'],
      actualDurationMinutes: json['actualDurationMinutes'],
      totalDistanceKm: json['totalDistanceKm'],
      rentalMetrics: json['rentalMetrics'],
      rejectedByDrivers: _asStringList(json['rejectedByDrivers']),
      notifiedDrivers: _asStringList(json['notifiedDrivers']),
      promoCodeId: json['promoCodeId'],
      cityId: json['cityId'],
      isScheduled: _asBool(json['isScheduled']),
      scheduledStartTime: json['scheduledStartTime'],
      scheduledSearchStartTime: json['scheduledSearchStartTime'],
      cancellationHistory: _asList(json['cancellationHistory']),
      createdAt: _asDate(json['createdAt']),
      updatedAt: _asDate(json['updatedAt']),
      v: _asInt(json['__v']),
      driverId: driverMap == null ? null : DriverId.fromJson(driverMap),
      rideOtp: _asString(json['rideOtp']),
      dataId: _asString(json['id']),
    );
  }

  Map<String, dynamic> toJson() => {
    'startLocation': startLocation?.toJson(),
    'endLocation': endLocation?.toJson(),
    'rentalBillingDetails': rentalBillingDetails?.toJson(),
    '_id': id,
    'userId': userId?.toJson(),
    'vehicleType': vehicleType,
    'otpVerified': otpVerified,
    'orderStatus': orderStatus,
    'distance': distance,
    'duration': duration,
    'totalFare': totalFare,
    'paymentMethod': paymentMethod,
    'orderType': orderType,
    'rentalPackageId': rentalPackageId,
    'rentalStartTime': rentalStartTime,
    'rentalEndTime': rentalEndTime,
    'bookedDurationHours': bookedDurationHours,
    'actualDurationMinutes': actualDurationMinutes,
    'totalDistanceKm': totalDistanceKm,
    'rentalMetrics': rentalMetrics,
    'rejectedByDrivers': rejectedByDrivers ?? [],
    'notifiedDrivers': notifiedDrivers ?? [],
    'promoCodeId': promoCodeId,
    'cityId': cityId,
    'isScheduled': isScheduled,
    'scheduledStartTime': scheduledStartTime,
    'scheduledSearchStartTime': scheduledSearchStartTime,
    'cancellationHistory': cancellationHistory ?? [],
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
    '__v': v,
    'driverId': driverId?.toJson(),
    'rideOtp': rideOtp,
    'id': dataId,
  };
}

class DriverId {
  dynamic phoneOtp;
  String? id;
  String? phone;
  String? gender;
  String? imageVerificationStatus;
  bool? startDuty;
  double? rating;
  String? verificationStatus;
  bool? isCancelledAnyOrder;
  bool? disable;
  bool? isProfileCompleted;
  String? preference;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  String? dlImage;
  String? panImage;
  String? aadharImageBack;
  String? aadharImageFront;
  String? aadharNumber;
  String? email;
  String? name;
  String? panNumber;
  String? image;
  int? totalRating;
  String? driverIdId;

  DriverId({
    this.phoneOtp,
    this.id,
    this.phone,
    this.gender,
    this.imageVerificationStatus,
    this.startDuty,
    this.rating,
    this.verificationStatus,
    this.isCancelledAnyOrder,
    this.disable,
    this.isProfileCompleted,
    this.preference,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.dlImage,
    this.panImage,
    this.aadharImageBack,
    this.aadharImageFront,
    this.aadharNumber,
    this.email,
    this.name,
    this.panNumber,
    this.image,
    this.totalRating,
    this.driverIdId,
  });

  factory DriverId.fromJson(Map<String, dynamic> json) => DriverId(
    phoneOtp: json['phoneOtp'],
    id: _asString(json['_id']),
    phone: _asString(json['phone']),
    gender: _asString(json['gender']),
    imageVerificationStatus: _asString(json['imageVerificationStatus']),
    startDuty: _asBool(json['startDuty']),
    rating: _asDouble(json['rating']),
    verificationStatus: _asString(json['verificationStatus']),
    isCancelledAnyOrder: _asBool(json['isCancelledAnyOrder']),
    disable: _asBool(json['disable']),
    isProfileCompleted: _asBool(json['isProfileCompleted']),
    preference: _asString(json['preference']),
    createdAt: _asDate(json['createdAt']),
    updatedAt: _asDate(json['updatedAt']),
    v: _asInt(json['__v']),
    dlImage: _asString(json['dlImage']),
    panImage: _asString(json['panImage']),
    aadharImageBack: _asString(json['aadharImageBack']),
    aadharImageFront: _asString(json['aadharImageFront']),
    aadharNumber: _asString(json['aadharNumber']),
    email: _asString(json['email']),
    name: _asString(json['name']),
    panNumber: _asString(json['panNumber']),
    image: _asString(json['image']),
    totalRating: _asInt(json['totalRating']),
    driverIdId: _asString(json['id']),
  );

  Map<String, dynamic> toJson() => {
    'phoneOtp': phoneOtp,
    '_id': id,
    'phone': phone,
    'gender': gender,
    'imageVerificationStatus': imageVerificationStatus,
    'startDuty': startDuty,
    'rating': rating,
    'verificationStatus': verificationStatus,
    'isCancelledAnyOrder': isCancelledAnyOrder,
    'disable': disable,
    'isProfileCompleted': isProfileCompleted,
    'preference': preference,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
    '__v': v,
    'dlImage': dlImage,
    'panImage': panImage,
    'aadharImageBack': aadharImageBack,
    'aadharImageFront': aadharImageFront,
    'aadharNumber': aadharNumber,
    'email': email,
    'name': name,
    'panNumber': panNumber,
    'image': image,
    'totalRating': totalRating,
    'id': driverIdId,
  };
}

class Location {
  String? address;
  String? type;
  List<double>? coordinates;

  Location({this.address, this.type, this.coordinates});

  factory Location.fromJson(Map<String, dynamic> json) {
    final coordinates = _asList(
      json['coordinates'],
    ).map(_asDouble).whereType<double>().toList();

    return Location(
      address: _asString(json['address']),
      type: _asString(json['type']),
      coordinates: coordinates,
    );
  }

  Map<String, dynamic> toJson() => {
    'address': address,
    'type': type,
    'coordinates': coordinates ?? [],
  };
}

class RentalBillingDetails {
  int? basePackageCost;
  int? extraTimeMinutes;
  int? extraTimeCost;
  int? includedKm;
  int? extraDistanceKm;
  int? extraDistanceCost;
  int? totalRentalCost;

  RentalBillingDetails({
    this.basePackageCost,
    this.extraTimeMinutes,
    this.extraTimeCost,
    this.includedKm,
    this.extraDistanceKm,
    this.extraDistanceCost,
    this.totalRentalCost,
  });

  factory RentalBillingDetails.fromJson(Map<String, dynamic> json) =>
      RentalBillingDetails(
        basePackageCost: _asInt(json['basePackageCost']),
        extraTimeMinutes: _asInt(json['extraTimeMinutes']),
        extraTimeCost: _asInt(json['extraTimeCost']),
        includedKm: _asInt(json['includedKm']),
        extraDistanceKm: _asInt(json['extraDistanceKm']),
        extraDistanceCost: _asInt(json['extraDistanceCost']),
        totalRentalCost: _asInt(json['totalRentalCost']),
      );

  Map<String, dynamic> toJson() => {
    'basePackageCost': basePackageCost,
    'extraTimeMinutes': extraTimeMinutes,
    'extraTimeCost': extraTimeCost,
    'includedKm': includedKm,
    'extraDistanceKm': extraDistanceKm,
    'extraDistanceCost': extraDistanceCost,
    'totalRentalCost': totalRentalCost,
  };
}

class UserId {
  dynamic phoneOtp;
  String? id;
  String? name;
  String? phone;
  String? email;
  bool? isCancelledAnyOrder;
  bool? disable;
  bool? referralRewardClaimed;
  dynamic referredBy;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? referralCode;
  int? v;
  String? gender;

  UserId({
    this.phoneOtp,
    this.id,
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
    this.v,
    this.gender,
  });

  factory UserId.fromJson(Map<String, dynamic> json) => UserId(
    phoneOtp: json['phoneOtp'],
    id: _asString(json['_id']),
    name: _asString(json['name']),
    phone: _asString(json['phone']),
    email: _asString(json['email']),
    isCancelledAnyOrder: _asBool(json['isCancelledAnyOrder']),
    disable: _asBool(json['disable']),
    referralRewardClaimed: _asBool(json['referralRewardClaimed']),
    referredBy: json['referredBy'],
    createdAt: _asDate(json['createdAt']),
    updatedAt: _asDate(json['updatedAt']),
    referralCode: _asString(json['referralCode']),
    v: _asInt(json['__v']),
    gender: _asString(json['gender']),
  );

  Map<String, dynamic> toJson() => {
    'phoneOtp': phoneOtp,
    '_id': id,
    'name': name,
    'phone': phone,
    'email': email,
    'isCancelledAnyOrder': isCancelledAnyOrder,
    'disable': disable,
    'referralRewardClaimed': referralRewardClaimed,
    'referredBy': referredBy,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
    'referralCode': referralCode,
    '__v': v,
    'gender': gender,
  };
}

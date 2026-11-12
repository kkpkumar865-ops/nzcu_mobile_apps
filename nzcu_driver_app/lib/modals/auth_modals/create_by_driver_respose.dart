class CreateByDriverResponse {
  bool? success;
  Data? data;
  String? message;

  CreateByDriverResponse({this.success, this.data, this.message});

  factory CreateByDriverResponse.fromJson(Map<String, dynamic> json) {
    return CreateByDriverResponse(
      success: _toBool(json['success']),
      data: json['data'] is Map
          ? Data.fromJson(Map<String, dynamic>.from(json['data']))
          : null,
      message: json['message']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'data': data?.toJson(),
    'message': message,
  };
}

// Common safe parsing helpers

DateTime? _toDateTime(dynamic value) {
  if (value == null || value.toString().trim().isEmpty) return null;
  return DateTime.tryParse(value.toString());
}

double? _toDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

int? _toInt(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

bool? _toBool(dynamic value) {
  if (value == null) return null;
  if (value is bool) return value;

  if (value is num) return value != 0;

  final normalized = value.toString().toLowerCase().trim();

  if (normalized == 'true' || normalized == '1') return true;
  if (normalized == 'false' || normalized == '0') return false;

  return null;
}

String? _toStringValue(dynamic value) {
  if (value == null) return null;
  return value.toString();
}

Map<String, dynamic>? _toJsonMap(dynamic value) {
  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }
  return null;
}

List<dynamic>? _toDynamicList(dynamic value) {
  if (value is List) return List<dynamic>.from(value);
  return null;
}

// Data Model

class Data {
  UserId? userId;
  DriverId? driverId;
  VehicleId? vehicleId;
  String? vehicleType;
  String? vehicleSubType;
  String? rideOtp;
  bool? otpVerified;
  String? orderStatus;
  Location? startLocation;
  Location? endLocation;
  double? distance;
  int? duration;
  String? weather;
  String? traffic;
  int? totalFare;
  String? paymentMethod;
  String? orderType;
  dynamic rentalPackageId;
  dynamic rentalStartTime;
  dynamic rentalEndTime;
  dynamic bookedDurationHours;
  dynamic actualDurationMinutes;
  dynamic totalDistanceKm;
  dynamic rentalMetrics;
  dynamic polyline;
  RentalBillingDetails? rentalBillingDetails;
  List<dynamic>? rejectedByDrivers;
  List<dynamic>? notifiedDrivers;
  dynamic promoCodeId;
  dynamic cityId;
  bool? isScheduled;
  dynamic scheduledStartTime;
  dynamic scheduledSearchStartTime;
  String? id;
  List<dynamic>? cancellationHistory;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  String? dataId;

  Data({
    this.userId,
    this.driverId,
    this.vehicleId,
    this.vehicleType,
    this.vehicleSubType,
    this.rideOtp,
    this.otpVerified,
    this.orderStatus,
    this.startLocation,
    this.endLocation,
    this.distance,
    this.duration,
    this.weather,
    this.traffic,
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
    this.polyline,
    this.rentalBillingDetails,
    this.rejectedByDrivers,
    this.notifiedDrivers,
    this.promoCodeId,
    this.cityId,
    this.isScheduled,
    this.scheduledStartTime,
    this.scheduledSearchStartTime,
    this.id,
    this.cancellationHistory,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.dataId,
  });

  factory Data.fromJson(Map<String, dynamic> json) {
    final userJson = _toJsonMap(json['userId']);
    final driverJson = _toJsonMap(json['driverId']);
    final vehicleJson = _toJsonMap(json['vehicleId']);
    final startJson = _toJsonMap(json['startLocation']);
    final endJson = _toJsonMap(json['endLocation']);
    final billingJson = _toJsonMap(json['rentalBillingDetails']);

    return Data(
      userId: userJson != null ? UserId.fromJson(userJson) : null,
      driverId: driverJson != null ? DriverId.fromJson(driverJson) : null,
      vehicleId: vehicleJson != null ? VehicleId.fromJson(vehicleJson) : null,
      vehicleType: _toStringValue(json['vehicleType']),
      vehicleSubType: _toStringValue(json['vehicleSubType']),
      rideOtp: _toStringValue(json['rideOtp']),
      otpVerified: _toBool(json['otpVerified']),
      orderStatus: _toStringValue(json['orderStatus']),
      startLocation: startJson != null ? Location.fromJson(startJson) : null,
      endLocation: endJson != null ? Location.fromJson(endJson) : null,
      distance: _toDouble(json['distance']),
      duration: _toInt(json['duration']),
      weather: _toStringValue(json['weather']),
      traffic: _toStringValue(json['traffic']),
      totalFare: _toInt(json['totalFare']),
      paymentMethod: _toStringValue(json['paymentMethod']),
      orderType: _toStringValue(json['orderType']),
      rentalPackageId: json['rentalPackageId'],
      rentalStartTime: json['rentalStartTime'],
      rentalEndTime: json['rentalEndTime'],
      bookedDurationHours: json['bookedDurationHours'],
      actualDurationMinutes: json['actualDurationMinutes'],
      totalDistanceKm: json['totalDistanceKm'],
      rentalMetrics: json['rentalMetrics'],
      polyline: json['polyline'],
      rentalBillingDetails: billingJson != null
          ? RentalBillingDetails.fromJson(billingJson)
          : null,
      rejectedByDrivers: _toDynamicList(json['rejectedByDrivers']),
      notifiedDrivers: _toDynamicList(json['notifiedDrivers']),
      promoCodeId: json['promoCodeId'],
      cityId: json['cityId'],
      isScheduled: _toBool(json['isScheduled']),
      scheduledStartTime: json['scheduledStartTime'],
      scheduledSearchStartTime: json['scheduledSearchStartTime'],
      id: _toStringValue(json['_id']),
      cancellationHistory: _toDynamicList(json['cancellationHistory']),
      createdAt: _toDateTime(json['createdAt']),
      updatedAt: _toDateTime(json['updatedAt']),
      v: _toInt(json['__v']),
      dataId: _toStringValue(json['id']),
    );
  }

  Map<String, dynamic> toJson() => {
    'userId': userId?.toJson(),
    'driverId': driverId?.toJson(),
    'vehicleId': vehicleId?.toJson(),
    'vehicleType': vehicleType,
    'vehicleSubType': vehicleSubType,
    'rideOtp': rideOtp,
    'otpVerified': otpVerified,
    'orderStatus': orderStatus,
    'startLocation': startLocation?.toJson(),
    'endLocation': endLocation?.toJson(),
    'distance': distance,
    'duration': duration,
    'weather': weather,
    'traffic': traffic,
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
    'polyline': polyline,
    'rentalBillingDetails': rentalBillingDetails?.toJson(),
    'rejectedByDrivers': rejectedByDrivers,
    'notifiedDrivers': notifiedDrivers,
    'promoCodeId': promoCodeId,
    'cityId': cityId,
    'isScheduled': isScheduled,
    'scheduledStartTime': scheduledStartTime,
    'scheduledSearchStartTime': scheduledSearchStartTime,
    '_id': id,
    'cancellationHistory': cancellationHistory,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
    '__v': v,
    'id': dataId,
  };
}

// Driver Model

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
  int? totalRating;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  String? dlImage;
  String? panImage;
  String? aadharImageBack;
  String? aadharImageFront;
  String? email;
  String? name;
  String? image;
  DateTime? dateOfBirth;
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
    this.totalRating,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.dlImage,
    this.panImage,
    this.aadharImageBack,
    this.aadharImageFront,
    this.email,
    this.name,
    this.image,
    this.dateOfBirth,
    this.driverIdId,
  });

  factory DriverId.fromJson(Map<String, dynamic> json) => DriverId(
    phoneOtp: json['phoneOtp'],
    id: _toStringValue(json['_id']),
    phone: _toStringValue(json['phone']),
    gender: _toStringValue(json['gender']),
    imageVerificationStatus: _toStringValue(json['imageVerificationStatus']),
    startDuty: _toBool(json['startDuty']),
    rating: _toDouble(json['rating']),
    verificationStatus: _toStringValue(json['verificationStatus']),
    isCancelledAnyOrder: _toBool(json['isCancelledAnyOrder']),
    disable: _toBool(json['disable']),
    isProfileCompleted: _toBool(json['isProfileCompleted']),
    preference: _toStringValue(json['preference']),
    totalRating: _toInt(json['totalRating']),
    createdAt: _toDateTime(json['createdAt']),
    updatedAt: _toDateTime(json['updatedAt']),
    v: _toInt(json['__v']),
    dlImage: _toStringValue(json['dlImage']),
    panImage: _toStringValue(json['panImage']),
    aadharImageBack: _toStringValue(json['aadharImageBack']),
    aadharImageFront: _toStringValue(json['aadharImageFront']),
    email: _toStringValue(json['email']),
    name: _toStringValue(json['name']),
    image: _toStringValue(json['image']),
    dateOfBirth: _toDateTime(json['dateOfBirth']),
    driverIdId: _toStringValue(json['id']),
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
    'totalRating': totalRating,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
    '__v': v,
    'dlImage': dlImage,
    'panImage': panImage,
    'aadharImageBack': aadharImageBack,
    'aadharImageFront': aadharImageFront,
    'email': email,
    'name': name,
    'image': image,
    'dateOfBirth': dateOfBirth?.toIso8601String(),
    'id': driverIdId,
  };
}

// Location Model

class Location {
  String? address;
  String? type;
  List<double>? coordinates;

  Location({this.address, this.type, this.coordinates});

  factory Location.fromJson(Map<String, dynamic> json) {
    final rawCoordinates = json['coordinates'];

    return Location(
      address: _toStringValue(json['address']),
      type: _toStringValue(json['type']),
      coordinates: rawCoordinates is List
          ? rawCoordinates.map(_toDouble).whereType<double>().toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'address': address,
    'type': type,
    'coordinates': coordinates,
  };
}

// Rental Billing Details Model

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
        basePackageCost: _toInt(json['basePackageCost']),
        extraTimeMinutes: _toInt(json['extraTimeMinutes']),
        extraTimeCost: _toInt(json['extraTimeCost']),
        includedKm: _toInt(json['includedKm']),
        extraDistanceKm: _toInt(json['extraDistanceKm']),
        extraDistanceCost: _toInt(json['extraDistanceCost']),
        totalRentalCost: _toInt(json['totalRentalCost']),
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

// User Model

class UserId {
  dynamic phoneOtp;
  String? id;
  String? name;
  int? phone;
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
  String? image;
  String? userIdId;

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
    this.image,
    this.userIdId,
  });

  factory UserId.fromJson(Map<String, dynamic> json) => UserId(
    phoneOtp: json['phoneOtp'],
    id: _toStringValue(json['_id']),
    name: _toStringValue(json['name']),
    phone: _toInt(json['phone']),
    email: _toStringValue(json['email']),
    isCancelledAnyOrder: _toBool(json['isCancelledAnyOrder']),
    disable: _toBool(json['disable']),
    referralRewardClaimed: _toBool(json['referralRewardClaimed']),
    referredBy: json['referredBy'],
    createdAt: _toDateTime(json['createdAt']),
    updatedAt: _toDateTime(json['updatedAt']),
    referralCode: _toStringValue(json['referralCode']),
    v: _toInt(json['__v']),
    gender: _toStringValue(json['gender']),
    image: _toStringValue(json['image']),
    userIdId: _toStringValue(json['id']),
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
    'image': image,
    'id': userIdId,
  };
}

// Vehicle Model

class VehicleId {
  String? id;
  String? vehicleName;
  String? vehicleNumber;
  String? vehicleType;
  String? vehicleSubType;
  String? vehicleColor;
  String? vehicleModel;
  int? vehicleYear;
  int? vehicleCapacity;
  String? vehicleStatus;
  String? vehicleNumberImage;
  String? rcImage;
  String? vehicleInsuraneImage;
  String? driverId;
  String? createdBy;
  String? createdByModel;
  bool? disable;
  String? verificationStatus;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  VehicleId({
    this.id,
    this.vehicleName,
    this.vehicleNumber,
    this.vehicleType,
    this.vehicleSubType,
    this.vehicleColor,
    this.vehicleModel,
    this.vehicleYear,
    this.vehicleCapacity,
    this.vehicleStatus,
    this.vehicleNumberImage,
    this.rcImage,
    this.vehicleInsuraneImage,
    this.driverId,
    this.createdBy,
    this.createdByModel,
    this.disable,
    this.verificationStatus,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory VehicleId.fromJson(Map<String, dynamic> json) => VehicleId(
    id: _toStringValue(json['_id']),
    vehicleName: _toStringValue(json['vehicleName']),
    vehicleNumber: _toStringValue(json['vehicleNumber']),
    vehicleType: _toStringValue(json['vehicleType']),
    vehicleSubType: _toStringValue(json['vehicleSubType']),
    vehicleColor: _toStringValue(json['vehicleColor']),
    vehicleModel: _toStringValue(json['vehicleModel']),
    vehicleYear: _toInt(json['vehicleYear']),
    vehicleCapacity: _toInt(json['vehicleCapacity']),
    vehicleStatus: _toStringValue(json['vehicleStatus']),
    vehicleNumberImage: _toStringValue(json['vehicleNumberImage']),
    rcImage: _toStringValue(json['rcImage']),
    vehicleInsuraneImage: _toStringValue(json['vehicleInsuraneImage']),
    driverId: _toStringValue(json['driverId']),
    createdBy: _toStringValue(json['createdBy']),
    createdByModel: _toStringValue(json['createdByModel']),
    disable: _toBool(json['disable']),
    verificationStatus: _toStringValue(json['verificationStatus']),
    createdAt: _toDateTime(json['createdAt']),
    updatedAt: _toDateTime(json['updatedAt']),
    v: _toInt(json['__v']),
  );

  Map<String, dynamic> toJson() => {
    '_id': id,
    'vehicleName': vehicleName,
    'vehicleNumber': vehicleNumber,
    'vehicleType': vehicleType,
    'vehicleSubType': vehicleSubType,
    'vehicleColor': vehicleColor,
    'vehicleModel': vehicleModel,
    'vehicleYear': vehicleYear,
    'vehicleCapacity': vehicleCapacity,
    'vehicleStatus': vehicleStatus,
    'vehicleNumberImage': vehicleNumberImage,
    'rcImage': rcImage,
    'vehicleInsuraneImage': vehicleInsuraneImage,
    'driverId': driverId,
    'createdBy': createdBy,
    'createdByModel': createdByModel,
    'disable': disable,
    'verificationStatus': verificationStatus,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
    '__v': v,
  };
}

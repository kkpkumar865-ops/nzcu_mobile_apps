DateTime? _safeParseDate(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;

  return DateTime.tryParse(value.toString());
}

String? _safeParseString(dynamic value) {
  if (value == null) return null;
  return value.toString();
}

int? _safeParseInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();

  return int.tryParse(value.toString()) ??
      double.tryParse(value.toString())?.toInt();
}

double? _safeParseDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();

  return double.tryParse(value.toString());
}

bool? _safeParseBool(dynamic value) {
  if (value == null) return null;
  if (value is bool) return value;
  if (value is num) return value != 0;

  switch (value.toString().toLowerCase().trim()) {
    case 'true':
    case '1':
    case 'yes':
      return true;
    case 'false':
    case '0':
    case 'no':
      return false;
    default:
      return null;
  }
}

Map<String, dynamic>? _safeParseMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;

  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }

  return null;
}

class DriverIdResponse {
  bool? success;
  String? message;
  Driver? driver;

  DriverIdResponse({this.success, this.message, this.driver});

  factory DriverIdResponse.fromJson(Map<String, dynamic> json) {
    final driverJson = _safeParseMap(json['driver']);

    return DriverIdResponse(
      success: _safeParseBool(json['success']),
      message: _safeParseString(json['message']),
      driver: driverJson != null ? Driver.fromJson(driverJson) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'success': success, 'message': message, 'driver': driver?.toJson()};
  }
}

class Driver {
  dynamic phoneOtp;
  String? id;
  String? phone;
  bool? startDuty;
  double? rating;
  String? verificationStatus;
  bool? isCancelledAnyOrder;
  bool? disable;
  bool? isProfileCompleted;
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
  String? imageVerificationStatus;
  String? preference;
  int? platformCommission;
  FleetId? fleetId;
  String? commissionCityId;
  DateTime? lastCommissionCityUpdate;
  String? gender;
  DateTime? dateOfBirth;
  int? totalRating;
  Vehicle? vehicle;
  String? driverId;
  String? vehicleMapImage;

  Driver({
    this.phoneOtp,
    this.id,
    this.phone,
    this.startDuty,
    this.rating,
    this.verificationStatus,
    this.isCancelledAnyOrder,
    this.disable,
    this.isProfileCompleted,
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
    this.imageVerificationStatus,
    this.preference,
    this.platformCommission,
    this.fleetId,
    this.commissionCityId,
    this.lastCommissionCityUpdate,
    this.gender,
    this.dateOfBirth,
    this.totalRating,
    this.vehicle,
    this.driverId,
    this.vehicleMapImage,
  });

  factory Driver.fromJson(Map<String, dynamic> json) {
    final fleetJson = _safeParseMap(json['fleetId']);
    final vehicleJson = _safeParseMap(json['vehicle']);

    return Driver(
      phoneOtp: json['phoneOtp'],
      id: _safeParseString(json['_id']),
      phone: _safeParseString(json['phone']),
      startDuty: _safeParseBool(json['startDuty']),
      rating: _safeParseDouble(json['rating']),
      verificationStatus: _safeParseString(json['verificationStatus']),
      isCancelledAnyOrder: _safeParseBool(json['isCancelledAnyOrder']),
      disable: _safeParseBool(json['disable']),
      isProfileCompleted: _safeParseBool(json['isProfileCompleted']),
      createdAt: _safeParseDate(json['createdAt']),
      updatedAt: _safeParseDate(json['updatedAt']),
      v: _safeParseInt(json['__v']),
      dlImage: _safeParseString(json['DLImage']),
      panImage: _safeParseString(json['PANImage']),
      aadharImageBack: _safeParseString(json['aadharImageBack']),
      aadharImageFront: _safeParseString(json['aadharImageFront']),
      aadharNumber: _safeParseString(json['aadharNumber']),
      email: _safeParseString(json['email']),
      name: _safeParseString(json['name']),
      panNumber: _safeParseString(json['panNumber']),
      image: _safeParseString(json['image']),
      imageVerificationStatus: _safeParseString(
        json['imageVerificationStatus'],
      ),
      preference: _safeParseString(json['preference']),
      platformCommission: _safeParseInt(json['platformCommission']),
      fleetId: fleetJson != null ? FleetId.fromJson(fleetJson) : null,
      commissionCityId: _safeParseString(json['commissionCityId']),
      lastCommissionCityUpdate: _safeParseDate(
        json['lastCommissionCityUpdate'],
      ),
      gender: _safeParseString(json['gender']),
      dateOfBirth: _safeParseDate(json['dateOfBirth']),
      totalRating: _safeParseInt(json['totalRating']),
      vehicle: vehicleJson != null ? Vehicle.fromJson(vehicleJson) : null,
      driverId: _safeParseString(json['driverId']),
      vehicleMapImage: _safeParseString(json['vehicleMapImage']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'phoneOtp': phoneOtp,
      '_id': id,
      'phone': phone,
      'startDuty': startDuty,
      'rating': rating,
      'verificationStatus': verificationStatus,
      'isCancelledAnyOrder': isCancelledAnyOrder,
      'disable': disable,
      'isProfileCompleted': isProfileCompleted,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      '__v': v,
      'DLImage': dlImage,
      'PANImage': panImage,
      'aadharImageBack': aadharImageBack,
      'aadharImageFront': aadharImageFront,
      'aadharNumber': aadharNumber,
      'email': email,
      'name': name,
      'panNumber': panNumber,
      'image': image,
      'imageVerificationStatus': imageVerificationStatus,
      'preference': preference,
      'platformCommission': platformCommission,
      'fleetId': fleetId?.toJson(),
      'commissionCityId': commissionCityId,
      'lastCommissionCityUpdate': lastCommissionCityUpdate?.toIso8601String(),
      'gender': gender,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'totalRating': totalRating,
      'vehicle': vehicle?.toJson(),
      'driverId': driverId,
      'vehicleMapImage': vehicleMapImage,
    };
  }
}

class FleetId {
  dynamic phoneOtp;
  String? id;
  String? name;
  String? phone;
  String? email;
  bool? disable;
  int? driverCommision;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  FleetId({
    this.phoneOtp,
    this.id,
    this.name,
    this.phone,
    this.email,
    this.disable,
    this.driverCommision,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory FleetId.fromJson(Map<String, dynamic> json) {
    return FleetId(
      phoneOtp: json['phoneOtp'],
      id: _safeParseString(json['_id']),
      name: _safeParseString(json['name']),
      phone: _safeParseString(json['phone']),
      email: _safeParseString(json['email']),
      disable: _safeParseBool(json['disable']),
      driverCommision: _safeParseInt(json['driverCommision']),
      createdAt: _safeParseDate(json['createdAt']),
      updatedAt: _safeParseDate(json['updatedAt']),
      v: _safeParseInt(json['__v']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'phoneOtp': phoneOtp,
      '_id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'disable': disable,
      'driverCommision': driverCommision,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      '__v': v,
    };
  }
}

class Vehicle {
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
  String? driverId;
  String? createdBy;
  String? createdByModel;
  bool? disable;
  String? verificationStatus;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  Vehicle({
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
    this.driverId,
    this.createdBy,
    this.createdByModel,
    this.disable,
    this.verificationStatus,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: _safeParseString(json['_id']),
      vehicleName: _safeParseString(json['vehicleName']),
      vehicleNumber: _safeParseString(json['vehicleNumber']),
      vehicleType: _safeParseString(json['vehicleType']),
      vehicleSubType: _safeParseString(json['vehicleSubType']),
      vehicleColor: _safeParseString(json['vehicleColor']),
      vehicleModel: _safeParseString(json['vehicleModel']),
      vehicleYear: _safeParseInt(json['vehicleYear']),
      vehicleCapacity: _safeParseInt(json['vehicleCapacity']),
      vehicleStatus: _safeParseString(json['vehicleStatus']),
      driverId: _safeParseString(json['driverId']),
      createdBy: _safeParseString(json['createdBy']),
      createdByModel: _safeParseString(json['createdByModel']),
      disable: _safeParseBool(json['disable']),
      verificationStatus: _safeParseString(json['verificationStatus']),
      createdAt: _safeParseDate(json['createdAt']),
      updatedAt: _safeParseDate(json['updatedAt']),
      v: _safeParseInt(json['__v']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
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
}

/// Common JSON parsing helpers
String? _asString(dynamic value) {
  return value?.toString();
}

bool? _asBool(dynamic value) {
  return value is bool ? value : null;
}

int? _asInt(dynamic value) {
  return value is num ? value.toInt() : int.tryParse(value?.toString() ?? '');
}

double? _asDouble(dynamic value) {
  return value is num
      ? value.toDouble()
      : double.tryParse(value?.toString() ?? '');
}

DateTime? _asDate(dynamic value) {
  if (value == null || value.toString().isEmpty) return null;
  return DateTime.tryParse(value.toString());
}

Map<String, dynamic>? _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}

List<dynamic> _asList(dynamic value) {
  return value is List ? value : [];
}

/// Ride History Response
class RideHistoryResponse {
  bool? success;
  List<Datum>? data;
  Pagination? pagination;
  String? message;

  RideHistoryResponse({this.success, this.data, this.pagination, this.message});

  factory RideHistoryResponse.fromJson(Map<String, dynamic> json) {
    final paginationData = _asMap(json['pagination']);

    return RideHistoryResponse(
      success: _asBool(json['success']),
      message: _asString(json['message']),
      data: _asList(json['data'])
          .map(_asMap)
          .whereType<Map<String, dynamic>>()
          .map(Datum.fromJson)
          .toList(),
      pagination: paginationData != null
          ? Pagination.fromJson(paginationData)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'data': data?.map((e) => e.toJson()).toList() ?? [],
      'pagination': pagination?.toJson(),
      'message': message,
    };
  }
}

/// Ride Details
class Datum {
  String? id;
  UserId? userId;
  VehicleTypeObj? vehicleType;
  VehicleSubTypeObj? vehicleSubType;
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
  RentalBillingDetails? rentalBillingDetails;
  List<dynamic>? rejectedByDrivers;
  List<String>? notifiedDrivers;
  dynamic promoCodeId;
  dynamic cityId;
  bool? isScheduled;
  dynamic scheduledStartTime;
  dynamic scheduledSearchStartTime;
  List<CancellationHistory>? cancellationHistory;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  DriverId? driverId;
  String? rideOtp;
  VehicleId? vehicleId;
  String? cancellationReason;
  Ratings? ratings;
  DriverRelation? driverRelation;

  Datum({
    this.id,
    this.userId,
    this.vehicleType,
    this.vehicleSubType,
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
    this.rentalBillingDetails,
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
    this.vehicleId,
    this.cancellationReason,
    this.ratings,
    this.driverRelation,
  });

  factory Datum.fromJson(Map<String, dynamic> json) {
    final user = _asMap(json['userId']);
    final vehicleTypeData = _asMap(json['vehicleType']);
    final vehicleSubTypeData = _asMap(json['vehicleSubType']);
    final start = _asMap(json['startLocation']);
    final end = _asMap(json['endLocation']);
    final billing = _asMap(json['rentalBillingDetails']);
    final driver = _asMap(json['driverId']);
    final vehicle = _asMap(json['vehicleId']);
    final rating = _asMap(json['ratings']);
    final relation = _asMap(json['driverRelation']);

    return Datum(
      id: _asString(json['_id']),
      userId: user != null ? UserId.fromJson(user) : null,
      vehicleType: vehicleTypeData != null
          ? VehicleTypeObj.fromJson(vehicleTypeData)
          : null,
      vehicleSubType: vehicleSubTypeData != null
          ? VehicleSubTypeObj.fromJson(vehicleSubTypeData)
          : null,
      otpVerified: _asBool(json['otpVerified']),
      orderStatus: _asString(json['orderStatus']),
      startLocation: start != null ? Location.fromJson(start) : null,
      endLocation: end != null ? Location.fromJson(end) : null,
      distance: _asDouble(json['distance']),
      duration: _asInt(json['duration']),
      weather: _asString(json['weather']),
      traffic: _asString(json['traffic']),
      totalFare: _asInt(json['totalFare']),
      paymentMethod: _asString(json['paymentMethod']),
      orderType: _asString(json['orderType']),
      rentalPackageId: json['rentalPackageId'],
      rentalStartTime: json['rentalStartTime'],
      rentalEndTime: json['rentalEndTime'],
      bookedDurationHours: json['bookedDurationHours'],
      actualDurationMinutes: json['actualDurationMinutes'],
      totalDistanceKm: json['totalDistanceKm'],
      rentalMetrics: json['rentalMetrics'],
      rentalBillingDetails: billing != null
          ? RentalBillingDetails.fromJson(billing)
          : null,
      rejectedByDrivers: _asList(json['rejectedByDrivers']),
      notifiedDrivers: _asList(
        json['notifiedDrivers'],
      ).map(_asString).whereType<String>().toList(),
      promoCodeId: json['promoCodeId'],
      cityId: json['cityId'],
      isScheduled: _asBool(json['isScheduled']),
      scheduledStartTime: json['scheduledStartTime'],
      scheduledSearchStartTime: json['scheduledSearchStartTime'],
      cancellationHistory: _asList(json['cancellationHistory'])
          .map(_asMap)
          .whereType<Map<String, dynamic>>()
          .map(CancellationHistory.fromJson)
          .toList(),
      createdAt: _asDate(json['createdAt']),
      updatedAt: _asDate(json['updatedAt']),
      v: _asInt(json['__v']),
      driverId: driver != null ? DriverId.fromJson(driver) : null,
      rideOtp: _asString(json['rideOtp']),
      vehicleId: vehicle != null ? VehicleId.fromJson(vehicle) : null,
      cancellationReason: _asString(json['cancellationReason']),
      ratings: rating != null ? Ratings.fromJson(rating) : null,
      driverRelation: relation != null
          ? DriverRelation.fromJson(relation)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId?.toJson(),
      'vehicleType': vehicleType?.toJson(),
      'vehicleSubType': vehicleSubType?.toJson(),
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
      'rentalBillingDetails': rentalBillingDetails?.toJson(),
      'rejectedByDrivers': rejectedByDrivers ?? [],
      'notifiedDrivers': notifiedDrivers ?? [],
      'promoCodeId': promoCodeId,
      'cityId': cityId,
      'isScheduled': isScheduled,
      'scheduledStartTime': scheduledStartTime,
      'scheduledSearchStartTime': scheduledSearchStartTime,
      'cancellationHistory':
          cancellationHistory?.map((e) => e.toJson()).toList() ?? [],
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      '__v': v,
      'driverId': driverId?.toJson(),
      'rideOtp': rideOtp,
      'vehicleId': vehicleId?.toJson(),
      'cancellationReason': cancellationReason,
      'ratings': ratings?.toJson(),
      'driverRelation': driverRelation?.toJson(),
    };
  }
}

/// Cancellation History
class CancellationHistory {
  String? cancelledBy;
  String? driverId;
  String? vehicleId;
  DateTime? cancelledAt;
  String? statusAtCancellation;
  String? id;

  CancellationHistory({
    this.cancelledBy,
    this.driverId,
    this.vehicleId,
    this.cancelledAt,
    this.statusAtCancellation,
    this.id,
  });

  factory CancellationHistory.fromJson(Map<String, dynamic> json) {
    return CancellationHistory(
      cancelledBy: _asString(json['cancelledBy']),
      driverId: _asString(json['driverId']),
      vehicleId: _asString(json['vehicleId']),
      cancelledAt: _asDate(json['cancelledAt']),
      statusAtCancellation: _asString(json['statusAtCancellation']),
      id: _asString(json['_id']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cancelledBy': cancelledBy,
      'driverId': driverId,
      'vehicleId': vehicleId,
      'cancelledAt': cancelledAt?.toIso8601String(),
      'statusAtCancellation': statusAtCancellation,
      '_id': id,
    };
  }
}

/// Vehicle Details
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

  factory VehicleId.fromJson(Map<String, dynamic> json) {
    return VehicleId(
      id: _asString(json['_id']),
      vehicleName: _asString(json['vehicleName']),
      vehicleNumber: _asString(json['vehicleNumber']),
      vehicleType: _asString(json['vehicleType']),
      vehicleSubType: _asString(json['vehicleSubType']),
      vehicleColor: _asString(json['vehicleColor']),
      vehicleModel: _asString(json['vehicleModel']),
      vehicleYear: _asInt(json['vehicleYear']),
      vehicleCapacity: _asInt(json['vehicleCapacity']),
      vehicleStatus: _asString(json['vehicleStatus']),
      vehicleNumberImage: _asString(json['vehicleNumberImage']),
      rcImage: _asString(json['rcImage']),
      vehicleInsuraneImage: _asString(json['vehicleInsuraneImage']),
      driverId: _asString(json['driverId']),
      createdBy: _asString(json['createdBy']),
      createdByModel: _asString(json['createdByModel']),
      disable: _asBool(json['disable']),
      verificationStatus: _asString(json['verificationStatus']),
      createdAt: _asDate(json['createdAt']),
      updatedAt: _asDate(json['updatedAt']),
      v: _asInt(json['__v']),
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
}

/// Driver Details
class DriverId {
  String? id;
  String? phone;
  String? gender;
  dynamic phoneOtp;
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
  String? dateOfBirth;

  DriverId({
    this.id,
    this.phone,
    this.gender,
    this.phoneOtp,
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
  });

  factory DriverId.fromJson(Map<String, dynamic> json) {
    return DriverId(
      id: _asString(json['_id']),
      phone: _asString(json['phone']),
      gender: _asString(json['gender']),
      phoneOtp: json['phoneOtp'],
      imageVerificationStatus: _asString(json['imageVerificationStatus']),
      startDuty: _asBool(json['startDuty']),
      rating: _asDouble(json['rating']),
      verificationStatus: _asString(json['verificationStatus']),
      isCancelledAnyOrder: _asBool(json['isCancelledAnyOrder']),
      disable: _asBool(json['disable']),
      isProfileCompleted: _asBool(json['isProfileCompleted']),
      preference: _asString(json['preference']),
      totalRating: _asInt(json['totalRating']),
      createdAt: _asDate(json['createdAt']),
      updatedAt: _asDate(json['updatedAt']),
      v: _asInt(json['__v']),
      dlImage: _asString(json['DLImage']),
      panImage: _asString(json['PANImage']),
      aadharImageBack: _asString(json['aadharImageBack']),
      aadharImageFront: _asString(json['aadharImageFront']),
      email: _asString(json['email']),
      name: _asString(json['name']),
      image: _asString(json['image']),
      dateOfBirth: _asString(json['dateOfBirth']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'phone': phone,
      'gender': gender,
      'phoneOtp': phoneOtp,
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
      'DLImage': dlImage,
      'PANImage': panImage,
      'aadharImageBack': aadharImageBack,
      'aadharImageFront': aadharImageFront,
      'email': email,
      'name': name,
      'image': image,
      'dateOfBirth': dateOfBirth,
    };
  }
}

/// Driver Relation
class DriverRelation {
  bool? isCurrentDriver;
  bool? didCancel;
  CancellationHistory? cancellationDetails;

  DriverRelation({
    this.isCurrentDriver,
    this.didCancel,
    this.cancellationDetails,
  });

  factory DriverRelation.fromJson(Map<String, dynamic> json) {
    final details = _asMap(json['cancellationDetails']);

    return DriverRelation(
      isCurrentDriver: _asBool(json['isCurrentDriver']),
      didCancel: _asBool(json['didCancel']),
      cancellationDetails: details != null
          ? CancellationHistory.fromJson(details)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isCurrentDriver': isCurrentDriver,
      'didCancel': didCancel,
      'cancellationDetails': cancellationDetails?.toJson(),
    };
  }
}

/// Location Details
class Location {
  String? address;
  String? type;
  List<double>? coordinates;

  Location({this.address, this.type, this.coordinates});

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      address: _asString(json['address']),
      type: _asString(json['type']),
      coordinates: _asList(
        json['coordinates'],
      ).map(_asDouble).whereType<double>().toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'address': address, 'type': type, 'coordinates': coordinates ?? []};
  }
}

/// Ratings
class Ratings {
  String? id;
  String? userId;
  String? orderId;
  int? v;
  DateTime? createdAt;
  String? driverId;
  String? expreienceType;
  String? exprerienceDescription;
  int? rating;
  DateTime? updatedAt;

  Ratings({
    this.id,
    this.userId,
    this.orderId,
    this.v,
    this.createdAt,
    this.driverId,
    this.expreienceType,
    this.exprerienceDescription,
    this.rating,
    this.updatedAt,
  });

  factory Ratings.fromJson(Map<String, dynamic> json) {
    return Ratings(
      id: _asString(json['_id']),
      userId: _asString(json['userId']),
      orderId: _asString(json['orderId']),
      v: _asInt(json['__v']),
      createdAt: _asDate(json['createdAt']),
      driverId: _asString(json['driverId']),
      expreienceType: _asString(json['expreienceType']),
      exprerienceDescription: _asString(json['exprerienceDescription']),
      rating: _asInt(json['rating']),
      updatedAt: _asDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'orderId': orderId,
      '__v': v,
      'createdAt': createdAt?.toIso8601String(),
      'driverId': driverId,
      'expreienceType': expreienceType,
      'exprerienceDescription': exprerienceDescription,
      'rating': rating,
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}

/// Rental Billing Details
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

  factory RentalBillingDetails.fromJson(Map<String, dynamic> json) {
    return RentalBillingDetails(
      basePackageCost: _asInt(json['basePackageCost']),
      extraTimeMinutes: _asInt(json['extraTimeMinutes']),
      extraTimeCost: _asInt(json['extraTimeCost']),
      includedKm: _asInt(json['includedKm']),
      extraDistanceKm: _asInt(json['extraDistanceKm']),
      extraDistanceCost: _asInt(json['extraDistanceCost']),
      totalRentalCost: _asInt(json['totalRentalCost']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'basePackageCost': basePackageCost,
      'extraTimeMinutes': extraTimeMinutes,
      'extraTimeCost': extraTimeCost,
      'includedKm': includedKm,
      'extraDistanceKm': extraDistanceKm,
      'extraDistanceCost': extraDistanceCost,
      'totalRentalCost': totalRentalCost,
    };
  }
}

/// User Details
class UserId {
  String? id;
  String? name;
  String? phone;
  String? email;
  dynamic phoneOtp;
  bool? isCancelledAnyOrder;
  bool? disable;
  bool? referralRewardClaimed;
  dynamic referredBy;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? referralCode;
  int? v;
  String? gender;
  String? dateOfBirth;
  String? image;

  UserId({
    this.id,
    this.name,
    this.phone,
    this.email,
    this.phoneOtp,
    this.isCancelledAnyOrder,
    this.disable,
    this.referralRewardClaimed,
    this.referredBy,
    this.createdAt,
    this.updatedAt,
    this.referralCode,
    this.v,
    this.gender,
    this.dateOfBirth,
    this.image,
  });

  factory UserId.fromJson(Map<String, dynamic> json) {
    return UserId(
      id: _asString(json['_id']),
      name: _asString(json['name']),
      phone: _asString(json['phone']),
      email: _asString(json['email']),
      phoneOtp: json['phoneOtp'],
      isCancelledAnyOrder: _asBool(json['isCancelledAnyOrder']),
      disable: _asBool(json['disable']),
      referralRewardClaimed: _asBool(json['referralRewardClaimed']),
      referredBy: json['referredBy'],
      createdAt: _asDate(json['createdAt']),
      updatedAt: _asDate(json['updatedAt']),
      referralCode: _asString(json['referralCode']),
      v: _asInt(json['__v']),
      gender: _asString(json['gender']),
      dateOfBirth: _asString(json['dateOfBirth']),
      image: _asString(json['image']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'phoneOtp': phoneOtp,
      'isCancelledAnyOrder': isCancelledAnyOrder,
      'disable': disable,
      'referralRewardClaimed': referralRewardClaimed,
      'referredBy': referredBy,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'referralCode': referralCode,
      '__v': v,
      'gender': gender,
      'dateOfBirth': dateOfBirth,
      'image': image,
    };
  }
}

/// Pagination
class Pagination {
  int? page;
  int? limit;
  int? total;
  int? pages;

  Pagination({this.page, this.limit, this.total, this.pages});

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      page: _asInt(json['page']),
      limit: _asInt(json['limit']),
      total: _asInt(json['total']),
      pages: _asInt(json['pages']),
    );
  }

  Map<String, dynamic> toJson() {
    return {'page': page, 'limit': limit, 'total': total, 'pages': pages};
  }
}

/// Vehicle Type
class VehicleTypeObj {
  String? id;
  String? name;

  VehicleTypeObj({this.id, this.name});

  factory VehicleTypeObj.fromJson(Map<String, dynamic> json) {
    return VehicleTypeObj(
      id: _asString(json['_id']),
      name: _asString(json['name']),
    );
  }

  Map<String, dynamic> toJson() {
    return {'_id': id, 'name': name};
  }
}

/// Vehicle Sub Type
class VehicleSubTypeObj {
  String? id;
  String? name;
  String? image;

  VehicleSubTypeObj({this.id, this.name, this.image});

  factory VehicleSubTypeObj.fromJson(Map<String, dynamic> json) {
    return VehicleSubTypeObj(
      id: _asString(json['_id']),
      name: _asString(json['name']),
      image: _asString(json['image']),
    );
  }

  Map<String, dynamic> toJson() {
    return {'_id': id, 'name': name, 'image': image};
  }
}

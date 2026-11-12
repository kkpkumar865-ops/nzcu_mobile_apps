double _safeParseDouble(dynamic value) {
  if (value is num) return value.toDouble();

  if (value is String) {
    return double.tryParse(value.trim()) ?? 0.0;
  }

  return 0.0;
}

int _safeParseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();

  if (value is String) {
    final parsed = num.tryParse(value.trim());
    return parsed?.toInt() ?? 0;
  }

  return 0;
}

bool? _safeParseBool(dynamic value) {
  if (value is bool) return value;

  if (value is String) {
    switch (value.toLowerCase().trim()) {
      case 'true':
      case '1':
        return true;
      case 'false':
      case '0':
        return false;
    }
  }

  if (value is num) {
    if (value == 1) return true;
    if (value == 0) return false;
  }

  return null;
}

DateTime? _safeParseDate(dynamic value) {
  if (value == null) return null;

  return DateTime.tryParse(value.toString());
}

Map<String, dynamic>? _safeParseMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;

  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }

  return null;
}

List<dynamic>? _safeParseList(dynamic value) {
  if (value is List) return List<dynamic>.from(value);

  return null;
}

List<String>? _safeParseStringList(dynamic value) {
  if (value is! List) return null;

  return value.map((item) => item.toString()).toList();
}

// --------------------------------------------------
// CHAT RESPONSE
// --------------------------------------------------

class ChatResponse {
  bool? success;
  Data? data;

  ChatResponse({this.success, this.data});

  factory ChatResponse.fromJson(Map<String, dynamic> json) {
    final data = _safeParseMap(json['data']);

    return ChatResponse(
      success: _safeParseBool(json['success']),
      data: data != null ? Data.fromJson(data) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'success': success, 'data': data?.toJson()};
  }
}

// --------------------------------------------------
// DATA
// --------------------------------------------------

class Data {
  UnreadCount? unreadCount;
  String? id;
  Ride? rideId;
  User? riderId;
  User? driverId;
  String? status;
  List<dynamic>? readStatus;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  Data({
    this.unreadCount,
    this.id,
    this.rideId,
    this.riderId,
    this.driverId,
    this.status,
    this.readStatus,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory Data.fromJson(Map<String, dynamic> json) {
    final unreadData = _safeParseMap(json['unreadCount']);
    final rideData = _safeParseMap(json['rideId']);
    final riderData = _safeParseMap(json['riderId']);
    final driverData = _safeParseMap(json['driverId']);

    return Data(
      unreadCount: unreadData != null ? UnreadCount.fromJson(unreadData) : null,
      id: json['_id']?.toString(),
      rideId: rideData != null ? Ride.fromJson(rideData) : null,
      riderId: riderData != null ? User.fromJson(riderData) : null,
      driverId: driverData != null ? User.fromJson(driverData) : null,
      status: json['status']?.toString(),
      readStatus: _safeParseList(json['readStatus']),
      createdAt: _safeParseDate(json['createdAt']),
      updatedAt: _safeParseDate(json['updatedAt']),
      v: _safeParseInt(json['__v']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'unreadCount': unreadCount?.toJson(),
      '_id': id,
      'rideId': rideId?.toJson(),
      'riderId': riderId?.toJson(),
      'driverId': driverId?.toJson(),
      'status': status,
      'readStatus': readStatus,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      '__v': v,
    };
  }
}

// --------------------------------------------------
// UNREAD COUNT
// --------------------------------------------------

class UnreadCount {
  int? rider;
  int? driver;

  UnreadCount({this.rider, this.driver});

  factory UnreadCount.fromJson(Map<String, dynamic> json) {
    return UnreadCount(
      rider: _safeParseInt(json['rider']),
      driver: _safeParseInt(json['driver']),
    );
  }

  Map<String, dynamic> toJson() {
    return {'rider': rider, 'driver': driver};
  }
}

// --------------------------------------------------
// RIDE
// --------------------------------------------------

class Ride {
  Location? startLocation;
  Location? endLocation;
  RentalBillingDetails? rentalBillingDetails;
  String? id;
  String? userId;
  String? vehicleType;
  bool? otpVerified;
  String? orderStatus;
  double? distance;
  int? duration;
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
  List<dynamic>? rejectedByDrivers;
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
  String? driverId;
  String? rideOtp;

  Ride({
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
  });

  factory Ride.fromJson(Map<String, dynamic> json) {
    final startData = _safeParseMap(json['startLocation']);
    final endData = _safeParseMap(json['endLocation']);
    final billingData = _safeParseMap(json['rentalBillingDetails']);

    return Ride(
      startLocation: startData != null ? Location.fromJson(startData) : null,
      endLocation: endData != null ? Location.fromJson(endData) : null,
      rentalBillingDetails: billingData != null
          ? RentalBillingDetails.fromJson(billingData)
          : null,
      id: json['_id']?.toString(),
      userId: json['userId']?.toString(),
      vehicleType: json['vehicleType']?.toString(),
      otpVerified: _safeParseBool(json['otpVerified']),
      orderStatus: json['orderStatus']?.toString(),
      distance: _safeParseDouble(json['distance']),
      duration: _safeParseInt(json['duration']),
      totalFare: _safeParseInt(json['totalFare']),
      paymentMethod: json['paymentMethod']?.toString(),
      orderType: json['orderType']?.toString(),
      rentalPackageId: json['rentalPackageId'],
      rentalStartTime: json['rentalStartTime'],
      rentalEndTime: json['rentalEndTime'],
      bookedDurationHours: json['bookedDurationHours'],
      actualDurationMinutes: json['actualDurationMinutes'],
      totalDistanceKm: json['totalDistanceKm'],
      rentalMetrics: json['rentalMetrics'],
      rejectedByDrivers: _safeParseList(json['rejectedByDrivers']),
      notifiedDrivers: _safeParseStringList(json['notifiedDrivers']),
      promoCodeId: json['promoCodeId'],
      cityId: json['cityId'],
      isScheduled: _safeParseBool(json['isScheduled']),
      scheduledStartTime: json['scheduledStartTime'],
      scheduledSearchStartTime: json['scheduledSearchStartTime'],
      cancellationHistory: _safeParseList(json['cancellationHistory']),
      createdAt: _safeParseDate(json['createdAt']),
      updatedAt: _safeParseDate(json['updatedAt']),
      v: _safeParseInt(json['__v']),
      driverId: json['driverId']?.toString(),
      rideOtp: json['rideOtp']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'startLocation': startLocation?.toJson(),
      'endLocation': endLocation?.toJson(),
      'rentalBillingDetails': rentalBillingDetails?.toJson(),
      '_id': id,
      'userId': userId,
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
      'rejectedByDrivers': rejectedByDrivers,
      'notifiedDrivers': notifiedDrivers,
      'promoCodeId': promoCodeId,
      'cityId': cityId,
      'isScheduled': isScheduled,
      'scheduledStartTime': scheduledStartTime,
      'scheduledSearchStartTime': scheduledSearchStartTime,
      'cancellationHistory': cancellationHistory,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      '__v': v,
      'driverId': driverId,
      'rideOtp': rideOtp,
    };
  }
}

// --------------------------------------------------
// LOCATION
// --------------------------------------------------

class Location {
  String? address;
  String? type;
  List<double>? coordinates;

  Location({this.address, this.type, this.coordinates});

  factory Location.fromJson(Map<String, dynamic> json) {
    final rawCoordinates = json['coordinates'];

    return Location(
      address: json['address']?.toString(),
      type: json['type']?.toString(),
      coordinates: rawCoordinates is List
          ? rawCoordinates.map(_safeParseDouble).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'address': address, 'type': type, 'coordinates': coordinates};
  }
}

// --------------------------------------------------
// RENTAL BILLING DETAILS
// --------------------------------------------------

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
      basePackageCost: _safeParseInt(json['basePackageCost']),
      extraTimeMinutes: _safeParseInt(json['extraTimeMinutes']),
      extraTimeCost: _safeParseInt(json['extraTimeCost']),
      includedKm: _safeParseInt(json['includedKm']),
      extraDistanceKm: _safeParseInt(json['extraDistanceKm']),
      extraDistanceCost: _safeParseInt(json['extraDistanceCost']),
      totalRentalCost: _safeParseInt(json['totalRentalCost']),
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

// --------------------------------------------------
// USER
// --------------------------------------------------

class User {
  dynamic phoneOtp;
  String? id;
  String? name;
  dynamic phone;
  String? email;
  bool? isCancelledAnyOrder;
  bool? disable;
  bool? referralRewardClaimed;
  dynamic referredBy;
  String? gender;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? referralCode;
  int? v;

  // Driver specific fields.
  String? imageVerificationStatus;
  bool? startDuty;
  double? rating;
  String? verificationStatus;
  bool? isProfileCompleted;
  String? preference;
  int? totalRating;
  String? dLImage;
  String? pANImage;
  String? aadharImageBack;
  String? aadharImageFront;
  String? image;

  User({
    this.phoneOtp,
    this.id,
    this.name,
    this.phone,
    this.email,
    this.isCancelledAnyOrder,
    this.disable,
    this.referralRewardClaimed,
    this.referredBy,
    this.gender,
    this.createdAt,
    this.updatedAt,
    this.referralCode,
    this.v,
    this.imageVerificationStatus,
    this.startDuty,
    this.rating,
    this.verificationStatus,
    this.isProfileCompleted,
    this.preference,
    this.totalRating,
    this.dLImage,
    this.pANImage,
    this.aadharImageBack,
    this.aadharImageFront,
    this.image,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      phoneOtp: json['phoneOtp'],
      id: json['_id']?.toString(),
      name: json['name']?.toString(),
      phone: json['phone'],
      email: json['email']?.toString(),
      isCancelledAnyOrder: _safeParseBool(json['isCancelledAnyOrder']),
      disable: _safeParseBool(json['disable']),
      referralRewardClaimed: _safeParseBool(json['referralRewardClaimed']),
      referredBy: json['referredBy'],
      gender: json['gender']?.toString(),
      createdAt: _safeParseDate(json['createdAt']),
      updatedAt: _safeParseDate(json['updatedAt']),
      referralCode: json['referralCode']?.toString(),
      v: _safeParseInt(json['__v']),
      imageVerificationStatus: json['imageVerificationStatus']?.toString(),
      startDuty: _safeParseBool(json['startDuty']),
      rating: _safeParseDouble(json['rating']),
      verificationStatus: json['verificationStatus']?.toString(),
      isProfileCompleted: _safeParseBool(json['isProfileCompleted']),
      preference: json['preference']?.toString(),
      totalRating: _safeParseInt(json['totalRating']),
      dLImage: json['DLImage']?.toString(),
      pANImage: json['PANImage']?.toString(),
      aadharImageBack: json['aadharImageBack']?.toString(),
      aadharImageFront: json['aadharImageFront']?.toString(),
      image: json['image']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'phoneOtp': phoneOtp,
      '_id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'isCancelledAnyOrder': isCancelledAnyOrder,
      'disable': disable,
      'referralRewardClaimed': referralRewardClaimed,
      'referredBy': referredBy,
      'gender': gender,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'referralCode': referralCode,
      '__v': v,
      'imageVerificationStatus': imageVerificationStatus,
      'startDuty': startDuty,
      'rating': rating,
      'verificationStatus': verificationStatus,
      'isProfileCompleted': isProfileCompleted,
      'preference': preference,
      'totalRating': totalRating,
      'DLImage': dLImage,
      'PANImage': pANImage,
      'aadharImageBack': aadharImageBack,
      'aadharImageFront': aadharImageFront,
      'image': image,
    };
  }
}

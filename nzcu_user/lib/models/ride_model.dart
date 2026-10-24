class RideModel {
  final Map<String, dynamic>? startLocation;
  final Map<String, dynamic>? endLocation;
  final Map<String, dynamic>? rentalBillingDetails;
  final Map<String, dynamic>? waitingChargeDetails;
  final String? id; // Mapped from _id
  final String? userId;
  final String? vehicleType;
  final bool? otpVerified;
  final String? orderStatus;
  final double? distance;
  final int? duration;
  final double? totalFare;
  final String? paymentMethod;
  final String? orderType;
  final String? rideOtp;
  final Map<String, dynamic>? driverId;
  final Map<String, dynamic>? vehicleId;
  final String? createdAt;
  final String? vehicleNumber;

  /// Whether this ride was booked as a scheduled ride.
  final bool isScheduled;

  /// The scheduled start time (ISO 8601), only relevant if [isScheduled] is true.
  final String? scheduledStartTime;

  /// Rental-specific: booked duration in hours.
  final num? bookedDurationHours;

  /// Rental-specific: actual duration the ride lasted in minutes.
  final num? actualDurationMinutes;

  /// Rental-specific: total distance covered in km.
  final double? totalDistanceKm;

  /// Waiting charge amount.
  final double? waitingCharge;

  /// Total waiting time in minutes.
  final double? waitingTimeMinutes;

  /// Promo code discount amount applied to this ride.
  final double? promoCodeDiscount;

  /// Pending due amount for this ride if there's any unpaid balance.
  final double? pendingDue;

  RideModel({
    this.startLocation,
    this.endLocation,
    this.rentalBillingDetails,
    this.waitingChargeDetails,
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
    this.rideOtp,
    this.driverId,
    this.vehicleId,
    this.createdAt,
    this.vehicleNumber,
    this.isScheduled = false,
    this.scheduledStartTime,
    this.bookedDurationHours,
    this.actualDurationMinutes,
    this.totalDistanceKm,
    this.waitingCharge,
    this.waitingTimeMinutes,
    this.promoCodeDiscount,
    this.pendingDue,
  });

  factory RideModel.fromJson(Map<String, dynamic> json) {
    return RideModel(
      startLocation: json['startLocation'],
      endLocation: json['endLocation'],
      rentalBillingDetails: json['rentalBillingDetails'],
      waitingChargeDetails: json['waitingChargeDetails'],
      id: json['_id'] ?? json['id'],
      userId: json['userId'],
      vehicleType: json['vehicleType'] is String
          ? json['vehicleType']
          : json['vehicleType']?['_id'] ??
                (json['vehicleId'] != null
                    ? json['vehicleId']['vehicleType']
                    : null),
      otpVerified: json['otpVerified'],
      orderStatus: json['orderStatus'],
      distance: (json['distance'] as num?)?.toDouble(),
      duration: (json['duration'] as num?)?.toInt(),
      totalFare: (json['totalFare'] as num?)?.toDouble(),
      paymentMethod: json['paymentMethod'],
      orderType: json['orderType'],
      rideOtp: json['rideOtp'],
      driverId: json['driverId'] is Map<String, dynamic>
          ? json['driverId']
          : null,
      vehicleId: json['vehicleId'] is Map<String, dynamic>
          ? json['vehicleId']
          : null,
      createdAt: json['createdAt'],
      vehicleNumber: json['vehicleId'] is Map<String, dynamic>
          ? json['vehicleId']['vehicleNumber']?.toString()
          : json['vehicleNumber']?.toString(),
      isScheduled: json['isScheduled'] == true,
      scheduledStartTime: json['scheduledStartTime'],
      bookedDurationHours: json['bookedDurationHours'] as num?,
      actualDurationMinutes: json['actualDurationMinutes'] as num?,
      totalDistanceKm: (json['totalDistanceKm'] as num?)?.toDouble(),
      waitingCharge: (json['waitingCharge'] as num?)?.toDouble(),
      waitingTimeMinutes: (json['waitingTimeMinutes'] as num?)?.toDouble(),
      promoCodeDiscount: (json['promoCodeDiscount'] as num?)?.toDouble(),
      pendingDue: (json['pendingDue'] as num?)?.toDouble(),
    );
  }

  /// Whether this is a rental ride.
  bool get isRental => orderType == 'Rental';

  /// Effective display label for the order type.
  /// Returns "Schedule" if the ride was scheduled, otherwise the raw [orderType].
  String get displayOrderType {
    if (isScheduled) return 'Schedule';
    return orderType ?? 'Ride';
  }
}

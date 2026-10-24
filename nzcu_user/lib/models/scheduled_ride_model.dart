/// Model for scheduled ride API response
class ScheduledRidesResponse {
  final bool success;
  final List<ScheduledRideModel> data;
  final ScheduledPagination? pagination;
  final String? message;

  ScheduledRidesResponse({
    required this.success,
    required this.data,
    this.pagination,
    this.message,
  });

  factory ScheduledRidesResponse.fromJson(Map<String, dynamic> json) {
    return ScheduledRidesResponse(
      success: json['success'] ?? false,
      data:
          (json['data'] as List<dynamic>?)
              ?.map((e) => ScheduledRideModel.fromJson(e))
              .toList() ??
          [],
      pagination: json['pagination'] != null
          ? ScheduledPagination.fromJson(json['pagination'])
          : null,
      message: json['message'],
    );
  }
}

class ScheduledPagination {
  final int page;
  final int limit;
  final int total;
  final int pages;

  ScheduledPagination({
    required this.page,
    required this.limit,
    required this.total,
    required this.pages,
  });

  factory ScheduledPagination.fromJson(Map<String, dynamic> json) {
    return ScheduledPagination(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 20,
      total: json['total'] ?? 0,
      pages: json['pages'] ?? 1,
    );
  }
}

class ScheduledRideModel {
  final String id;
  final ScheduledLocation? startLocation;
  final ScheduledLocation? endLocation;
  final String? orderStatus;
  final double? distance;
  final int? duration;
  final double? totalFare;
  final String? paymentMethod;
  final String? orderType;
  final bool isScheduled;
  final DateTime? scheduledStartTime;
  final String? createdAt;

  ScheduledRideModel({
    required this.id,
    this.startLocation,
    this.endLocation,
    this.orderStatus,
    this.distance,
    this.duration,
    this.totalFare,
    this.paymentMethod,
    this.orderType,
    this.isScheduled = true,
    this.scheduledStartTime,
    this.createdAt,
  });

  factory ScheduledRideModel.fromJson(Map<String, dynamic> json) {
    return ScheduledRideModel(
      id: json['_id'] ?? json['id'] ?? '',
      startLocation: json['startLocation'] != null
          ? ScheduledLocation.fromJson(json['startLocation'])
          : null,
      endLocation: json['endLocation'] != null
          ? ScheduledLocation.fromJson(json['endLocation'])
          : null,
      orderStatus: json['orderStatus'],
      distance: (json['distance'] as num?)?.toDouble(),
      duration: (json['duration'] as num?)?.toInt(),
      totalFare: (json['totalFare'] as num?)?.toDouble(),
      paymentMethod: json['paymentMethod'],
      orderType: json['orderType'],
      isScheduled: json['isScheduled'] ?? true,
      scheduledStartTime: json['scheduledStartTime'] != null
          ? DateTime.tryParse(json['scheduledStartTime'])
          : null,
      createdAt: json['createdAt'],
    );
  }
}

class ScheduledLocation {
  final String? address;
  final String? type;
  final List<double>? coordinates;

  ScheduledLocation({this.address, this.type, this.coordinates});

  factory ScheduledLocation.fromJson(Map<String, dynamic> json) {
    return ScheduledLocation(
      address: json['address'],
      type: json['type'],
      coordinates: (json['coordinates'] as List<dynamic>?)
          ?.map((e) => (e as num).toDouble())
          .toList(),
    );
  }

  double? get latitude =>
      coordinates != null && coordinates!.isNotEmpty ? coordinates![0] : null;

  double? get longitude =>
      coordinates != null && coordinates!.length > 1 ? coordinates![1] : null;
}

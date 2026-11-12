class HomeModalResponse {
  bool? success;
  String? message;
  Driver? driver;
  DocumentSubmission? documentSubmission;
  TodayStats? todayStats;

  HomeModalResponse({
    this.success,
    this.message,
    this.driver,
    this.documentSubmission,
    this.todayStats,
  });

  factory HomeModalResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>?;

    return HomeModalResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      driver: data?['driver'] is Map<String, dynamic>
          ? Driver.fromJson(data!['driver'] as Map<String, dynamic>)
          : null,
      documentSubmission: data?['documentSubmission'] is Map<String, dynamic>
          ? DocumentSubmission.fromJson(
              data!['documentSubmission'] as Map<String, dynamic>,
            )
          : null,
      todayStats: data?['todayStats'] is Map<String, dynamic>
          ? TodayStats.fromJson(data!['todayStats'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': {
        'driver': driver?.toJson(),
        'documentSubmission': documentSubmission?.toJson(),
        'todayStats': todayStats?.toJson(),
      },
    };
  }
}

class Driver {
  String? id;
  String? name;
  String? image;
  bool? isOnline;
  String? verificationStatus;
  String? imageVerificationStatus;
  bool? willGetOrder;

  Driver({
    this.id,
    this.name,
    this.image,
    this.isOnline,
    this.verificationStatus,
    this.imageVerificationStatus,
    this.willGetOrder,
  });

  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      id: json['id'] as String?,
      name: json['name'] as String?,
      image: json['image'] as String?,
      isOnline: json['isOnline'] as bool?,
      verificationStatus: json['verificationStatus'] as String?,
      imageVerificationStatus: json['imageVerificationStatus'] as String?,
      willGetOrder: json['willGetOrder'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'isOnline': isOnline,
      'verificationStatus': verificationStatus,
      'imageVerificationStatus': imageVerificationStatus,
      'willGetOrder': willGetOrder,
    };
  }
}

class DocumentSubmission {
  bool? isPending;
  String? status;
  String? message;

  DocumentSubmission({this.isPending, this.status, this.message});

  factory DocumentSubmission.fromJson(Map<String, dynamic> json) {
    return DocumentSubmission(
      isPending: json['isPending'] as bool?,
      status: json['status'] as String?,
      message: json['message'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'isPending': isPending, 'status': status, 'message': message};
  }
}

class TodayStats {
  Earnings? earnings;
  Rides? rides;

  TodayStats({this.earnings, this.rides});

  factory TodayStats.fromJson(Map<String, dynamic> json) {
    return TodayStats(
      earnings: json['earnings'] is Map<String, dynamic>
          ? Earnings.fromJson(json['earnings'] as Map<String, dynamic>)
          : null,
      rides: json['rides'] is Map<String, dynamic>
          ? Rides.fromJson(json['rides'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'earnings': earnings?.toJson(), 'rides': rides?.toJson()};
  }
}

class Earnings {
  double? total;
  double? cash;
  double? online;

  Earnings({this.total, this.cash, this.online});

  factory Earnings.fromJson(Map<String, dynamic> json) {
    return Earnings(
      total: (json['total'] as num?)?.toDouble(),
      cash: (json['cash'] as num?)?.toDouble(),
      online: (json['online'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'total': total, 'cash': cash, 'online': online};
  }
}

class Rides {
  int? total;
  int? completed;
  int? cancelled;

  Rides({this.total, this.completed, this.cancelled});

  factory Rides.fromJson(Map<String, dynamic> json) {
    return Rides(
      total: (json['total'] as num?)?.toInt(),
      completed: (json['completed'] as num?)?.toInt(),
      cancelled: (json['cancelled'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'total': total, 'completed': completed, 'cancelled': cancelled};
  }
}

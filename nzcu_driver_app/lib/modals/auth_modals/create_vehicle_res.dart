class CreateVehicleRes {
  final bool? success;
  final String? message;
  final List<Vehicle>? vehicle;

  const CreateVehicleRes({this.success, this.message, this.vehicle});

  factory CreateVehicleRes.fromJson(Map<String, dynamic> json) {
    final vehicleData = json['vehicle'];

    return CreateVehicleRes(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      vehicle: vehicleData is List
          ? vehicleData
                .whereType<Map<String, dynamic>>()
                .map(Vehicle.fromJson)
                .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'vehicle': vehicle?.map((item) => item.toJson()).toList(),
    };
  }
}

class Vehicle {
  final String? id;
  final String? vehicleName;
  final String? vehicleNumber;
  final String? vehicleType;
  final String? vehicleColor;
  final String? vehicleModel;
  final int? vehicleYear;
  final int? vehicleCapacity;
  final String? vehicleStatus;
  final String? driverId;
  final String? createdBy;
  final String? createdByModel;
  final bool? disable;
  final String? verificationStatus;
  final String? createdAt;
  final String? updatedAt;
  final int? v;

  const Vehicle({
    this.id,
    this.vehicleName,
    this.vehicleNumber,
    this.vehicleType,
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
      id: json['_id']?.toString(),
      vehicleName: json['vehicleName'] as String?,
      vehicleNumber: json['vehicleNumber'] as String?,
      vehicleType: json['vehicleType'] as String?,
      vehicleColor: json['vehicleColor'] as String?,
      vehicleModel: json['vehicleModel'] as String?,
      vehicleYear: _toInt(json['vehicleYear']),
      vehicleCapacity: _toInt(json['vehicleCapacity']),
      vehicleStatus: json['vehicleStatus'] as String?,
      driverId: json['driverId']?.toString(),
      createdBy: json['createdBy']?.toString(),
      createdByModel: json['createdByModel'] as String?,
      disable: json['disable'] as bool?,
      verificationStatus: json['verificationStatus'] as String?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
      v: _toInt(json['__v']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'vehicleName': vehicleName,
      'vehicleNumber': vehicleNumber,
      'vehicleType': vehicleType,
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
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      '__v': v,
    };
  }

  static int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);

    return null;
  }
}

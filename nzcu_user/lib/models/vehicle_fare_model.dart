class VehicleFareResponse {
  final bool? success;
  final String? message;
  final List<VehicleCategory>? categories;

  VehicleFareResponse({this.success, this.message, this.categories});

  factory VehicleFareResponse.fromJson(Map<String, dynamic> json) {
    return VehicleFareResponse(
      success: json['success'],
      message: json['message'],
      categories: json['categories'] != null
          ? (json['categories'] as List)
                .map((e) => VehicleCategory.fromJson(e))
                .toList()
          : null,
    );
  }
}

class VehicleCategory {
  final String? id;
  final String? cityId;
  final String? name;
  final String? image;
  final dynamic minimumPrice;
  final dynamic baseFare;
  final bool? disable;
  final List<VehicleSubCategory>? subCategories;

  VehicleCategory({
    this.id,
    this.cityId,
    this.name,
    this.image,
    this.minimumPrice,
    this.baseFare,
    this.disable,
    this.subCategories,
  });

  factory VehicleCategory.fromJson(Map<String, dynamic> json) {
    return VehicleCategory(
      id: json['_id'],
      cityId: json['cityId'],
      name: json['name'],
      image: json['image'],
      minimumPrice: json['minimumPrice'],
      baseFare: json['baseFare'],
      disable: json['disable'],
      subCategories: json['subCategories'] != null
          ? (json['subCategories'] as List)
                .map((e) => VehicleSubCategory.fromJson(e))
                .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'cityId': cityId,
      'name': name,
      'image': image,
      'minimumPrice': minimumPrice,
      'baseFare': baseFare,
      'disable': disable,
      'subCategories': subCategories?.map((e) => e.toJson()).toList(),
    };
  }
}

class VehicleSubCategory {
  final String? id;
  final String? vehicleCategoryId;
  final String? name;
  final String? image;
  final dynamic minimumPrice;
  final dynamic baseFare;
  final bool? disable;
  final TotalFare? totalFare;
  final dynamic nearestDriverDistance;
  final dynamic duration;
  final List<CityPricing>? cityPricing;
  final dynamic freeWaitingMinutes;
  final dynamic waitingChargePerMin;

  VehicleSubCategory({
    this.id,
    this.vehicleCategoryId,
    this.name,
    this.image,
    this.minimumPrice,
    this.baseFare,
    this.disable,
    this.totalFare,
    this.nearestDriverDistance,
    this.duration,
    this.cityPricing,
    this.freeWaitingMinutes,
    this.waitingChargePerMin,
  });

  factory VehicleSubCategory.fromJson(Map<String, dynamic> json) {
    return VehicleSubCategory(
      id: json['_id'],
      vehicleCategoryId: json['vehicleCategoryId'],
      name: json['name'],
      image: json['image'],
      minimumPrice: json['minimumPrice'],
      baseFare: json['baseFare'],
      disable: json['disable'],
      totalFare: json['totalFare'] != null
          ? TotalFare.fromJson(json['totalFare'])
          : null,
      nearestDriverDistance: json['nearestDriverDistance'],
      duration: json['duration'],
      cityPricing: json['cityPricing'] != null
          ? (json['cityPricing'] as List)
                .map((e) => CityPricing.fromJson(e))
                .toList()
          : null,
      freeWaitingMinutes: json['freeWaitingMinutes'],
      waitingChargePerMin: json['waitingChargePerMin'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'vehicleCategoryId': vehicleCategoryId,
      'name': name,
      'image': image,
      'minimumPrice': minimumPrice,
      'baseFare': baseFare,
      'disable': disable,
      'totalFare': totalFare?.toJson(),
      'nearestDriverDistance': nearestDriverDistance,
      'duration': duration,
      'cityPricing': cityPricing?.map((e) => e.toJson()).toList(),
      'freeWaitingMinutes': freeWaitingMinutes,
      'waitingChargePerMin': waitingChargePerMin,
    };
  }
}

class TotalFare {
  final dynamic totalFareAmount;
  final dynamic baseFare;
  final dynamic distance;
  final dynamic duration;
  final WeatherFactor? weather;
  final TrafficFactor? traffic;
  final FareBreakdown? breakdown;

  TotalFare({
    this.totalFareAmount,
    this.baseFare,
    this.distance,
    this.duration,
    this.weather,
    this.traffic,
    this.breakdown,
  });

  factory TotalFare.fromJson(Map<String, dynamic> json) {
    return TotalFare(
      totalFareAmount: json['totalFare'],
      baseFare: json['baseFare'],
      distance: json['distance'],
      duration: json['duration'],
      weather: json['weather'] != null
          ? WeatherFactor.fromJson(json['weather'])
          : null,
      traffic: json['traffic'] != null
          ? TrafficFactor.fromJson(json['traffic'])
          : null,
      breakdown: json['breakdown'] != null
          ? FareBreakdown.fromJson(json['breakdown'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalFare': totalFareAmount,
      'baseFare': baseFare,
      'distance': distance,
      'duration': duration,
      'weather': weather?.toJson(),
      'traffic': traffic?.toJson(),
      'breakdown': breakdown?.toJson(),
    };
  }
}

class WeatherFactor {
  final String? condition;
  final String? description;
  final dynamic multiplier;

  WeatherFactor({this.condition, this.description, this.multiplier});

  factory WeatherFactor.fromJson(Map<String, dynamic> json) {
    return WeatherFactor(
      condition: json['condition'],
      description: json['description'],
      multiplier: json['multiplier'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'condition': condition,
      'description': description,
      'multiplier': multiplier,
    };
  }
}

class TrafficFactor {
  final String? level;
  final dynamic multiplier;

  TrafficFactor({this.level, this.multiplier});

  factory TrafficFactor.fromJson(Map<String, dynamic> json) {
    return TrafficFactor(level: json['level'], multiplier: json['multiplier']);
  }

  Map<String, dynamic> toJson() {
    return {'level': level, 'multiplier': multiplier};
  }
}

class FareBreakdown {
  final dynamic basePricePerKm;
  final dynamic distanceKm;
  final dynamic weatherMultiplier;
  final dynamic trafficMultiplier;

  FareBreakdown({
    this.basePricePerKm,
    this.distanceKm,
    this.weatherMultiplier,
    this.trafficMultiplier,
  });

  factory FareBreakdown.fromJson(Map<String, dynamic> json) {
    return FareBreakdown(
      basePricePerKm: json['basePricePerKm'],
      distanceKm: json['distanceKm'],
      weatherMultiplier: json['weatherMultiplier'],
      trafficMultiplier: json['trafficMultiplier'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'basePricePerKm': basePricePerKm,
      'distanceKm': distanceKm,
      'weatherMultiplier': weatherMultiplier,
      'trafficMultiplier': trafficMultiplier,
    };
  }
}

class CityPricing {
  final String? cityId;
  final dynamic baseFare;
  final dynamic minimumPrice;
  final dynamic waitingChargePerMin;
  final dynamic freeWaitingMinutes;

  CityPricing({
    this.cityId,
    this.baseFare,
    this.minimumPrice,
    this.waitingChargePerMin,
    this.freeWaitingMinutes,
  });

  factory CityPricing.fromJson(Map<String, dynamic> json) {
    return CityPricing(
      cityId: json['cityId'],
      baseFare: json['baseFare'],
      minimumPrice: json['minimumPrice'],
      waitingChargePerMin: json['waitingChargePerMin'],
      freeWaitingMinutes: json['freeWaitingMinutes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cityId': cityId,
      'baseFare': baseFare,
      'minimumPrice': minimumPrice,
      'waitingChargePerMin': waitingChargePerMin,
      'freeWaitingMinutes': freeWaitingMinutes,
    };
  }
}

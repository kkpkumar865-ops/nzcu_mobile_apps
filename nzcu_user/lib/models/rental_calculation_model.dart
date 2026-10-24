import 'package:nzcu_user/utils/talker_service.dart';

/// Model for rental package calculations response from
/// `/rentalPackages/calculations?hours=X`
class RentalCalculationModel {
  final String id;
  final String name;
  final String categoryId;
  final String categoryName;
  final String? categoryImage;
  final SubCategoryInfo? subCategory;
  final String city;
  final int duration;
  final int includedKms;
  final double basePrice;
  final List<String> features;
  final String description;
  final RentalCalculations calculations;

  RentalCalculationModel({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.categoryName,
    this.categoryImage,
    this.subCategory,
    required this.city,
    required this.duration,
    required this.includedKms,
    required this.basePrice,
    required this.features,
    required this.description,
    required this.calculations,
  });

  factory RentalCalculationModel.fromJson(Map<String, dynamic> json) {
    // category can be a Map (full object) or a String (e.g. "Uncategorized")
    final rawCategory = json['category'];
    final Map<String, dynamic>? category = rawCategory is Map<String, dynamic>
        ? rawCategory
        : null;
    final subCategoryData = json['subCategoryId'];

    TalkerService.instance.info(
      '🔍 [RentalCalculationModel] Parsing package: ${json['name']}',
    );
    TalkerService.instance.info(
      '   📦 SubCategory data type: ${subCategoryData.runtimeType}',
    );
    TalkerService.instance.info('   📦 SubCategory data: $subCategoryData');

    return RentalCalculationModel(
      id: json['_id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      categoryId: json['categoryId'] as String? ?? '',
      categoryName:
          category?['name'] as String? ??
          (rawCategory is String ? rawCategory : ''),
      categoryImage: category?['image'] as String?,
      subCategory: subCategoryData is Map<String, dynamic>
          ? SubCategoryInfo.fromJson(subCategoryData)
          : null,
      city: json['city'] as String? ?? 'All Cities',
      duration: json['duration'] as int? ?? 0,
      includedKms: json['includedKms'] as int? ?? 0,
      basePrice: (json['basePrice'] as num?)?.toDouble() ?? 0.0,
      features:
          (json['features'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      description: json['description'] as String? ?? '',
      calculations: RentalCalculations.fromJson(
        json['calculations'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}

/// SubCategory information (vehicle type details)
class SubCategoryInfo {
  final String id;
  final String vehicleCategoryId;
  final String name;
  final String? image;
  final double minimumPrice;
  final double baseFare;
  final double waitingChargePerMin;
  final int freeWaitingMinutes;

  SubCategoryInfo({
    required this.id,
    required this.vehicleCategoryId,
    required this.name,
    this.image,
    required this.minimumPrice,
    required this.baseFare,
    required this.waitingChargePerMin,
    required this.freeWaitingMinutes,
  });

  factory SubCategoryInfo.fromJson(Map<String, dynamic> json) {
    TalkerService.instance.info(
      '   🚗 [SubCategoryInfo] Parsing: ${json['name']}',
    );
    TalkerService.instance.info('   🖼️ Image: ${json['image']}');

    return SubCategoryInfo(
      id: json['_id'] as String? ?? '',
      vehicleCategoryId: json['vehicleCategoryId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      image: json['image'] as String?,
      minimumPrice: (json['minimumPrice'] as num?)?.toDouble() ?? 0.0,
      baseFare: (json['baseFare'] as num?)?.toDouble() ?? 0.0,
      waitingChargePerMin:
          (json['waitingChargePerMin'] as num?)?.toDouble() ?? 0.0,
      freeWaitingMinutes: json['freeWaitingMinutes'] as int? ?? 0,
    );
  }
}

/// Nested calculations model
class RentalCalculations {
  final CustomCalculation custom;

  RentalCalculations({required this.custom});

  factory RentalCalculations.fromJson(Map<String, dynamic> json) {
    return RentalCalculations(
      custom: CustomCalculation.fromJson(
        json['custom'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}

/// Custom calculation details
class CustomCalculation {
  final int totalHours;
  final double totalPrice;
  final String estimatedDistance;
  final int includedKilometers;
  final int extraDistance;
  final double extraDistanceCharge;
  final double extraKmRate;
  final double extraTimeRate;

  CustomCalculation({
    required this.totalHours,
    required this.totalPrice,
    required this.estimatedDistance,
    required this.includedKilometers,
    required this.extraDistance,
    required this.extraDistanceCharge,
    this.extraKmRate = 0.0,
    this.extraTimeRate = 0.0,
  });

  factory CustomCalculation.fromJson(Map<String, dynamic> json) {
    TalkerService.instance.info(
      '   💰 [CustomCalculation] Price: ₹${json['totalPrice']}, Hours: ${json['totalHours']}',
    );

    return CustomCalculation(
      totalHours: json['totalHours'] as int? ?? 0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      estimatedDistance: json['estimatedDistance'] as String? ?? '0 km',
      includedKilometers: json['includedKilometers'] as int? ?? 0,
      extraDistance: json['extraDistance'] as int? ?? 0,
      extraDistanceCharge:
          (json['extraDistanceCharge'] as num?)?.toDouble() ?? 0.0,
      extraKmRate: (json['extraKmRate'] as num?)?.toDouble() ?? 0.0,
      extraTimeRate: (json['extraTimeRate'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

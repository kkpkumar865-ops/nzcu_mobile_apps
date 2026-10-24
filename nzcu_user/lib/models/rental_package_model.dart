/// Model representing a rental package with pricing information.
///
/// Used to parse the response from `/rentalPackages/minPrice` API.
class RentalPackageModel {
  final String id;
  final CategoryInfo? categoryId;
  final CategoryInfo? subCategoryId;
  final String name;
  final int durationHours;
  final int includedKilometers;
  final double basePrice;
  final double extraKmRate;
  final double extraTimeRate;
  final int gracePeriodMinutes;
  final bool disabled;
  final CategoryInfo? cityId;
  final String? description;
  final List<String> features;
  final double peakHourMultiplier;
  final double hourlyCost;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const RentalPackageModel({
    required this.id,
    this.categoryId,
    this.subCategoryId,
    required this.name,
    required this.durationHours,
    required this.includedKilometers,
    required this.basePrice,
    required this.extraKmRate,
    required this.extraTimeRate,
    required this.gracePeriodMinutes,
    required this.disabled,
    this.cityId,
    this.description,
    required this.features,
    required this.peakHourMultiplier,
    required this.hourlyCost,
    this.createdAt,
    this.updatedAt,
  });

  factory RentalPackageModel.fromJson(Map<String, dynamic> json) {
    return RentalPackageModel(
      id: json['_id'] as String? ?? '',
      categoryId: json['categoryId'] != null
          ? CategoryInfo.fromJson(json['categoryId'] as Map<String, dynamic>)
          : null,
      subCategoryId: json['subCategoryId'] != null
          ? CategoryInfo.fromJson(json['subCategoryId'] as Map<String, dynamic>)
          : null,
      name: json['name'] as String? ?? '',
      durationHours: json['durationHours'] as int? ?? 1,
      includedKilometers: json['includedKilometers'] as int? ?? 0,
      basePrice: (json['basePrice'] as num?)?.toDouble() ?? 0.0,
      extraKmRate: (json['extraKmRate'] as num?)?.toDouble() ?? 0.0,
      extraTimeRate: (json['extraTimeRate'] as num?)?.toDouble() ?? 0.0,
      gracePeriodMinutes: json['gracePeriodMinutes'] as int? ?? 0,
      disabled: json['disabled'] as bool? ?? false,
      cityId: json['cityId'] != null
          ? (json['cityId'] is Map<String, dynamic>
                ? CategoryInfo.fromJson(json['cityId'] as Map<String, dynamic>)
                : CategoryInfo(id: json['cityId'] as String, name: ''))
          : null,
      description: json['description'] as String?,
      features:
          (json['features'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      peakHourMultiplier:
          (json['peakHourMultiplier'] as num?)?.toDouble() ?? 1.0,
      hourlyCost: (json['hourlyCost'] as num?)?.toDouble() ?? 0.0,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'categoryId': categoryId?.toJson(),
      'subCategoryId': subCategoryId?.toJson(),
      'name': name,
      'durationHours': durationHours,
      'includedKilometers': includedKilometers,
      'basePrice': basePrice,
      'extraKmRate': extraKmRate,
      'extraTimeRate': extraTimeRate,
      'gracePeriodMinutes': gracePeriodMinutes,
      'disabled': disabled,
      'cityId': cityId?.toJson(),
      'description': description,
      'features': features,
      'peakHourMultiplier': peakHourMultiplier,
      'hourlyCost': hourlyCost,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}

/// Nested category/subcategory info with ID and name.
class CategoryInfo {
  final String id;
  final String name;

  const CategoryInfo({required this.id, required this.name});

  factory CategoryInfo.fromJson(Map<String, dynamic> json) {
    return CategoryInfo(
      id: json['_id'] as String? ?? '',
      name: json['name'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'_id': id, 'name': name};
  }
}

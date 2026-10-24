/// Model for FAQ category from `GET /getAllCategories`
class FaqCategoryModel {
  final String id;
  final String name;
  final String description;
  final String? image;
  final bool disabled;

  const FaqCategoryModel({
    required this.id,
    required this.name,
    required this.description,
    this.image,
    this.disabled = false,
  });

  factory FaqCategoryModel.fromJson(Map<String, dynamic> json) {
    return FaqCategoryModel(
      id: json['_id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      image: json['image'] as String?,
      disabled: json['disabled'] as bool? ?? false,
    );
  }
}

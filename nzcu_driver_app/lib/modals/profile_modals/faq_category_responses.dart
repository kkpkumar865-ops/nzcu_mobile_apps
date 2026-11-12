class FaqsCategoriesResponse {
  bool? success;
  String? message;
  List<FaqsCategory>? categories;

  FaqsCategoriesResponse({this.success, this.message, this.categories});

  factory FaqsCategoriesResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];

    return FaqsCategoriesResponse(
      success: _parseBool(json['success']),
      message: _parseString(json['message']),
      categories: rawData is List
          ? rawData
                .whereType<Map>()
                .map(
                  (item) =>
                      FaqsCategory.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'message': message,
    'data': categories?.map((category) => category.toJson()).toList(),
  };
}

class FaqsCategory {
  String? id;
  String? name;
  String? image;
  bool? disabled;
  int? v;

  FaqsCategory({this.id, this.name, this.image, this.disabled, this.v});

  factory FaqsCategory.fromJson(Map<String, dynamic> json) {
    return FaqsCategory(
      id: _parseString(json['_id']),
      name: _parseString(json['name']),
      image: _parseString(json['image']),
      disabled: _parseBool(json['disabled']),
      v: _parseInt(json['__v']),
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'name': name,
    'image': image,
    'disabled': disabled,
    '__v': v,
  };
}

// Safe String Parsing

String? _parseString(dynamic value) {
  if (value == null) return null;
  return value.toString();
}

// Safe Integer Parsing

int? _parseInt(dynamic value) {
  if (value == null) return null;

  if (value is num) return value.toInt();

  return int.tryParse(value.toString().trim());
}

// Safe Boolean Parsing

bool? _parseBool(dynamic value) {
  if (value == null) return null;

  if (value is bool) return value;

  if (value is num) return value != 0;

  final normalized = value.toString().toLowerCase().trim();

  if (normalized == 'true' || normalized == '1') return true;
  if (normalized == 'false' || normalized == '0') return false;

  return null;
}

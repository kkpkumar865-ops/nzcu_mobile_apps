class GetAllVehicleCategoriesResponse {
  bool? success;
  String? message;
  List<Datum>? data;
  Pagination? pagination;

  GetAllVehicleCategoriesResponse({
    this.success,
    this.message,
    this.data,
    this.pagination,
  });

  factory GetAllVehicleCategoriesResponse.fromJson(Map<String, dynamic> json) {
    return GetAllVehicleCategoriesResponse(
      success: json['success'] as bool?,
      message: json['message']?.toString(),
      data: json['data'] is List
          ? (json['data'] as List)
                .whereType<Map<String, dynamic>>()
                .map((item) => Datum.fromJson(item))
                .toList()
          : [],
      pagination: json['pagination'] is Map<String, dynamic>
          ? Pagination.fromJson(json['pagination'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data?.map((item) => item.toJson()).toList() ?? [],
      'pagination': pagination?.toJson(),
    };
  }
}

class Datum {
  String? id;
  String? cityId;
  String? name;
  String? image;
  int? minimumPrice;
  int? baseFare;
  bool? disable;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  Datum({
    this.id,
    this.cityId,
    this.name,
    this.image,
    this.minimumPrice,
    this.baseFare,
    this.disable,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory Datum.fromJson(Map<String, dynamic> json) {
    return Datum(
      id: json['_id']?.toString(),
      cityId: json['cityId']?.toString(),
      name: json['name']?.toString(),
      image: json['image']?.toString(),
      minimumPrice: _toInt(json['minimumPrice']),
      baseFare: _toInt(json['baseFare']),
      disable: json['disable'] as bool?,
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
      v: _toInt(json['__v']),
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
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      '__v': v,
    };
  }
}

class Pagination {
  int? total;
  int? page;
  int? limit;
  int? pages;

  Pagination({this.total, this.page, this.limit, this.pages});

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      total: _toInt(json['total']),
      page: _toInt(json['page']),
      limit: _toInt(json['limit']),
      pages: _toInt(json['pages']),
    );
  }

  Map<String, dynamic> toJson() {
    return {'total': total, 'page': page, 'limit': limit, 'pages': pages};
  }
}

int? _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

DateTime? _parseDate(dynamic value) {
  if (value == null) return null;

  return DateTime.tryParse(value.toString());
}

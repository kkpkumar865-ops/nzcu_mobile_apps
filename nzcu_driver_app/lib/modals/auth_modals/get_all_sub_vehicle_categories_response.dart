class GetAllsubVehicleCategoriesResponse {
  bool? success;
  String? message;
  List<Datum>? data;
  Pagination? pagination;

  GetAllsubVehicleCategoriesResponse({
    this.success,
    this.message,
    this.data,
    this.pagination,
  });

  factory GetAllsubVehicleCategoriesResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawData = json['data'];

    return GetAllsubVehicleCategoriesResponse(
      success: _asBool(json['success']),
      message: json['message']?.toString(),
      data: rawData is List
          ? rawData
                .whereType<Map>()
                .map((item) => Datum.fromJson(Map<String, dynamic>.from(item)))
                .toList()
          : <Datum>[],
      pagination: json['pagination'] is Map
          ? Pagination.fromJson(
              Map<String, dynamic>.from(json['pagination'] as Map),
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data?.map((item) => item.toJson()).toList() ?? <dynamic>[],
      'pagination': pagination?.toJson(),
    };
  }
}

class Datum {
  String? id;
  Datum? vehicleCategoryId;
  String? name;
  String? image;
  int? minimumPrice;
  int? baseFare;
  bool? disable;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  dynamic cityId;

  Datum({
    this.id,
    this.vehicleCategoryId,
    this.name,
    this.image,
    this.minimumPrice,
    this.baseFare,
    this.disable,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.cityId,
  });

  factory Datum.fromJson(Map<String, dynamic> json) {
    final rawVehicleCategory = json['vehicleCategoryId'];

    return Datum(
      id: json['_id']?.toString(),
      vehicleCategoryId: rawVehicleCategory is Map
          ? Datum.fromJson(Map<String, dynamic>.from(rawVehicleCategory))
          : null,
      name: json['name']?.toString(),
      image: json['image']?.toString(),
      minimumPrice: _asInt(json['minimumPrice']),
      baseFare: _asInt(json['baseFare']),
      disable: _asBool(json['disable']),
      createdAt: _asDateTime(json['createdAt']),
      updatedAt: _asDateTime(json['updatedAt']),
      v: _asInt(json['__v']),
      cityId: json['cityId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'vehicleCategoryId': vehicleCategoryId?.toJson(),
      'name': name,
      'image': image,
      'minimumPrice': minimumPrice,
      'baseFare': baseFare,
      'disable': disable,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      '__v': v,
      'cityId': cityId,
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
      total: _asInt(json['total']),
      page: _asInt(json['page']),
      limit: _asInt(json['limit']),
      pages: _asInt(json['pages']),
    );
  }

  Map<String, dynamic> toJson() {
    return {'total': total, 'page': page, 'limit': limit, 'pages': pages};
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

bool? _asBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;

  if (value is String) {
    switch (value.toLowerCase().trim()) {
      case 'true':
      case '1':
        return true;
      case 'false':
      case '0':
        return false;
    }
  }

  return null;
}

DateTime? _asDateTime(dynamic value) {
  if (value is DateTime) return value;
  if (value is String && value.trim().isNotEmpty) {
    return DateTime.tryParse(value);
  }
  return null;
}

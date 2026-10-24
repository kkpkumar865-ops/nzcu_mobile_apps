class FavouriteModel {
  bool? success;
  int? count;
  List<FavouriteData>? data;

  FavouriteModel({this.success, this.count, this.data});

  FavouriteModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    count = json['count'];
    if (json['data'] != null) {
      data = <FavouriteData>[];
      json['data'].forEach((v) {
        data!.add(FavouriteData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['count'] = count;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class FavouriteData {
  Location? location;
  String? sId;
  String? userId;
  String? label;
  String? fullAddress;
  String? landmark;
  bool? isFavorite;
  int? favoriteOrder;
  bool? isDisabled;
  String? createdAt;
  String? updatedAt;
  int? iV;

  FavouriteData({
    this.location,
    this.sId,
    this.userId,
    this.label,
    this.fullAddress,
    this.landmark,
    this.isFavorite,
    this.favoriteOrder,
    this.isDisabled,
    this.createdAt,
    this.updatedAt,
    this.iV,
  });

  FavouriteData.fromJson(Map<String, dynamic> json) {
    location = json['location'] != null
        ? Location.fromJson(json['location'])
        : null;
    sId = json['_id'];
    userId = json['userId'];
    label = json['label'];
    fullAddress = json['fullAddress'];
    landmark = json['landmark'];
    isFavorite = json['isFavorite'];
    favoriteOrder = json['favoriteOrder'];
    isDisabled = json['isDisabled'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (location != null) {
      data['location'] = location!.toJson();
    }
    data['_id'] = sId;
    data['userId'] = userId;
    data['label'] = label;
    data['fullAddress'] = fullAddress;
    data['landmark'] = landmark;
    data['isFavorite'] = isFavorite;
    data['favoriteOrder'] = favoriteOrder;
    data['isDisabled'] = isDisabled;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    return data;
  }
}

class Location {
  List<double>? coordinates;
  String? type;

  Location({this.coordinates, this.type});

  Location.fromJson(Map<String, dynamic> json) {
    if (json['coordinates'] != null) {
      coordinates = List<double>.from(
        json['coordinates'].map((x) => (x as num).toDouble()),
      );
    }
    type = json['type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['coordinates'] = coordinates;
    data['type'] = type;
    return data;
  }
}

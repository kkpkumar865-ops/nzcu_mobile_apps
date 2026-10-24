class HomeModel {
  bool? success;
  String? message;
  HomeData? data;

  HomeModel({this.success, this.message, this.data});

  HomeModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? HomeData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class HomeData {
  RecentPayment? recentPayment;
  List<Banners>? banners;
  Explore? explore;
  VehicleType? evs;
  Rental? rental;

  HomeData({
    this.recentPayment,
    this.banners,
    this.explore,
    this.evs,
    this.rental,
  });

  HomeData.fromJson(Map<String, dynamic> json) {
    recentPayment = json['recentPayment'] != null
        ? RecentPayment.fromJson(json['recentPayment'])
        : null;
    if (json['banners'] != null) {
      banners = <Banners>[];
      json['banners'].forEach((v) {
        banners!.add(Banners.fromJson(v));
      });
    }
    explore = json['explore'] != null
        ? Explore.fromJson(json['explore'])
        : null;
    evs = json['evs'] != null ? VehicleType.fromJson(json['evs']) : null;
    rental = json['rental'] != null ? Rental.fromJson(json['rental']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (recentPayment != null) {
      data['recentPayment'] = recentPayment!.toJson();
    }
    if (banners != null) {
      data['banners'] = banners!.map((v) => v.toJson()).toList();
    }
    if (explore != null) {
      data['explore'] = explore!.toJson();
    }
    if (evs != null) {
      data['evs'] = evs!.toJson();
    }
    if (rental != null) {
      data['rental'] = rental!.toJson();
    }
    return data;
  }
}

class RecentPayment {
  int? amount;
  String? status;
  String? date;

  RecentPayment({this.amount, this.status, this.date});

  RecentPayment.fromJson(Map<String, dynamic> json) {
    amount = json['amount'];
    status = json['status'];
    date = json['date'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['amount'] = amount;
    data['status'] = status;
    data['date'] = date;
    return data;
  }
}

class Banners {
  String? sId;
  String? title;
  String? description;
  String? link;
  bool? disable;
  int? order;
  String? image;

  Banners({
    this.sId,
    this.title,
    this.description,
    this.link,
    this.disable,
    this.order,
    this.image,
  });

  Banners.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    title = json['title'];
    description = json['description'];
    link = json['link'];
    disable = json['disable'];
    order = json['order'];
    image = json['image'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['title'] = title;
    data['description'] = description;
    data['link'] = link;
    data['disable'] = disable;
    data['order'] = order;
    data['image'] = image;
    return data;
  }
}

class Explore {
  VehicleType? mini;
  VehicleType? premium;
  List<VehicleType>? others;

  Explore({this.mini, this.premium, this.others});

  Explore.fromJson(Map<String, dynamic> json) {
    mini = json['mini'] != null ? VehicleType.fromJson(json['mini']) : null;
    premium = json['premium'] != null
        ? VehicleType.fromJson(json['premium'])
        : null;
    if (json['others'] != null) {
      others = <VehicleType>[];
      json['others'].forEach((v) {
        others!.add(VehicleType.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (mini != null) {
      data['mini'] = mini!.toJson();
    }
    if (premium != null) {
      data['premium'] = premium!.toJson();
    }
    if (others != null) {
      data['others'] = others!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class VehicleType {
  String? sId;
  String? cityId;
  String? name;
  String? image;
  int? minimumPrice;
  int? baseFare;
  bool? disable;

  VehicleType({
    this.sId,
    this.cityId,
    this.name,
    this.image,
    this.minimumPrice,
    this.baseFare,
    this.disable,
  });

  VehicleType.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    cityId = json['cityId'];
    name = json['name'];
    image = json['image'];
    minimumPrice = json['minimumPrice'];
    baseFare = json['baseFare'];
    disable = json['disable'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['cityId'] = cityId;
    data['name'] = name;
    data['image'] = image;
    data['minimumPrice'] = minimumPrice;
    data['baseFare'] = baseFare;
    data['disable'] = disable;
    return data;
  }
}

class Rental {
  String? title;
  String? description;
  String? image;
  String? buttonText;

  Rental({this.title, this.description, this.image, this.buttonText});

  Rental.fromJson(Map<String, dynamic> json) {
    title = json['title'];
    description = json['description'];
    image = json['image'];
    buttonText = json['buttonText'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['title'] = title;
    data['description'] = description;
    data['image'] = image;
    data['buttonText'] = buttonText;
    return data;
  }
}

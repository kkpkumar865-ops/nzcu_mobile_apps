class TransactionsResponse {
  bool? success;
  String? message;
  List<TransactionData>? data;
  Pagination? pagination;

  TransactionsResponse({
    this.success,
    this.message,
    this.data,
    this.pagination,
  });

  factory TransactionsResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final rawPagination = json['pagination'];

    return TransactionsResponse(
      success: _transactionParseBool(json['success']),
      message: _transactionParseString(json['message']),
      data: rawData is List
          ? rawData
                .whereType<Map>()
                .map(
                  (item) =>
                      TransactionData.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : [],
      pagination: rawPagination is Map
          ? Pagination.fromJson(Map<String, dynamic>.from(rawPagination))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data?.map((item) => item.toJson()).toList(),
      'pagination': pagination?.toJson(),
    };
  }
}

class TransactionData {
  String? id;
  DriverId? driverId;
  String? orderId;
  String? title;
  String? description;
  double? amount;
  String? type;
  String? transactionType;
  String? status;
  String? category;
  String? paymentMethod;
  String? transactionId;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  TransactionData({
    this.id,
    this.driverId,
    this.orderId,
    this.title,
    this.description,
    this.amount,
    this.type,
    this.transactionType,
    this.status,
    this.category,
    this.paymentMethod,
    this.transactionId,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory TransactionData.fromJson(Map<String, dynamic> json) {
    final rawDriver = json['driverId'];

    return TransactionData(
      id: _transactionParseString(json['_id']),
      driverId: rawDriver is Map
          ? DriverId.fromJson(Map<String, dynamic>.from(rawDriver))
          : rawDriver is String
          ? DriverId(id: rawDriver)
          : null,
      orderId: _transactionParseString(json['orderId']),
      title: _transactionParseString(json['title']),
      description: _transactionParseString(json['description']),
      amount: _transactionParseDouble(json['amount']),
      type: _transactionParseString(json['type']),
      transactionType: _transactionParseString(json['transactionType']),
      status: _transactionParseString(json['status']),
      category: _transactionParseString(json['category']),
      paymentMethod: _transactionParseString(json['paymentMethod']),
      transactionId: _transactionParseString(json['transactionId']),
      createdAt: _transactionParseDateTime(json['createdAt']),
      updatedAt: _transactionParseDateTime(json['updatedAt']),
      v: _transactionParseInt(json['__v']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'driverId': driverId?.toJson(),
      'orderId': orderId,
      'title': title,
      'description': description,
      'amount': amount,
      'type': type,
      'transactionType': transactionType,
      'status': status,
      'category': category,
      'paymentMethod': paymentMethod,
      'transactionId': transactionId,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      '__v': v,
    };
  }
}

class DriverId {
  String? id;
  String? phone;
  String? email;
  String? name;

  DriverId({this.id, this.phone, this.email, this.name});

  factory DriverId.fromJson(Map<String, dynamic> json) {
    return DriverId(
      id: _transactionParseString(json['_id'] ?? json['id']),
      phone: _transactionParseString(json['phone']),
      email: _transactionParseString(json['email']),
      name: _transactionParseString(json['name']),
    );
  }

  Map<String, dynamic> toJson() {
    return {'_id': id, 'phone': phone, 'email': email, 'name': name};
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
      total: _transactionParseInt(json['total']),
      page: _transactionParseInt(json['page']),
      limit: _transactionParseInt(json['limit']),
      pages: _transactionParseInt(json['pages']),
    );
  }

  Map<String, dynamic> toJson() {
    return {'total': total, 'page': page, 'limit': limit, 'pages': pages};
  }
}

// Safe parsing helpers

String? _transactionParseString(dynamic value) {
  if (value == null) return null;
  return value.toString();
}

int? _transactionParseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();

  if (value is String) {
    return int.tryParse(value.trim()) ?? double.tryParse(value.trim())?.toInt();
  }

  return null;
}

double? _transactionParseDouble(dynamic value) {
  if (value is num) return value.toDouble();

  if (value is String) {
    return double.tryParse(value.trim());
  }

  return null;
}

DateTime? _transactionParseDateTime(dynamic value) {
  if (value is DateTime) return value;

  if (value is String && value.trim().isNotEmpty) {
    return DateTime.tryParse(value);
  }

  return null;
}

bool? _transactionParseBool(dynamic value) {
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

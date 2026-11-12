class GetBankAccountsResponse {
  bool? success;
  String? message;
  int? count;
  List<BankAccount>? data;

  GetBankAccountsResponse({this.success, this.message, this.count, this.data});

  factory GetBankAccountsResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];

    return GetBankAccountsResponse(
      success: _parseBool(json['success']),
      message: _parseString(json['message']),
      count: _parseInt(json['count']),
      data: rawData is List
          ? rawData
                .whereType<Map>()
                .map(
                  (item) =>
                      BankAccount.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'count': count,
      'data': data?.map((item) => item.toJson()).toList(),
    };
  }
}

class BankAccount {
  String? id;
  Driver? driverId;
  String? bankName;
  String? accountNumber;
  String? ifscCode;
  String? accountHolderName;
  String? type;
  String? upiId;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  BankAccount({
    this.id,
    this.driverId,
    this.bankName,
    this.accountNumber,
    this.ifscCode,
    this.accountHolderName,
    this.type,
    this.upiId,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory BankAccount.fromJson(Map<String, dynamic> json) {
    final rawDriver = json['driverId'];

    return BankAccount(
      id: _parseString(json['_id']),
      driverId: rawDriver is Map
          ? Driver.fromJson(Map<String, dynamic>.from(rawDriver))
          : rawDriver is String
          ? Driver(id: rawDriver)
          : null,
      bankName: _parseString(json['bankName']),
      accountNumber: _parseString(json['accountNumber']),
      ifscCode: _parseString(json['ifscCode']),
      accountHolderName: _parseString(json['accountHolderName']),
      type: _parseString(json['type']),
      upiId: _parseString(json['upiId']),
      createdAt: _parseDateTime(json['createdAt']),
      updatedAt: _parseDateTime(json['updatedAt']),
      v: _parseInt(json['__v']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'driverId': driverId?.toJson(),
      'bankName': bankName,
      'accountNumber': accountNumber,
      'ifscCode': ifscCode,
      'accountHolderName': accountHolderName,
      'type': type,
      'upiId': upiId,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      '__v': v,
    };
  }
}

class Driver {
  String? id;
  String? phone;
  String? name;

  Driver({this.id, this.phone, this.name});

  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      id: _parseString(json['_id']),
      phone: _parseString(json['phone']),
      name: _parseString(json['name']),
    );
  }

  Map<String, dynamic> toJson() {
    return {'_id': id, 'phone': phone, 'name': name};
  }
}

// Safe parsing helpers

String? _parseString(dynamic value) {
  if (value == null) return null;
  return value.toString();
}

int? _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) {
    return int.tryParse(value) ?? double.tryParse(value)?.toInt();
  }
  return null;
}

bool? _parseBool(dynamic value) {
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

DateTime? _parseDateTime(dynamic value) {
  if (value is DateTime) return value;
  if (value is String && value.trim().isNotEmpty) {
    return DateTime.tryParse(value);
  }
  return null;
}

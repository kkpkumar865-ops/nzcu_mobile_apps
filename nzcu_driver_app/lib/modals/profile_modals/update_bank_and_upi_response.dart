class UpdateBankAndUpiResponse {
  bool? success;
  String? message;
  BankAndUpiData? data;

  UpdateBankAndUpiResponse({this.success, this.message, this.data});

  factory UpdateBankAndUpiResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];

    return UpdateBankAndUpiResponse(
      success: _bankUpiParseBool(json['success']),
      message: _bankUpiParseString(json['message']),
      data: rawData is Map
          ? BankAndUpiData.fromJson(Map<String, dynamic>.from(rawData))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'success': success, 'message': message, 'data': data?.toJson()};
  }
}

class BankAndUpiData {
  String? id;
  String? driverId;
  String? type;
  String? bankName;
  String? accountNumber;
  String? ifscCode;
  String? accountHolderName;
  String? upiId;
  String? createdAt;
  String? updatedAt;
  int? v;

  BankAndUpiData({
    this.id,
    this.driverId,
    this.type,
    this.bankName,
    this.accountNumber,
    this.ifscCode,
    this.accountHolderName,
    this.upiId,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory BankAndUpiData.fromJson(Map<String, dynamic> json) {
    return BankAndUpiData(
      id: _bankUpiParseString(json['_id'] ?? json['id']),
      driverId: _bankUpiParseString(json['driverId']),
      type: _bankUpiParseString(json['type']),
      bankName: _bankUpiParseString(json['bankName']),
      accountNumber: _bankUpiParseString(json['accountNumber']),
      ifscCode: _bankUpiParseString(json['ifscCode']),
      accountHolderName: _bankUpiParseString(json['accountHolderName']),
      upiId: _bankUpiParseString(json['upiId']),
      createdAt: _bankUpiParseString(json['createdAt']),
      updatedAt: _bankUpiParseString(json['updatedAt']),
      v: _bankUpiParseInt(json['__v']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'driverId': driverId,
      'type': type,
      'bankName': bankName,
      'accountNumber': accountNumber,
      'ifscCode': ifscCode,
      'accountHolderName': accountHolderName,
      'upiId': upiId,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      '__v': v,
    };
  }
}

// Safe parsing helpers

String? _bankUpiParseString(dynamic value) {
  if (value == null) return null;
  return value.toString();
}

int? _bankUpiParseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

bool? _bankUpiParseBool(dynamic value) {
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

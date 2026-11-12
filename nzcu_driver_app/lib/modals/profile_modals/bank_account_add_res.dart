class BankAccountAddResp {
  bool? success;
  String? message;
  BankAccountData? data;

  BankAccountAddResp({this.success, this.message, this.data});

  factory BankAccountAddResp.fromJson(Map<String, dynamic> json) {
    final dataJson = json['data'];

    return BankAccountAddResp(
      success: _parseBool(json['success']),
      message: _parseString(json['message']),
      data: dataJson is Map
          ? BankAccountData.fromJson(Map<String, dynamic>.from(dataJson))
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'message': message,
    'data': data?.toJson(),
  };
}

class BankAccountData {
  String? driverId;
  String? bankName;
  String? accountNumber;
  String? ifscCode;
  String? accountHolderName;
  String? id;
  String? createdAt;
  String? updatedAt;
  int? v;

  BankAccountData({
    this.driverId,
    this.bankName,
    this.accountNumber,
    this.ifscCode,
    this.accountHolderName,
    this.id,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory BankAccountData.fromJson(Map<String, dynamic> json) {
    return BankAccountData(
      driverId: _parseString(json['driverId']),
      bankName: _parseString(json['bankName']),
      accountNumber: _parseString(json['accountNumber']),
      ifscCode: _parseString(json['ifscCode']),
      accountHolderName: _parseString(json['accountHolderName']),
      id: _parseString(json['_id']),
      createdAt: _parseString(json['createdAt']),
      updatedAt: _parseString(json['updatedAt']),
      v: _parseInt(json['__v']),
    );
  }

  Map<String, dynamic> toJson() => {
    'driverId': driverId,
    'bankName': bankName,
    'accountNumber': accountNumber,
    'ifscCode': ifscCode,
    'accountHolderName': accountHolderName,
    '_id': id,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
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

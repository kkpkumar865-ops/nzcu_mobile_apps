class AddMoneyWalletResponse {
  bool? success;
  String? message;
  AddMoneyData? data;

  AddMoneyWalletResponse({this.success, this.message, this.data});

  factory AddMoneyWalletResponse.fromJson(Map<String, dynamic> json) {
    final dataJson = json['data'];

    return AddMoneyWalletResponse(
      success: _parseBool(json['success']),
      message: json['message']?.toString(),
      data: dataJson is Map
          ? AddMoneyData.fromJson(Map<String, dynamic>.from(dataJson))
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'message': message,
    'data': data?.toJson(),
  };
}

class AddMoneyData {
  String? orderId;
  int? amount;
  String? currency;
  String? razorpayKeyId;

  AddMoneyData({this.orderId, this.amount, this.currency, this.razorpayKeyId});

  factory AddMoneyData.fromJson(Map<String, dynamic> json) {
    return AddMoneyData(
      orderId: json['orderId']?.toString(),
      amount: _parseInt(json['amount']),
      currency: json['currency']?.toString(),
      razorpayKeyId: json['razorpayKeyId']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'orderId': orderId,
    'amount': amount,
    'currency': currency,
    'razorpayKeyId': razorpayKeyId,
  };
}

// Safe Integer Parsing

int? _parseInt(dynamic value) {
  if (value == null) return null;

  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(value.toString().trim()) ??
      double.tryParse(value.toString().trim())?.toInt();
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

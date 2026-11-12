class PaymentsWithdrawResponse {
  bool? success;
  String? message;
  WithdrawData? data;

  PaymentsWithdrawResponse({this.success, this.message, this.data});

  factory PaymentsWithdrawResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];

    return PaymentsWithdrawResponse(
      success: _withdrawParseBool(json['success']),
      message: _withdrawParseString(json['message']),
      data: rawData is Map
          ? WithdrawData.fromJson(Map<String, dynamic>.from(rawData))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'success': success, 'message': message, 'data': data?.toJson()};
  }
}

class WithdrawData {
  num? amount;
  String? transactionType;
  num? newBalance;
  num? totalExpenses;

  WithdrawData({
    this.amount,
    this.transactionType,
    this.newBalance,
    this.totalExpenses,
  });

  factory WithdrawData.fromJson(Map<String, dynamic> json) {
    return WithdrawData(
      amount: _withdrawParseNum(json['amount']),
      transactionType: _withdrawParseString(json['transactionType']),
      newBalance: _withdrawParseNum(json['newBalance']),
      totalExpenses: _withdrawParseNum(json['totalExpenses']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'transactionType': transactionType,
      'newBalance': newBalance,
      'totalExpenses': totalExpenses,
    };
  }
}

// Safe parsing helpers

num? _withdrawParseNum(dynamic value) {
  if (value is num) return value;

  if (value is String) {
    return num.tryParse(value.trim());
  }

  return null;
}

String? _withdrawParseString(dynamic value) {
  if (value == null) return null;
  return value.toString();
}

bool? _withdrawParseBool(dynamic value) {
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

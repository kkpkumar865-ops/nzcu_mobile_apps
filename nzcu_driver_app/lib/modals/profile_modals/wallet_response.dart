class WalletResponse {
  bool? success;
  String? message;
  WalletData? data;

  WalletResponse({this.success, this.message, this.data});

  factory WalletResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];

    return WalletResponse(
      success: _walletParseBool(json['success']),
      message: _walletParseString(json['message']),
      data: rawData is Map
          ? WalletData.fromJson(Map<String, dynamic>.from(rawData))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'success': success, 'message': message, 'data': data?.toJson()};
  }
}

class WalletData {
  String? walletId;
  double? walletBalance;
  double? availableBalance;
  double? pendingWithdrawals;
  double? minimumBalanceForOrder;
  double? totalExpenses;
  double? driverDebtBalance;

  WalletData({
    this.walletId,
    this.walletBalance,
    this.availableBalance,
    this.pendingWithdrawals,
    this.minimumBalanceForOrder,
    this.totalExpenses,
    this.driverDebtBalance,
  });

  factory WalletData.fromJson(Map<String, dynamic> json) {
    return WalletData(
      walletId: _walletParseString(json['walletId']),
      walletBalance: _walletParseDouble(json['walletBalance']),
      availableBalance: _walletParseDouble(json['availableBalance']),
      pendingWithdrawals: _walletParseDouble(json['pendingWithdrawals']),
      minimumBalanceForOrder: _walletParseDouble(
        json['minimumBalanceForOrder'],
      ),
      totalExpenses: _walletParseDouble(json['totalExpenses']),
      driverDebtBalance: _walletParseDouble(json['driverDebtBalance']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'walletId': walletId,
      'walletBalance': walletBalance,
      'availableBalance': availableBalance,
      'pendingWithdrawals': pendingWithdrawals,
      'minimumBalanceForOrder': minimumBalanceForOrder,
      'totalExpenses': totalExpenses,
      'driverDebtBalance': driverDebtBalance,
    };
  }
}

// Safe parsing helpers

String? _walletParseString(dynamic value) {
  if (value == null) return null;
  return value.toString();
}

double? _walletParseDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim());
  return null;
}

bool? _walletParseBool(dynamic value) {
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

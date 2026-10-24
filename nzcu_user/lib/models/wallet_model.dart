class WalletResponseModel {
  bool? success;
  String? message;
  WalletModel? data;

  WalletResponseModel({this.success, this.message, this.data});

  WalletResponseModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? WalletModel.fromJson(json['data']) : null;
  }
}

class WalletModel {
  String? walletId;
  num? walletBalance;
  num? availableBalance;
  num? pendingWithdrawals;
  num? minimumBalanceForOrder;
  num? totalExpenses;

  WalletModel({
    this.walletId,
    this.walletBalance,
    this.availableBalance,
    this.pendingWithdrawals,
    this.minimumBalanceForOrder,
    this.totalExpenses,
  });

  WalletModel.fromJson(Map<String, dynamic> json) {
    walletId = json['walletId'];
    walletBalance = json['walletBalance'];
    availableBalance = json['availableBalance'];
    pendingWithdrawals = json['pendingWithdrawals'];
    minimumBalanceForOrder = json['minimumBalanceForOrder'];
    totalExpenses = json['totalExpenses'];
  }
}

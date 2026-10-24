/// Pagination metadata returned by the transactions API.
class TransactionPaginationModel {
  final int total;
  final int page;
  final int limit;
  final int pages;

  const TransactionPaginationModel({
    this.total = 0,
    this.page = 1,
    this.limit = 10,
    this.pages = 1,
  });

  factory TransactionPaginationModel.fromJson(Map<String, dynamic> json) {
    return TransactionPaginationModel(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      pages: json['pages'] ?? 1,
    );
  }

  /// Whether there are more pages available after the current one.
  bool get hasNextPage => page < pages;
}

class TransactionResponseModel {
  bool? success;
  String? message;
  List<TransactionModel>? data;
  TransactionPaginationModel? pagination;

  TransactionResponseModel({
    this.success,
    this.message,
    this.data,
    this.pagination,
  });

  TransactionResponseModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    if (json['data'] != null) {
      data = <TransactionModel>[];
      json['data'].forEach((v) {
        data!.add(TransactionModel.fromJson(v));
      });
    }
    if (json['pagination'] != null) {
      pagination = TransactionPaginationModel.fromJson(json['pagination']);
    }
  }
}

class TransactionModel {
  String? sId;
  String? title;
  String? description;
  num? amount;
  String? type; // credit / debit
  String? transactionType;
  String? status;
  String? createdAt;

  TransactionModel({
    this.sId,
    this.title,
    this.description,
    this.amount,
    this.type,
    this.transactionType,
    this.status,
    this.createdAt,
  });

  TransactionModel.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    title = json['title'];
    description = json['description'];
    amount = json['amount'];
    type = json['type'];
    transactionType = json['transactionType'];
    status = json['status'];
    createdAt = json['createdAt'];
  }
}

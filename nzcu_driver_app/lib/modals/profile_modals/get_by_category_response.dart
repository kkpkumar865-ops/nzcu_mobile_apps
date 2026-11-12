class GetByCategoryResponse {
  bool? success;
  String? message;
  List<GetByCategoryQuestion>? questions;
  int? count;

  GetByCategoryResponse({
    this.success,
    this.message,
    this.questions,
    this.count,
  });

  factory GetByCategoryResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];

    return GetByCategoryResponse(
      success: _parseBool(json['success']),
      message: _parseString(json['message']),
      count: _parseInt(json['count']),
      questions: rawData is List
          ? rawData
                .whereType<Map>()
                .map(
                  (item) => GetByCategoryQuestion.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': questions?.map((question) => question.toJson()).toList(),
      'count': count,
    };
  }
}

class GetByCategoryQuestion {
  String? id;
  CategoryDetails? category;
  String? question;
  String? answer;
  int? v;

  GetByCategoryQuestion({
    this.id,
    this.category,
    this.question,
    this.answer,
    this.v,
  });

  factory GetByCategoryQuestion.fromJson(Map<String, dynamic> json) {
    final rawCategory = json['category'];

    return GetByCategoryQuestion(
      id: _parseString(json['_id']),
      category: rawCategory is Map
          ? CategoryDetails.fromJson(Map<String, dynamic>.from(rawCategory))
          : null,
      question: _parseString(json['question']),
      answer: _parseString(json['answer']),
      v: _parseInt(json['__v']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'category': category?.toJson(),
      'question': question,
      'answer': answer,
      '__v': v,
    };
  }
}

class CategoryDetails {
  String? id;
  String? name;
  String? image;

  CategoryDetails({this.id, this.name, this.image});

  factory CategoryDetails.fromJson(Map<String, dynamic> json) {
    return CategoryDetails(
      id: _parseString(json['_id']),
      name: _parseString(json['name']),
      image: _parseString(json['image']),
    );
  }

  Map<String, dynamic> toJson() {
    return {'_id': id, 'name': name, 'image': image};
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

/// Model for FAQ question from `GET /getByCategory/:categoryId`
class FaqQuestionModel {
  final String id;
  final String categoryId;
  final String categoryName;
  final String question;
  final String answer;

  const FaqQuestionModel({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.question,
    required this.answer,
  });

  factory FaqQuestionModel.fromJson(Map<String, dynamic> json) {
    final rawCategory = json['category'];
    String categoryId = '';
    String categoryName = '';

    if (rawCategory is Map<String, dynamic>) {
      categoryId = rawCategory['_id'] as String? ?? '';
      categoryName = rawCategory['name'] as String? ?? '';
    }

    return FaqQuestionModel(
      id: json['_id'] as String? ?? '',
      categoryId: categoryId,
      categoryName: categoryName,
      question: json['question'] as String? ?? '',
      answer: json['answer'] as String? ?? '',
    );
  }
}

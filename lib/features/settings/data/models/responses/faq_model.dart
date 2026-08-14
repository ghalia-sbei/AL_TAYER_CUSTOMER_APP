class FaqModel {
  const FaqModel({
    required this.id,
    required this.question,
    required this.answer,
    required this.sortOrder,
  });

  final int id;
  final String question;
  final String answer;
  final int sortOrder;

  factory FaqModel.fromJson(Map<String, dynamic> json) {
    return FaqModel(
      id: _asInt(json['id']) ?? 0,
      question: (json['question'] as String?) ?? '',
      answer: (json['answer'] as String?) ?? '',
      sortOrder: _asInt(json['sort_order']) ?? 0,
    );
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}

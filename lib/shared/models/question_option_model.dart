class QuestionOptionModel {
  final String id;
  final String questionId;
  final String text;
  final int orderIndex;
  final bool isCorrect;

  const QuestionOptionModel({
    required this.id,
    required this.questionId,
    required this.text,
    required this.orderIndex,
    required this.isCorrect,
  });

  factory QuestionOptionModel.fromJson(Map<String, dynamic> json) =>
      QuestionOptionModel(
        id: json['id'] as String,
        questionId: json['question_id'] as String,
        text: json['text'] as String,
        orderIndex: json['order_index'] as int,
        isCorrect: json['is_correct'] as bool,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'question_id': questionId,
        'text': text,
        'order_index': orderIndex,
        'is_correct': isCorrect,
      };

  QuestionOptionModel copyWith({
    String? id,
    String? questionId,
    String? text,
    int? orderIndex,
    bool? isCorrect,
  }) =>
      QuestionOptionModel(
        id: id ?? this.id,
        questionId: questionId ?? this.questionId,
        text: text ?? this.text,
        orderIndex: orderIndex ?? this.orderIndex,
        isCorrect: isCorrect ?? this.isCorrect,
      );
}

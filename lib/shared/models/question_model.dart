import 'question_option_model.dart';

class QuestionModel {
  final String id;
  final String examId;
  final String text;
  final int marks;
  final int orderIndex;
  final List<QuestionOptionModel> options;

  const QuestionModel({
    required this.id,
    required this.examId,
    required this.text,
    required this.marks,
    required this.orderIndex,
    required this.options,
  });

  QuestionOptionModel? get correctOption =>
      options.where((o) => o.isCorrect).firstOrNull;

  factory QuestionModel.fromJson(Map<String, dynamic> json) => QuestionModel(
        id: json['id'] as String,
        examId: json['exam_id'] as String,
        text: json['text'] as String,
        marks: json['marks'] as int,
        orderIndex: json['order_index'] as int,
        options: (json['options'] as List<dynamic>? ?? [])
            .map((o) => QuestionOptionModel.fromJson(o as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'exam_id': examId,
        'text': text,
        'marks': marks,
        'order_index': orderIndex,
        'options': options.map((o) => o.toJson()).toList(),
      };

  QuestionModel copyWith({
    String? id,
    String? examId,
    String? text,
    int? marks,
    int? orderIndex,
    List<QuestionOptionModel>? options,
  }) =>
      QuestionModel(
        id: id ?? this.id,
        examId: examId ?? this.examId,
        text: text ?? this.text,
        marks: marks ?? this.marks,
        orderIndex: orderIndex ?? this.orderIndex,
        options: options ?? this.options,
      );
}

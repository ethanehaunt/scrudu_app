class AttemptAnswerModel {
  final String id;
  final String attemptId;
  final String questionId;
  final String? selectedOptionId;
  final bool isCorrect;
  final int marksObtained;

  const AttemptAnswerModel({
    required this.id,
    required this.attemptId,
    required this.questionId,
    this.selectedOptionId,
    required this.isCorrect,
    required this.marksObtained,
  });

  factory AttemptAnswerModel.fromJson(Map<String, dynamic> json) =>
      AttemptAnswerModel(
        id: json['id'] as String,
        attemptId: json['attempt_id'] as String,
        questionId: json['question_id'] as String,
        selectedOptionId: json['selected_option_id'] as String?,
        isCorrect: json['is_correct'] as bool,
        marksObtained: json['marks_obtained'] as int,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'attempt_id': attemptId,
        'question_id': questionId,
        'selected_option_id': selectedOptionId,
        'is_correct': isCorrect,
        'marks_obtained': marksObtained,
      };

  AttemptAnswerModel copyWith({
    String? id,
    String? attemptId,
    String? questionId,
    String? selectedOptionId,
    bool? isCorrect,
    int? marksObtained,
  }) =>
      AttemptAnswerModel(
        id: id ?? this.id,
        attemptId: attemptId ?? this.attemptId,
        questionId: questionId ?? this.questionId,
        selectedOptionId: selectedOptionId ?? this.selectedOptionId,
        isCorrect: isCorrect ?? this.isCorrect,
        marksObtained: marksObtained ?? this.marksObtained,
      );
}

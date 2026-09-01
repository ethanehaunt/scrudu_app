import 'attempt_answer_model.dart';

enum AttemptStatus { inProgress, submitted, graded }

class ExamAttemptModel {
  final String id;
  final String examId;
  final String studentId;
  final int score;
  final int totalMarks;
  final double percentage;
  final AttemptStatus status;
  final List<AttemptAnswerModel> answers;
  final DateTime startedAt;
  final DateTime? submittedAt;

  const ExamAttemptModel({
    required this.id,
    required this.examId,
    required this.studentId,
    required this.score,
    required this.totalMarks,
    required this.percentage,
    required this.status,
    this.answers = const [],
    required this.startedAt,
    this.submittedAt,
  });

  bool get isPassed => percentage >= 70;

  factory ExamAttemptModel.fromJson(Map<String, dynamic> json) =>
      ExamAttemptModel(
        id: json['id'] as String,
        examId: json['exam_id'] as String,
        studentId: json['student_id'] as String,
        score: json['score'] as int,
        totalMarks: json['total_marks'] as int,
        percentage: (json['percentage'] as num).toDouble(),
        status: AttemptStatus.values.byName(json['status'] as String),
        answers: (json['answers'] as List<dynamic>? ?? [])
            .map((a) => AttemptAnswerModel.fromJson(a as Map<String, dynamic>))
            .toList(),
        startedAt: DateTime.parse(json['started_at'] as String),
        submittedAt: json['submitted_at'] != null
            ? DateTime.parse(json['submitted_at'] as String)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'exam_id': examId,
        'student_id': studentId,
        'score': score,
        'total_marks': totalMarks,
        'percentage': percentage,
        'status': status.name,
        'answers': answers.map((a) => a.toJson()).toList(),
        'started_at': startedAt.toIso8601String(),
        'submitted_at': submittedAt?.toIso8601String(),
      };

  ExamAttemptModel copyWith({
    String? id,
    String? examId,
    String? studentId,
    int? score,
    int? totalMarks,
    double? percentage,
    AttemptStatus? status,
    List<AttemptAnswerModel>? answers,
    DateTime? startedAt,
    DateTime? submittedAt,
  }) =>
      ExamAttemptModel(
        id: id ?? this.id,
        examId: examId ?? this.examId,
        studentId: studentId ?? this.studentId,
        score: score ?? this.score,
        totalMarks: totalMarks ?? this.totalMarks,
        percentage: percentage ?? this.percentage,
        status: status ?? this.status,
        answers: answers ?? this.answers,
        startedAt: startedAt ?? this.startedAt,
        submittedAt: submittedAt ?? this.submittedAt,
      );
}

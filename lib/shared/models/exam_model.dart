import '../../shared/widgets/status_badge.dart';
import 'question_model.dart';

class ExamModel {
  final String id;
  final String teacherId;
  final String? teacherName;
  final String title;
  final String description;
  final ExamStatus status;
  final int totalMarks;
  final int durationMinutes;
  final int questionCount;
  final List<QuestionModel> questions;
  final DateTime createdAt;
  final DateTime? publishedAt;
  final bool shuffleQuestions;
  final int maxAttempts;
  final double negativeMarksPerWrong;
  final DateTime? scheduledStart;
  final DateTime? scheduledEnd;

  const ExamModel({
    required this.id,
    required this.teacherId,
    this.teacherName,
    required this.title,
    required this.description,
    required this.status,
    required this.totalMarks,
    required this.durationMinutes,
    required this.questionCount,
    this.questions = const [],
    required this.createdAt,
    this.publishedAt,
    this.shuffleQuestions = false,
    this.maxAttempts = 0,
    this.negativeMarksPerWrong = 0,
    this.scheduledStart,
    this.scheduledEnd,
  });

  factory ExamModel.fromJson(Map<String, dynamic> json) => ExamModel(
        id: json['id'] as String,
        teacherId: json['teacher_id'] as String,
        teacherName: (json['profiles'] as Map<String, dynamic>?)?['name'] as String?,
        title: json['title'] as String,
        description: json['description'] as String,
        status: ExamStatus.values.byName(json['status'] as String),
        totalMarks: json['total_marks'] as int,
        durationMinutes: json['duration_minutes'] as int,
        questionCount: json['question_count'] as int,
        questions: (json['questions'] as List<dynamic>? ?? [])
            .map((q) => QuestionModel.fromJson(q as Map<String, dynamic>))
            .toList(),
        createdAt: DateTime.parse(json['created_at'] as String),
        publishedAt: json['published_at'] != null
            ? DateTime.parse(json['published_at'] as String)
            : null,
        shuffleQuestions: json['shuffle_questions'] as bool? ?? false,
        maxAttempts: json['max_attempts'] as int? ?? 0,
        negativeMarksPerWrong: (json['negative_marks_per_wrong'] as num?)?.toDouble() ?? 0,
        scheduledStart: json['scheduled_start'] != null
            ? DateTime.parse(json['scheduled_start'] as String)
            : null,
        scheduledEnd: json['scheduled_end'] != null
            ? DateTime.parse(json['scheduled_end'] as String)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'teacher_id': teacherId,
        'title': title,
        'description': description,
        'status': status.name,
        'total_marks': totalMarks,
        'duration_minutes': durationMinutes,
        'question_count': questionCount,
        'questions': questions.map((q) => q.toJson()).toList(),
        'created_at': createdAt.toIso8601String(),
        'published_at': publishedAt?.toIso8601String(),
        'shuffle_questions': shuffleQuestions,
        'max_attempts': maxAttempts,
        'negative_marks_per_wrong': negativeMarksPerWrong,
        'scheduled_start': scheduledStart?.toIso8601String(),
        'scheduled_end': scheduledEnd?.toIso8601String(),
      };

  ExamModel copyWith({
    String? id,
    String? teacherId,
    String? teacherName,
    String? title,
    String? description,
    ExamStatus? status,
    int? totalMarks,
    int? durationMinutes,
    int? questionCount,
    List<QuestionModel>? questions,
    DateTime? createdAt,
    DateTime? publishedAt,
    bool? shuffleQuestions,
    int? maxAttempts,
    double? negativeMarksPerWrong,
    DateTime? scheduledStart,
    DateTime? scheduledEnd,
    bool clearScheduledStart = false,
    bool clearScheduledEnd = false,
  }) =>
      ExamModel(
        id: id ?? this.id,
        teacherId: teacherId ?? this.teacherId,
        teacherName: teacherName ?? this.teacherName,
        title: title ?? this.title,
        description: description ?? this.description,
        status: status ?? this.status,
        totalMarks: totalMarks ?? this.totalMarks,
        durationMinutes: durationMinutes ?? this.durationMinutes,
        questionCount: questionCount ?? this.questionCount,
        questions: questions ?? this.questions,
        createdAt: createdAt ?? this.createdAt,
        publishedAt: publishedAt ?? this.publishedAt,
        shuffleQuestions: shuffleQuestions ?? this.shuffleQuestions,
        maxAttempts: maxAttempts ?? this.maxAttempts,
        negativeMarksPerWrong: negativeMarksPerWrong ?? this.negativeMarksPerWrong,
        scheduledStart: clearScheduledStart ? null : (scheduledStart ?? this.scheduledStart),
        scheduledEnd: clearScheduledEnd ? null : (scheduledEnd ?? this.scheduledEnd),
      );
}

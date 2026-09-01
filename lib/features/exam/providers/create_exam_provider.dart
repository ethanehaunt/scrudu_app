import 'package:flutter_riverpod/flutter_riverpod.dart';

// A single question being built in the create/edit flow.
class QuestionDraftModel {
  final String text;
  final int marks;
  final List<String> options; // exactly 4 option texts
  final int correctIndex;

  const QuestionDraftModel({
    this.text = '',
    this.marks = 2,
    this.options = const ['', '', '', ''],
    this.correctIndex = 0,
  });

  QuestionDraftModel copyWith({
    String? text,
    int? marks,
    List<String>? options,
    int? correctIndex,
  }) =>
      QuestionDraftModel(
        text: text ?? this.text,
        marks: marks ?? this.marks,
        options: options ?? this.options,
        correctIndex: correctIndex ?? this.correctIndex,
      );

  bool get isValid =>
      text.trim().isNotEmpty &&
      options.every((o) => o.trim().isNotEmpty) &&
      correctIndex >= 0 &&
      correctIndex < options.length;

  // Convert to the map format expected by SupabaseService
  Map<String, dynamic> toServiceMap() => {
        'text': text.trim(),
        'marks': marks,
        'options': options.asMap().entries.map((e) => {
              'text': e.value.trim(),
              'isCorrect': e.key == correctIndex,
            }).toList(),
      };
}

// Draft state that flows across create-exam steps 1→2→3.
class CreateExamDraft {
  final String title;
  final String description;
  final int durationMinutes;
  final int marksPerQuestion;
  final List<QuestionDraftModel> questions;
  final bool shuffleQuestions;
  final int maxAttempts;
  final double negativeMarksPerWrong;
  final DateTime? scheduledStart;
  final DateTime? scheduledEnd;

  const CreateExamDraft({
    this.title = '',
    this.description = '',
    this.durationMinutes = 30,
    this.marksPerQuestion = 2,
    this.questions = const [],
    this.shuffleQuestions = false,
    this.maxAttempts = 0,
    this.negativeMarksPerWrong = 0,
    this.scheduledStart,
    this.scheduledEnd,
  });

  CreateExamDraft copyWith({
    String? title,
    String? description,
    int? durationMinutes,
    int? marksPerQuestion,
    List<QuestionDraftModel>? questions,
    bool? shuffleQuestions,
    int? maxAttempts,
    double? negativeMarksPerWrong,
    DateTime? scheduledStart,
    DateTime? scheduledEnd,
    bool clearScheduledStart = false,
    bool clearScheduledEnd = false,
  }) =>
      CreateExamDraft(
        title: title ?? this.title,
        description: description ?? this.description,
        durationMinutes: durationMinutes ?? this.durationMinutes,
        marksPerQuestion: marksPerQuestion ?? this.marksPerQuestion,
        questions: questions ?? this.questions,
        shuffleQuestions: shuffleQuestions ?? this.shuffleQuestions,
        maxAttempts: maxAttempts ?? this.maxAttempts,
        negativeMarksPerWrong: negativeMarksPerWrong ?? this.negativeMarksPerWrong,
        scheduledStart: clearScheduledStart ? null : (scheduledStart ?? this.scheduledStart),
        scheduledEnd: clearScheduledEnd ? null : (scheduledEnd ?? this.scheduledEnd),
      );
}

final createExamDraftProvider =
    StateProvider<CreateExamDraft>((ref) => const CreateExamDraft());

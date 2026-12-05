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

  bool get isValid {
    final filled = options.where((o) => o.trim().isNotEmpty).toList();
    return text.trim().isNotEmpty &&
        filled.length >= 2 &&
        correctIndex >= 0 &&
        correctIndex < options.length &&
        options[correctIndex].trim().isNotEmpty;
  }

  // Convert to the map format expected by SupabaseService — empty options excluded
  Map<String, dynamic> toServiceMap() {
    final filledOpts = options.asMap().entries
        .where((e) => e.value.trim().isNotEmpty)
        .toList();
    final correctText = options[correctIndex].trim();
    return {
      'text': text.trim(),
      'marks': marks,
      'options': filledOpts.map((e) => {
            'text': e.value.trim(),
            'isCorrect': e.value.trim() == correctText,
          }).toList(),
    };
  }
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
  final int passThreshold;
  final String? classId;
  final int? questionPoolSize;
  final String resultReleaseMode; // 'immediate' | 'scheduled'
  final DateTime? resultReleasedAt;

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
    this.passThreshold = 70,
    this.classId,
    this.questionPoolSize,
    this.resultReleaseMode = 'immediate',
    this.resultReleasedAt,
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
    int? passThreshold,
    String? classId,
    int? questionPoolSize,
    String? resultReleaseMode,
    DateTime? resultReleasedAt,
    bool clearScheduledStart = false,
    bool clearScheduledEnd = false,
    bool clearClassId = false,
    bool clearQuestionPoolSize = false,
    bool clearResultReleasedAt = false,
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
        passThreshold: passThreshold ?? this.passThreshold,
        classId: clearClassId ? null : (classId ?? this.classId),
        questionPoolSize: clearQuestionPoolSize ? null : (questionPoolSize ?? this.questionPoolSize),
        resultReleaseMode: resultReleaseMode ?? this.resultReleaseMode,
        resultReleasedAt: clearResultReleasedAt ? null : (resultReleasedAt ?? this.resultReleasedAt),
      );
}

final createExamDraftProvider =
    StateProvider<CreateExamDraft>((ref) => const CreateExamDraft());

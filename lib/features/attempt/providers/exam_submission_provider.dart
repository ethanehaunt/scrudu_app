import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/services/offline_service.dart';
import '../../../core/services/supabase_service.dart';
import '../../../shared/models/exam_attempt_model.dart';
import '../../../shared/models/attempt_answer_model.dart';
import 'exam_taking_provider.dart';

// Grades the active session, saves the result to Supabase + local state,
// clears the session, and returns the new attempt's ID.
Future<String> gradeAndSaveAttempt(WidgetRef ref) async {
  final session = ref.read(examSessionProvider);
  if (session == null) throw StateError('No active exam session to submit.');

  final exam = ref
      .read(examsListProvider)
      .firstWhere((e) => e.id == session.examId);
  final student = ref.read(currentUserProvider);

  double score = 0;
  int totalMarks = 0;
  final answerModels = <AttemptAnswerModel>[];
  final startedAt = session.startedAt;
  final negMarks = exam.negativeMarksPerWrong;

  for (int i = 0; i < exam.questions.length; i++) {
    final q = exam.questions[i];
    final selectedId = session.answers[q.id];
    final isCorrect = selectedId != null &&
        q.options.any((o) => o.id == selectedId && o.isCorrect);
    final isWrong = selectedId != null && !isCorrect;
    final double marks = isCorrect
        ? q.marks.toDouble()
        : (isWrong ? -negMarks : 0.0);

    score += marks;
    totalMarks += q.marks;

    answerModels.add(AttemptAnswerModel(
      id: '',
      attemptId: '',
      questionId: q.id,
      selectedOptionId: selectedId,
      isCorrect: isCorrect,
      marksObtained: marks.toInt(),
    ));
  }

  // Floor score at 0
  if (score < 0) score = 0;

  final percentage =
      totalMarks > 0 ? (score / totalMarks) * 100.0 : 0.0;

  final service = ref.read(supabaseServiceProvider);
  final ExamAttemptModel savedAttempt;
  if (session.attemptId.isNotEmpty) {
    // Attempt row already exists — just finalize it.
    savedAttempt = await service.finalizeAttempt(
      attemptId: session.attemptId,
      score: score.toInt(),
      totalMarks: totalMarks,
      percentage: percentage,
      answers: answerModels,
    );
  } else {
    // Fallback: startAttempt handles the unique constraint — returns existing
    // in-progress row if one exists, or creates a new one.
    final attemptId = await service.startAttempt(
      examId: exam.id,
      studentId: student.id,
      startedAt: startedAt,
      maxAttempts: exam.maxAttempts,
      scheduledStart: exam.scheduledStart,
      scheduledEnd: exam.scheduledEnd,
    );
    savedAttempt = await service.finalizeAttempt(
      attemptId: attemptId,
      score: score.toInt(),
      totalMarks: totalMarks,
      percentage: percentage,
      answers: answerModels,
    );
  }

  // Update local cache
  ref.read(studentAttemptsProvider.notifier).addAttempt(savedAttempt);
  ref.read(examSessionProvider.notifier).clearSession();

  return savedAttempt.id;
}

// Grades the current session locally (no Supabase calls) and returns a
// PendingSubmission ready to be queued by OfflineService.
PendingSubmission gradeLocally(WidgetRef ref) {
  final session = ref.read(examSessionProvider);
  if (session == null) throw StateError('No active exam session to grade.');

  final exam = ref
      .read(examsListProvider)
      .firstWhere((e) => e.id == session.examId);
  final student = ref.read(currentUserProvider);
  final negMarks = exam.negativeMarksPerWrong;

  double score = 0;
  int totalMarks = 0;
  final answers = <Map<String, dynamic>>[];

  for (final q in exam.questions) {
    final selectedId = session.answers[q.id];
    final isCorrect = selectedId != null &&
        q.options.any((o) => o.id == selectedId && o.isCorrect);
    final isWrong = selectedId != null && !isCorrect;
    final double marks = isCorrect
        ? q.marks.toDouble()
        : (isWrong ? -negMarks : 0.0);

    score += marks;
    totalMarks += q.marks;

    answers.add({
      'questionId': q.id,
      'selectedOptionId': selectedId,
      'isCorrect': isCorrect,
      'marksObtained': marks.toInt(),
    });
  }

  if (score < 0) score = 0;
  final percentage = totalMarks > 0 ? (score / totalMarks) * 100.0 : 0.0;

  return PendingSubmission(
    examId: exam.id,
    studentId: student.id,
    attemptId: session.attemptId,
    score: score.toInt(),
    totalMarks: totalMarks,
    percentage: percentage,
    submittedAt: DateTime.now().toIso8601String(),
    answers: answers,
  );
}

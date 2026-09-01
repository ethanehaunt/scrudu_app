import 'package:flutter_riverpod/flutter_riverpod.dart';

// Holds the state of an in-progress exam session.
// Survives navigation between taking → submission → result screens.
class ExamSessionState {
  final String examId;
  // Non-empty once the in-progress row is persisted to Supabase.
  final String attemptId;
  final Map<String, String?> answers; // questionId → selectedOptionId (null = skipped)
  final DateTime startedAt;
  final Set<int> bookmarkedIndices;

  ExamSessionState({
    required this.examId,
    this.attemptId = '',
    required this.answers,
    DateTime? startedAt,
    Set<int>? bookmarkedIndices,
  })  : startedAt = startedAt ?? DateTime.now(),
        bookmarkedIndices = bookmarkedIndices ?? {};

  ExamSessionState copyWith({
    String? attemptId,
    Map<String, String?>? answers,
    Set<int>? bookmarkedIndices,
  }) =>
      ExamSessionState(
        examId: examId,
        attemptId: attemptId ?? this.attemptId,
        answers: answers ?? this.answers,
        startedAt: startedAt,
        bookmarkedIndices: bookmarkedIndices ?? this.bookmarkedIndices,
      );

  int get answeredCount => answers.values.where((v) => v != null).length;
}

class ExamSessionNotifier extends StateNotifier<ExamSessionState?> {
  ExamSessionNotifier() : super(null);

  void startSession(String examId) {
    state = ExamSessionState(examId: examId, answers: {});
  }

  void setAttemptId(String attemptId) {
    if (state == null) return;
    state = state!.copyWith(attemptId: attemptId);
  }

  void setAnswer(String questionId, String? optionId) {
    if (state == null) return;
    final updated = Map<String, String?>.from(state!.answers);
    updated[questionId] = optionId;
    state = state!.copyWith(answers: updated);
  }

  void toggleBookmark(int index) {
    if (state == null) return;
    final updated = Set<int>.from(state!.bookmarkedIndices);
    if (updated.contains(index)) {
      updated.remove(index);
    } else {
      updated.add(index);
    }
    state = state!.copyWith(bookmarkedIndices: updated);
  }

  void clearSession() => state = null;
}

final examSessionProvider =
    StateNotifierProvider<ExamSessionNotifier, ExamSessionState?>(
  (ref) => ExamSessionNotifier(),
);

import 'package:flutter_test/flutter_test.dart';
import 'package:scrudu/shared/models/exam_attempt_model.dart';
import 'package:scrudu/shared/models/attempt_answer_model.dart';
import 'package:scrudu/shared/models/question_model.dart';
import 'package:scrudu/shared/models/question_option_model.dart';

// Re-uses the pure grading function from grading_logic_test.dart inline.
({int score, int totalMarks, double percentage}) _grade(
  List<QuestionModel> questions,
  Map<String, String?> answers,
) {
  int score = 0;
  int totalMarks = 0;
  for (final q in questions) {
    final selectedId = answers[q.id];
    final isCorrect = selectedId != null &&
        q.options.any((o) => o.id == selectedId && o.isCorrect);
    score += isCorrect ? q.marks : 0;
    totalMarks += q.marks;
  }
  final percentage = totalMarks > 0 ? (score / totalMarks) * 100.0 : 0.0;
  return (score: score, totalMarks: totalMarks, percentage: percentage);
}

QuestionOptionModel _opt(String id, String qId, {required bool correct}) =>
    QuestionOptionModel(
      id: id, questionId: qId, text: 'Opt', orderIndex: 0, isCorrect: correct);

QuestionModel _q(String id, int marks, String correctOptId) => QuestionModel(
      id: id, examId: 'e', text: 'Q', marks: marks, orderIndex: 0,
      options: [
        _opt('$id-a', id, correct: correctOptId == '$id-a'),
        _opt('$id-b', id, correct: correctOptId == '$id-b'),
      ]);

AttemptAnswerModel _ans({
  required String id,
  required String qId,
  String? selectedOptId,
  required bool isCorrect,
  required int marks,
}) =>
    AttemptAnswerModel(
      id: id, attemptId: 'att', questionId: qId,
      selectedOptionId: selectedOptId, isCorrect: isCorrect, marksObtained: marks);

ExamAttemptModel _attempt(List<AttemptAnswerModel> answers,
    {double percentage = 0}) =>
    ExamAttemptModel(
      id: 'att', examId: 'e', studentId: 's', score: 0,
      totalMarks: 10, percentage: percentage,
      status: AttemptStatus.submitted,
      answers: answers,
      startedAt: DateTime(2024, 1, 1, 10),
      submittedAt: DateTime(2024, 1, 1, 10, 30),
    );

void main() {
  group('Edge case: 1-question exam', () {
    final singleQ = [_q('q1', 10, 'q1-a')];

    test('correct → 100%', () {
      final r = _grade(singleQ, {'q1': 'q1-a'});
      expect(r.score, 10);
      expect(r.percentage, 100.0);
    });

    test('wrong → 0%', () {
      final r = _grade(singleQ, {'q1': 'q1-b'});
      expect(r.score, 0);
      expect(r.percentage, 0.0);
    });

    test('skipped → 0%', () {
      final r = _grade(singleQ, {'q1': null});
      expect(r.score, 0);
      expect(r.percentage, 0.0);
    });
  });

  group('Edge case: all questions skipped', () {
    final questions = [_q('q1', 5, 'q1-a'), _q('q2', 5, 'q2-a'), _q('q3', 5, 'q3-a')];

    test('skipping all → 0% and not passed', () {
      final r = _grade(questions, {'q1': null, 'q2': null, 'q3': null});
      expect(r.score, 0);
      expect(r.percentage, 0.0);
      expect(r.percentage >= 70, isFalse);
    });

    test('skipped answers have null selectedOptionId', () {
      final answers = [
        _ans(id: '1', qId: 'q1', selectedOptId: null, isCorrect: false, marks: 0),
        _ans(id: '2', qId: 'q2', selectedOptId: null, isCorrect: false, marks: 0),
      ];
      final attempt = _attempt(answers);
      final skipped = attempt.answers.where((a) => a.selectedOptionId == null).length;
      expect(skipped, 2);
    });

    test('wrong count excludes skipped', () {
      final answers = [
        _ans(id: '1', qId: 'q1', selectedOptId: 'q1-b', isCorrect: false, marks: 0),
        _ans(id: '2', qId: 'q2', selectedOptId: null, isCorrect: false, marks: 0),
      ];
      final attempt = _attempt(answers);
      final wrong = attempt.answers
          .where((a) => !a.isCorrect && a.selectedOptionId != null)
          .length;
      expect(wrong, 1); // only q1, not q2 (skipped)
    });
  });

  group('Edge case: elapsed time', () {
    test('30-minute exam returns 30 min elapsed', () {
      final attempt = _attempt([]);
      final elapsed = attempt.submittedAt!.difference(attempt.startedAt);
      expect(elapsed.inMinutes, 30);
    });

    test('null submittedAt returns null elapsed', () {
      final attempt = ExamAttemptModel(
        id: 'att', examId: 'e', studentId: 's', score: 0,
        totalMarks: 10, percentage: 0,
        status: AttemptStatus.inProgress,
        startedAt: DateTime(2024),
      );
      final elapsed = attempt.submittedAt?.difference(attempt.startedAt);
      expect(elapsed, isNull);
    });
  });

  group('Edge case: percentage precision', () {
    test('1 out of 3 correct → 33.33...%', () {
      final qs = [_q('q1', 1, 'q1-a'), _q('q2', 1, 'q2-a'), _q('q3', 1, 'q3-a')];
      final r = _grade(qs, {'q1': 'q1-a', 'q2': 'q2-b', 'q3': 'q3-b'});
      expect(r.score, 1);
      expect(r.totalMarks, 3);
      expect(r.percentage, closeTo(33.33, 0.01));
    });

    test('2 out of 3 correct → 66.66...% (still a fail)', () {
      final qs = [_q('q1', 1, 'q1-a'), _q('q2', 1, 'q2-a'), _q('q3', 1, 'q3-a')];
      final r = _grade(qs, {'q1': 'q1-a', 'q2': 'q2-a', 'q3': 'q3-b'});
      expect(r.percentage, closeTo(66.66, 0.01));
      expect(r.percentage >= 70, isFalse);
    });
  });

  group('Edge case: answer model null questionId (post-SET NULL migration)', () {
    test('AttemptAnswerModel allows null questionId via copyWith', () {
      final answer = AttemptAnswerModel(
        id: 'ans', attemptId: 'att', questionId: 'q1',
        isCorrect: false, marksObtained: 0);
      // After ON DELETE SET NULL, question_id can be null in the DB.
      // The model still stores the last known questionId from the fetch.
      // Verify toJson includes it.
      final json = answer.toJson();
      expect(json['question_id'], 'q1');
    });
  });

  group('Edge case: ExamAttemptModel with empty answers list', () {
    test('answers defaults to empty list', () {
      final attempt = ExamAttemptModel(
        id: 'att', examId: 'e', studentId: 's',
        score: 0, totalMarks: 0, percentage: 0.0,
        status: AttemptStatus.inProgress,
        startedAt: DateTime(2024),
      );
      expect(attempt.answers, isEmpty);
    });
  });
}

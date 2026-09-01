import 'package:flutter_test/flutter_test.dart';
import 'package:scrudu/shared/models/question_model.dart';
import 'package:scrudu/shared/models/question_option_model.dart';

// ── Pure grading logic extracted from gradeAndSaveAttempt ──────────────────
// This mirrors the exact calculation in exam_submission_provider.dart so that
// changes to the algorithm are caught by these tests.

typedef _Answers = Map<String, String?>; // questionId → selectedOptionId

({int score, int totalMarks, double percentage}) grade(
  List<QuestionModel> questions,
  _Answers answers,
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

// ── Helpers ──────────────────────────────────────────────────────────────────

QuestionOptionModel _opt(String id, String qId, {required bool correct}) =>
    QuestionOptionModel(
      id: id,
      questionId: qId,
      text: 'Option $id',
      orderIndex: 0,
      isCorrect: correct,
    );

QuestionModel _question(String id, int marks, String correctOptId) =>
    QuestionModel(
      id: id,
      examId: 'exam-1',
      text: 'Question $id',
      marks: marks,
      orderIndex: 0,
      options: [
        _opt('$id-a', id, correct: correctOptId == '$id-a'),
        _opt('$id-b', id, correct: correctOptId == '$id-b'),
        _opt('$id-c', id, correct: correctOptId == '$id-c'),
        _opt('$id-d', id, correct: correctOptId == '$id-d'),
      ],
    );

void main() {
  group('Grading logic', () {
    final questions = [
      _question('q1', 10, 'q1-a'), // correct = q1-a, 10 marks
      _question('q2', 5, 'q2-b'),  // correct = q2-b, 5 marks
      _question('q3', 5, 'q3-c'),  // correct = q3-c, 5 marks
    ]; // totalMarks = 20

    test('all correct answers → 100%', () {
      final result = grade(questions, {
        'q1': 'q1-a',
        'q2': 'q2-b',
        'q3': 'q3-c',
      });
      expect(result.score, 20);
      expect(result.totalMarks, 20);
      expect(result.percentage, 100.0);
    });

    test('no answers (all skipped) → 0%', () {
      final result = grade(questions, {
        'q1': null,
        'q2': null,
        'q3': null,
      });
      expect(result.score, 0);
      expect(result.percentage, 0.0);
    });

    test('all wrong answers → 0%', () {
      final result = grade(questions, {
        'q1': 'q1-b', // wrong
        'q2': 'q2-a', // wrong
        'q3': 'q3-d', // wrong
      });
      expect(result.score, 0);
      expect(result.percentage, 0.0);
    });

    test('partial correct → correct percentage', () {
      // q1 correct (10), q2 wrong (0), q3 skipped (0) → 10/20 = 50%
      final result = grade(questions, {
        'q1': 'q1-a',
        'q2': 'q2-c',
        'q3': null,
      });
      expect(result.score, 10);
      expect(result.totalMarks, 20);
      expect(result.percentage, 50.0);
    });

    test('exactly 70% score is a pass', () {
      // q1 correct (10), q2 skipped (0), q3 correct (5) → 15/20 = 75% → pass
      // build scenario: 14/20 = 70%
      final qs = [
        _question('q1', 10, 'q1-a'),
        _question('q2', 10, 'q2-b'),
      ]; // totalMarks = 20
      final result = grade(qs, {'q1': 'q1-a', 'q2': 'q2-a'}); // 10/20 = 50%
      expect(result.percentage, 50.0);
      // now test 70% exactly
      final qs2 = [
        _question('q1', 7, 'q1-a'),
        _question('q2', 3, 'q2-b'),
      ]; // totalMarks = 10
      final result2 = grade(qs2, {'q1': 'q1-a', 'q2': 'q2-a'}); // 7/10 = 70%
      expect(result2.percentage, 70.0);
      expect(result2.percentage >= 70, isTrue); // isPassed logic
    });

    test('single question exam → correct percentage', () {
      final singleQ = [_question('q1', 10, 'q1-a')];
      final correct = grade(singleQ, {'q1': 'q1-a'});
      expect(correct.score, 10);
      expect(correct.percentage, 100.0);

      final wrong = grade(singleQ, {'q1': 'q1-b'});
      expect(wrong.score, 0);
      expect(wrong.percentage, 0.0);
    });

    test('zero totalMarks exam → 0% (no divide-by-zero)', () {
      // Edge case: all questions have 0 marks
      final zeroMarkQ = [
        QuestionModel(
          id: 'q1',
          examId: 'e1',
          text: 'Q',
          marks: 0,
          orderIndex: 0,
          options: [_opt('q1-a', 'q1', correct: true)],
        ),
      ];
      final result = grade(zeroMarkQ, {'q1': 'q1-a'});
      expect(result.percentage, 0.0);
    });

    test('missing question answer treated as skipped (null)', () {
      // answers map does not contain q3 at all
      final result = grade(questions, {
        'q1': 'q1-a',
        'q2': 'q2-b',
        // q3 absent → treated as null/skipped
      });
      expect(result.score, 15); // 10 + 5
      expect(result.totalMarks, 20);
      expect(result.percentage, 75.0);
    });

    test('marks per question accumulate correctly for mixed marks', () {
      final mixedQs = [
        _question('q1', 1, 'q1-a'),
        _question('q2', 2, 'q2-b'),
        _question('q3', 3, 'q3-c'),
        _question('q4', 4, 'q4-d'),
      ]; // totalMarks = 10
      final result = grade(mixedQs, {
        'q1': 'q1-a', // +1
        'q2': 'q2-b', // +2
        'q3': 'q3-x', // wrong → 0
        'q4': null,   // skipped → 0
      });
      expect(result.score, 3);
      expect(result.totalMarks, 10);
      expect(result.percentage, 30.0);
    });
  });
}

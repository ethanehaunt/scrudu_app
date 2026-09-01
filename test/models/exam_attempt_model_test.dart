import 'package:flutter_test/flutter_test.dart';
import 'package:scrudu/shared/models/exam_attempt_model.dart';
import 'package:scrudu/shared/models/attempt_answer_model.dart';

void main() {
  final baseJson = {
    'id': 'attempt-001',
    'exam_id': 'exam-abc',
    'student_id': 'student-xyz',
    'score': 35,
    'total_marks': 50,
    'percentage': 70.0,
    'status': 'submitted',
    'answers': [],
    'started_at': '2024-05-01T10:00:00.000Z',
    'submitted_at': '2024-05-01T10:28:00.000Z',
  };

  group('ExamAttemptModel.fromJson', () {
    test('parses all fields', () {
      final attempt = ExamAttemptModel.fromJson(baseJson);
      expect(attempt.id, 'attempt-001');
      expect(attempt.examId, 'exam-abc');
      expect(attempt.studentId, 'student-xyz');
      expect(attempt.score, 35);
      expect(attempt.totalMarks, 50);
      expect(attempt.percentage, 70.0);
      expect(attempt.status, AttemptStatus.submitted);
      expect(attempt.answers, isEmpty);
      expect(attempt.submittedAt, DateTime.parse('2024-05-01T10:28:00.000Z'));
    });

    test('allows null submittedAt for in-progress attempt', () {
      final attempt = ExamAttemptModel.fromJson({
        ...baseJson,
        'status': 'inProgress',
        'submitted_at': null,
      });
      expect(attempt.submittedAt, isNull);
    });

    test('parses nested answers', () {
      final json = {
        ...baseJson,
        'answers': [
          {
            'id': 'ans-1',
            'attempt_id': 'attempt-001',
            'question_id': 'q-1',
            'selected_option_id': 'opt-a',
            'is_correct': true,
            'marks_obtained': 10,
          },
        ],
      };
      final attempt = ExamAttemptModel.fromJson(json);
      expect(attempt.answers, hasLength(1));
      expect(attempt.answers.first.isCorrect, isTrue);
      expect(attempt.answers.first.marksObtained, 10);
    });
  });

  group('ExamAttemptModel.isPassed', () {
    test('returns true at exactly 70%', () {
      final attempt = ExamAttemptModel.fromJson(baseJson);
      expect(attempt.isPassed, isTrue);
    });

    test('returns true above 70%', () {
      final attempt = ExamAttemptModel.fromJson({...baseJson, 'percentage': 85.0});
      expect(attempt.isPassed, isTrue);
    });

    test('returns false below 70%', () {
      final attempt = ExamAttemptModel.fromJson({...baseJson, 'percentage': 69.9});
      expect(attempt.isPassed, isFalse);
    });

    test('returns false at 0%', () {
      final attempt = ExamAttemptModel.fromJson({...baseJson, 'percentage': 0.0});
      expect(attempt.isPassed, isFalse);
    });
  });

  group('ExamAttemptModel.toJson round-trip', () {
    test('stable after serialization', () {
      final original = ExamAttemptModel.fromJson(baseJson);
      final copy = ExamAttemptModel.fromJson(original.toJson());
      expect(copy.id, original.id);
      expect(copy.score, original.score);
      expect(copy.percentage, original.percentage);
      expect(copy.status, original.status);
      expect(copy.submittedAt, original.submittedAt);
    });
  });

  group('Answer stats helpers', () {
    ExamAttemptModel makeAttempt(List<AttemptAnswerModel> answers) =>
        ExamAttemptModel.fromJson({
          ...baseJson,
          'answers': answers.map((a) => a.toJson()).toList(),
        });

    AttemptAnswerModel makeAnswer({
      required String id,
      bool isCorrect = false,
      int marks = 0,
      String? selectedOptionId,
    }) =>
        AttemptAnswerModel(
          id: id,
          attemptId: 'attempt-001',
          questionId: 'q-$id',
          selectedOptionId: selectedOptionId,
          isCorrect: isCorrect,
          marksObtained: marks,
        );

    test('correct count matches answers with isCorrect=true', () {
      final attempt = makeAttempt([
        makeAnswer(id: '1', isCorrect: true, marks: 10, selectedOptionId: 'opt-a'),
        makeAnswer(id: '2', isCorrect: false, selectedOptionId: 'opt-b'),
        makeAnswer(id: '3'), // skipped
      ]);
      final correct = attempt.answers.where((a) => a.isCorrect).length;
      expect(correct, 1);
    });

    test('wrong count excludes skipped answers', () {
      final attempt = makeAttempt([
        makeAnswer(id: '1', isCorrect: true, marks: 10, selectedOptionId: 'opt-a'),
        makeAnswer(id: '2', isCorrect: false, selectedOptionId: 'opt-b'),
        makeAnswer(id: '3'), // skipped — no selectedOptionId
      ]);
      final wrong = attempt.answers
          .where((a) => !a.isCorrect && a.selectedOptionId != null)
          .length;
      expect(wrong, 1);
    });

    test('skipped count is answers with null selectedOptionId', () {
      final attempt = makeAttempt([
        makeAnswer(id: '1', selectedOptionId: 'opt-a'),
        makeAnswer(id: '2'), // skipped
        makeAnswer(id: '3'), // skipped
      ]);
      final skipped = attempt.answers.where((a) => a.selectedOptionId == null).length;
      expect(skipped, 2);
    });

    test('elapsed time computed from startedAt and submittedAt', () {
      final attempt = ExamAttemptModel.fromJson(baseJson);
      final elapsed = attempt.submittedAt!.difference(attempt.startedAt);
      expect(elapsed.inMinutes, 28);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:scrudu/shared/models/attempt_answer_model.dart';

void main() {
  final baseJson = {
    'id': 'ans-001',
    'attempt_id': 'attempt-abc',
    'question_id': 'q-001',
    'selected_option_id': 'opt-b',
    'is_correct': true,
    'marks_obtained': 5,
  };

  group('AttemptAnswerModel.fromJson', () {
    test('parses all fields', () {
      final answer = AttemptAnswerModel.fromJson(baseJson);
      expect(answer.id, 'ans-001');
      expect(answer.attemptId, 'attempt-abc');
      expect(answer.questionId, 'q-001');
      expect(answer.selectedOptionId, 'opt-b');
      expect(answer.isCorrect, isTrue);
      expect(answer.marksObtained, 5);
    });

    test('allows null selectedOptionId for skipped questions', () {
      final answer = AttemptAnswerModel.fromJson({
        ...baseJson,
        'selected_option_id': null,
        'is_correct': false,
        'marks_obtained': 0,
      });
      expect(answer.selectedOptionId, isNull);
      expect(answer.isCorrect, isFalse);
      expect(answer.marksObtained, 0);
    });
  });

  group('AttemptAnswerModel.toJson', () {
    test('round-trips correctly', () {
      final original = AttemptAnswerModel.fromJson(baseJson);
      final copy = AttemptAnswerModel.fromJson(original.toJson());
      expect(copy.id, original.id);
      expect(copy.selectedOptionId, original.selectedOptionId);
      expect(copy.isCorrect, original.isCorrect);
      expect(copy.marksObtained, original.marksObtained);
    });

    test('serializes null selectedOptionId', () {
      final answer = AttemptAnswerModel.fromJson({
        ...baseJson,
        'selected_option_id': null,
      });
      expect(answer.toJson()['selected_option_id'], isNull);
    });
  });

  group('AttemptAnswerModel.copyWith', () {
    test('changes only specified fields', () {
      final original = AttemptAnswerModel.fromJson(baseJson);
      final updated = original.copyWith(isCorrect: false, marksObtained: 0);
      expect(updated.isCorrect, isFalse);
      expect(updated.marksObtained, 0);
      expect(updated.id, original.id);
      expect(updated.questionId, original.questionId);
    });
  });
}

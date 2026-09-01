import 'package:flutter_test/flutter_test.dart';
import 'package:scrudu/shared/models/question_model.dart';
import 'package:scrudu/shared/models/question_option_model.dart';

void main() {
  final baseJson = {
    'id': 'q-001',
    'exam_id': 'exam-abc',
    'text': 'What is 2 + 2?',
    'marks': 5,
    'order_index': 0,
    'options': [
      {
        'id': 'opt-a',
        'question_id': 'q-001',
        'text': '3',
        'order_index': 0,
        'is_correct': false,
      },
      {
        'id': 'opt-b',
        'question_id': 'q-001',
        'text': '4',
        'order_index': 1,
        'is_correct': true,
      },
      {
        'id': 'opt-c',
        'question_id': 'q-001',
        'text': '5',
        'order_index': 2,
        'is_correct': false,
      },
      {
        'id': 'opt-d',
        'question_id': 'q-001',
        'text': '6',
        'order_index': 3,
        'is_correct': false,
      },
    ],
  };

  group('QuestionModel.fromJson', () {
    test('parses all fields', () {
      final q = QuestionModel.fromJson(baseJson);
      expect(q.id, 'q-001');
      expect(q.examId, 'exam-abc');
      expect(q.text, 'What is 2 + 2?');
      expect(q.marks, 5);
      expect(q.orderIndex, 0);
      expect(q.options, hasLength(4));
    });

    test('parses empty options list', () {
      final q = QuestionModel.fromJson({...baseJson, 'options': []});
      expect(q.options, isEmpty);
    });
  });

  group('QuestionModel.correctOption', () {
    test('returns the option marked isCorrect', () {
      final q = QuestionModel.fromJson(baseJson);
      expect(q.correctOption, isNotNull);
      expect(q.correctOption!.id, 'opt-b');
      expect(q.correctOption!.text, '4');
    });

    test('returns null when no correct option exists', () {
      final noCorrectOptions = (baseJson['options'] as List)
          .map((o) => {...(o as Map<String, dynamic>), 'is_correct': false})
          .toList();
      final q = QuestionModel.fromJson({...baseJson, 'options': noCorrectOptions});
      expect(q.correctOption, isNull);
    });
  });

  group('QuestionModel round-trip', () {
    test('toJson → fromJson is stable', () {
      final original = QuestionModel.fromJson(baseJson);
      final copy = QuestionModel.fromJson(original.toJson());
      expect(copy.id, original.id);
      expect(copy.marks, original.marks);
      expect(copy.options, hasLength(original.options.length));
      expect(copy.correctOption?.id, original.correctOption?.id);
    });
  });

  group('QuestionOptionModel', () {
    test('fromJson parses correctly', () {
      final opt = QuestionOptionModel.fromJson({
        'id': 'opt-a',
        'question_id': 'q-001',
        'text': '3',
        'order_index': 0,
        'is_correct': false,
      });
      expect(opt.id, 'opt-a');
      expect(opt.isCorrect, isFalse);
    });

    test('toJson round-trip is stable', () {
      final opt = QuestionOptionModel.fromJson({
        'id': 'opt-b',
        'question_id': 'q-001',
        'text': '4',
        'order_index': 1,
        'is_correct': true,
      });
      final copy = QuestionOptionModel.fromJson(opt.toJson());
      expect(copy.id, opt.id);
      expect(copy.isCorrect, opt.isCorrect);
    });
  });
}

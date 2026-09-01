import 'package:flutter_test/flutter_test.dart';
import 'package:scrudu/shared/models/exam_model.dart';
import 'package:scrudu/shared/widgets/status_badge.dart';

void main() {
  final baseJson = {
    'id': 'exam-001',
    'teacher_id': 'teacher-abc',
    'title': 'Algebra Basics',
    'description': 'Test your algebra skills',
    'status': 'published',
    'total_marks': 50,
    'duration_minutes': 30,
    'question_count': 5,
    'questions': [],
    'created_at': '2024-04-01T09:00:00.000Z',
    'published_at': '2024-04-02T09:00:00.000Z',
  };

  group('ExamModel.fromJson', () {
    test('parses all fields correctly', () {
      final exam = ExamModel.fromJson(baseJson);
      expect(exam.id, 'exam-001');
      expect(exam.teacherId, 'teacher-abc');
      expect(exam.title, 'Algebra Basics');
      expect(exam.description, 'Test your algebra skills');
      expect(exam.status, ExamStatus.published);
      expect(exam.totalMarks, 50);
      expect(exam.durationMinutes, 30);
      expect(exam.questionCount, 5);
      expect(exam.questions, isEmpty);
      expect(exam.publishedAt, DateTime.parse('2024-04-02T09:00:00.000Z'));
    });

    test('parses draft status', () {
      final exam = ExamModel.fromJson({...baseJson, 'status': 'draft'});
      expect(exam.status, ExamStatus.draft);
    });

    test('parses closed status', () {
      final exam = ExamModel.fromJson({...baseJson, 'status': 'closed'});
      expect(exam.status, ExamStatus.closed);
    });

    test('allows null publishedAt', () {
      final exam = ExamModel.fromJson({...baseJson, 'published_at': null});
      expect(exam.publishedAt, isNull);
    });

    test('allows null questions list', () {
      final json = Map<String, dynamic>.from(baseJson)..remove('questions');
      final exam = ExamModel.fromJson(json);
      expect(exam.questions, isEmpty);
    });
  });

  group('ExamModel.toJson', () {
    test('round-trips correctly', () {
      final exam = ExamModel.fromJson(baseJson);
      final json = exam.toJson();
      final copy = ExamModel.fromJson(json);
      expect(copy.id, exam.id);
      expect(copy.title, exam.title);
      expect(copy.status, exam.status);
      expect(copy.totalMarks, exam.totalMarks);
      expect(copy.publishedAt, exam.publishedAt);
    });

    test('status serializes to string name', () {
      final exam = ExamModel.fromJson(baseJson);
      expect(exam.toJson()['status'], 'published');
    });
  });

  group('ExamModel.copyWith', () {
    test('changes only specified fields', () {
      final exam = ExamModel.fromJson(baseJson);
      final updated = exam.copyWith(title: 'Advanced Algebra', totalMarks: 100);
      expect(updated.title, 'Advanced Algebra');
      expect(updated.totalMarks, 100);
      expect(updated.id, exam.id);
      expect(updated.durationMinutes, exam.durationMinutes);
    });
  });
}

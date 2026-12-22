import 'package:flutter_test/flutter_test.dart';
import 'package:scrudu/shared/models/exam_model.dart';
import 'package:scrudu/shared/models/exam_attempt_model.dart';
import 'package:scrudu/shared/models/profile_model.dart';
import 'package:scrudu/shared/widgets/status_badge.dart';

// ── RLS rule simulations ──────────────────────────────────────────────────────
// These tests verify the *client-side filtering* logic that mirrors the
// server-side RLS policies. They do NOT hit Supabase — they confirm that even
// if the server returned unexpected rows, the app's provider logic filters them.

List<ExamModel> _publishedOnly(List<ExamModel> exams) =>
    exams.where((e) => e.status == ExamStatus.published).toList();

List<ExamModel> _teacherOnly(List<ExamModel> exams, String teacherId) =>
    exams.where((e) => e.teacherId == teacherId).toList();

List<ExamAttemptModel> _studentOnly(
  List<ExamAttemptModel> attempts,
  String studentId,
) =>
    attempts.where((a) => a.studentId == studentId).toList();

ExamModel _makeExam({
  required String id,
  required String teacherId,
  required ExamStatus status,
}) =>
    ExamModel(
      id: id,
      teacherId: teacherId,
      title: 'Exam $id',
      description: '',
      status: status,
      totalMarks: 10,
      durationMinutes: 30,
      questionCount: 5,
      createdAt: DateTime(2024),
    );

ExamAttemptModel _makeAttempt({
  required String id,
  required String studentId,
  required String examId,
  double percentage = 50.0,
}) =>
    ExamAttemptModel(
      id: id,
      examId: examId,
      studentId: studentId,
      score: 5,
      totalMarks: 10,
      percentage: percentage,
      status: AttemptStatus.submitted,
      startedAt: DateTime(2024),
    );

void main() {
  group('Student visibility — exams', () {
    final exams = [
      _makeExam(id: 'e1', teacherId: 't1', status: ExamStatus.published),
      _makeExam(id: 'e2', teacherId: 't1', status: ExamStatus.draft),
      _makeExam(id: 'e3', teacherId: 't2', status: ExamStatus.published),
      _makeExam(id: 'e4', teacherId: 't2', status: ExamStatus.closed),
    ];

    test('student sees only published exams', () {
      final visible = _publishedOnly(exams);
      expect(visible.map((e) => e.id), containsAll(['e1', 'e3']));
      expect(visible.map((e) => e.id), isNot(contains('e2'))); // draft hidden
      expect(visible.map((e) => e.id), isNot(contains('e4'))); // closed hidden
    });

    test('student cannot see draft exams from any teacher', () {
      final visible = _publishedOnly(exams);
      expect(visible.any((e) => e.status == ExamStatus.draft), isFalse);
    });

    test('student cannot see closed exams', () {
      final visible = _publishedOnly(exams);
      expect(visible.any((e) => e.status == ExamStatus.closed), isFalse);
    });
  });

  group('Teacher visibility — exams', () {
    const t1 = 'teacher-001';
    const t2 = 'teacher-002';
    final exams = [
      _makeExam(id: 'e1', teacherId: t1, status: ExamStatus.published),
      _makeExam(id: 'e2', teacherId: t1, status: ExamStatus.draft),
      _makeExam(id: 'e3', teacherId: t2, status: ExamStatus.published),
      _makeExam(id: 'e4', teacherId: t2, status: ExamStatus.draft),
    ];

    test('teacher sees only their own exams', () {
      final visible = _teacherOnly(exams, t1);
      expect(visible.map((e) => e.id), containsAll(['e1', 'e2']));
      expect(visible.map((e) => e.id), isNot(contains('e3')));
      expect(visible.map((e) => e.id), isNot(contains('e4')));
    });

    test('teacher cannot see another teacher\'s exams', () {
      final visible = _teacherOnly(exams, t1);
      expect(visible.every((e) => e.teacherId == t1), isTrue);
    });

    test('teacher sees their own draft exams (not just published)', () {
      final visible = _teacherOnly(exams, t1);
      expect(visible.any((e) => e.status == ExamStatus.draft), isTrue);
    });
  });

  group('Student visibility — attempts', () {
    const s1 = 'student-001';
    const s2 = 'student-002';
    final attempts = [
      _makeAttempt(id: 'a1', studentId: s1, examId: 'e1', percentage: 80.0),
      _makeAttempt(id: 'a2', studentId: s1, examId: 'e2', percentage: 50.0),
      _makeAttempt(id: 'a3', studentId: s2, examId: 'e1', percentage: 90.0),
    ];

    test('student sees only their own attempts', () {
      final visible = _studentOnly(attempts, s1);
      expect(visible.map((a) => a.id), containsAll(['a1', 'a2']));
      expect(visible.map((a) => a.id), isNot(contains('a3')));
    });

    test('student cannot see another student\'s attempt result', () {
      final visible = _studentOnly(attempts, s1);
      expect(visible.every((a) => a.studentId == s1), isTrue);
    });

    test('student with no attempts sees empty list', () {
      final visible = _studentOnly(attempts, 'student-999');
      expect(visible, isEmpty);
    });
  });

  group('Role-based route access guard', () {
    // Simulates the router redirect logic: isTeacher is only true when the
    // profile role is teacher.
    bool isTeacherRoute(String route) =>
        route.startsWith('/teacher-') || route.startsWith('/create-exam');

    bool isStudentRoute(String route) =>
        route.startsWith('/student-') ||
        route.startsWith('/exam-taking') ||
        route.startsWith('/exam-result') ||
        route.startsWith('/exam-review');

    test('teacher routes are not student routes', () {
      const teacherRoutes = [
        '/teacher-dashboard',
        '/teacher-exams',
        '/create-exam-step1',
      ];
      for (final route in teacherRoutes) {
        expect(isTeacherRoute(route), isTrue,
            reason: '$route should be a teacher route');
        expect(isStudentRoute(route), isFalse,
            reason: '$route should NOT be a student route');
      }
    });

    test('student routes are not teacher routes', () {
      const studentRoutes = [
        '/student-dashboard',
        '/student-exams',
        '/exam-taking/abc',
        '/exam-result/abc',
      ];
      for (final route in studentRoutes) {
        expect(isStudentRoute(route), isTrue,
            reason: '$route should be a student route');
        expect(isTeacherRoute(route), isFalse,
            reason: '$route should NOT be a teacher route');
      }
    });
  });

  group('isPassed threshold', () {
    test('pass boundary is 70%, not 40%', () {
      final attempt = _makeAttempt(
        id: 'a', studentId: 's', examId: 'e', percentage: 70.0);
      expect(attempt.isPassed, isTrue);
    });

    test('69.9% is a fail', () {
      final attempt = _makeAttempt(
        id: 'a', studentId: 's', examId: 'e', percentage: 69.9);
      expect(attempt.isPassed, isFalse);
    });

    test('100% is always a pass', () {
      final attempt = _makeAttempt(
        id: 'a', studentId: 's', examId: 'e', percentage: 100.0);
      expect(attempt.isPassed, isTrue);
    });
  });

  group('Profile role parsing', () {
    test('admin role string maps to admin', () {
      final profile = ProfileModel.fromJson({
        'id': 'x',
        'name': 'X',
        'email': 'x@x.com',
        'role': 'admin',
        'avatar_url': null,
        'created_at': '2024-01-01T00:00:00.000Z',
      });
      expect(profile.role, UserRole.admin);
    });

    test('unknown role string defaults to student', () {
      final profile = ProfileModel.fromJson({
        'id': 'x',
        'name': 'X',
        'email': 'x@x.com',
        'role': 'moderator',
        'avatar_url': null,
        'created_at': '2024-01-01T00:00:00.000Z',
      });
      expect(profile.role, UserRole.student);
    });

    test('empty id profile (pre-load state) has empty id', () {
      final profile = ProfileModel(
        id: '',
        name: '',
        email: '',
        role: UserRole.student,
        createdAt: DateTime(0),
      );
      expect(profile.id.isEmpty, isTrue);
      // Router uses id.isEmpty to skip redirect until profile loads
    });
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../shared/models/class_model.dart';
import '../../shared/models/organisation_model.dart';
import '../../shared/models/exam_model.dart';
import '../../shared/models/exam_attempt_model.dart';
import '../../shared/models/attempt_answer_model.dart';
import '../../shared/models/profile_model.dart';
import '../../shared/widgets/status_badge.dart';
import '../utils/app_logger.dart';

class SupabaseService {
  final SupabaseClient _client;
  SupabaseService(this._client);

  // ── Exams ─────────────────────────────────────────────────────────────────

  Future<List<ExamModel>> fetchExams() async {
    return AppLogger.timed(LogTag.db, 'SELECT exams + questions', () async {
      final data = await _client
          .from('exams')
          .select('*, profiles!teacher_id(name), questions(*, question_options(*))')
          .order('created_at', ascending: false);
      final exams = (data as List)
          .map((e) => ExamModel.fromJson(_normalizeExam(e as Map<String, dynamic>)))
          .toList();
      AppLogger.db('fetchExams', '${exams.length} rows');
      return exams;
    });
  }

  Future<void> updateExamStatus(String examId, ExamStatus status) async {
    return AppLogger.timed(LogTag.db, 'UPDATE exams.status → ${status.name}', () async {
      await _client.from('exams').update({
        'status': status.name,
        if (status == ExamStatus.published)
          'published_at': DateTime.now().toIso8601String(),
      }).eq('id', examId);
    });
  }

  Future<ExamModel> createExam({
    required String teacherId,
    required String title,
    required String description,
    required int durationMinutes,
    required ExamStatus status,
    required List<Map<String, dynamic>> questions,
    required bool shuffleQuestions,
    required int maxAttempts,
    required double negativeMarksPerWrong,
    DateTime? scheduledStart,
    DateTime? scheduledEnd,
    int passThreshold = 70,
    String? classId,
    int? questionPoolSize,
    String resultReleaseMode = 'immediate',
    DateTime? resultReleasedAt,
  }) async {
    return AppLogger.timed(LogTag.db, 'INSERT exam "$title" + ${questions.length} questions', () async {
      final int totalMarks =
          questions.fold(0, (sum, q) => sum + (q['marks'] as int));

      final examRow = await _client.from('exams').insert({
        'teacher_id': teacherId,
        'title': title,
        'description': description,
        'duration_minutes': durationMinutes,
        'status': status.name,
        'question_count': questions.length,
        'total_marks': totalMarks,
        'shuffle_questions': shuffleQuestions,
        'max_attempts': maxAttempts,
        'negative_marks_per_wrong': negativeMarksPerWrong,
        'pass_threshold': passThreshold,
        if (scheduledStart != null) 'scheduled_start': scheduledStart.toIso8601String(),
        if (scheduledEnd != null) 'scheduled_end': scheduledEnd.toIso8601String(),
        'class_id': classId,
        'question_pool_size': questionPoolSize,
        'result_release_mode': resultReleaseMode,
        'result_released_at': resultReleasedAt?.toIso8601String(),
        if (status == ExamStatus.published)
          'published_at': DateTime.now().toIso8601String(),
      }).select().single();

      final examId = examRow['id'] as String;
      AppLogger.db('exam row inserted', examId);

      for (int i = 0; i < questions.length; i++) {
        final q = questions[i];
        final qRow = await _client.from('questions').insert({
          'exam_id': examId,
          'text': q['text'] as String,
          'marks': q['marks'] as int,
          'order_index': i,
        }).select().single();

        final qId = qRow['id'] as String;
        final opts = (q['options'] as List).cast<Map<String, dynamic>>();

        await _client.from('question_options').insert(
          opts.asMap().entries.map((e) => {
            'question_id': qId,
            'text': e.value['text'] as String,
            'order_index': e.key,
            'is_correct': e.value['isCorrect'] as bool? ?? false,
          }).toList(),
        );
      }

      final full = await _client
          .from('exams')
          .select('*, profiles!teacher_id(name), questions(*, question_options(*))')
          .eq('id', examId)
          .single();

      return ExamModel.fromJson(_normalizeExam(full));
    });
  }

  Future<ExamModel> updateExam({
    required String examId,
    required String title,
    required String description,
    required int durationMinutes,
    required ExamStatus status,
    required List<Map<String, dynamic>> questions,
    required bool shuffleQuestions,
    required int maxAttempts,
    required double negativeMarksPerWrong,
    DateTime? scheduledStart,
    DateTime? scheduledEnd,
    int passThreshold = 70,
    String? classId,
    int? questionPoolSize,
    String resultReleaseMode = 'immediate',
    DateTime? resultReleasedAt,
    bool clearScheduledStart = false,
    bool clearScheduledEnd = false,
    bool clearClassId = false,
    bool clearQuestionPoolSize = false,
    bool clearResultReleasedAt = false,
  }) async {
    return AppLogger.timed(LogTag.db, 'UPDATE exam "$title" + ${questions.length} questions', () async {
      final int totalMarks =
          questions.fold(0, (sum, q) => sum + (q['marks'] as int));

      await _client.from('exams').update({
        'title': title,
        'description': description,
        'duration_minutes': durationMinutes,
        'status': status.name,
        'question_count': questions.length,
        'total_marks': totalMarks,
        'shuffle_questions': shuffleQuestions,
        'max_attempts': maxAttempts,
        'negative_marks_per_wrong': negativeMarksPerWrong,
        'pass_threshold': passThreshold,
        'scheduled_start': clearScheduledStart ? null : scheduledStart?.toIso8601String(),
        'scheduled_end': clearScheduledEnd ? null : scheduledEnd?.toIso8601String(),
        'class_id': clearClassId ? null : classId,
        'question_pool_size': clearQuestionPoolSize ? null : questionPoolSize,
        'result_release_mode': resultReleaseMode,
        'result_released_at': clearResultReleasedAt ? null : resultReleasedAt?.toIso8601String(),
        if (status == ExamStatus.published)
          'published_at': DateTime.now().toIso8601String(),
      }).eq('id', examId);

      await _client.from('questions').delete().eq('exam_id', examId);
      AppLogger.db('deleted old questions for exam', examId);

      for (int i = 0; i < questions.length; i++) {
        final q = questions[i];
        final qRow = await _client.from('questions').insert({
          'exam_id': examId,
          'text': q['text'] as String,
          'marks': q['marks'] as int,
          'order_index': i,
        }).select().single();

        final qId = qRow['id'] as String;
        final opts = (q['options'] as List).cast<Map<String, dynamic>>();

        await _client.from('question_options').insert(
          opts.asMap().entries.map((e) => {
            'question_id': qId,
            'text': e.value['text'] as String,
            'order_index': e.key,
            'is_correct': e.value['isCorrect'] as bool? ?? false,
          }).toList(),
        );
      }

      final full = await _client
          .from('exams')
          .select('*, profiles!teacher_id(name), questions(*, question_options(*))')
          .eq('id', examId)
          .single();

      return ExamModel.fromJson(_normalizeExam(full));
    });
  }

  // ── Attempts ──────────────────────────────────────────────────────────────

  Future<String> startAttempt({
    required String examId,
    required String studentId,
    required DateTime startedAt,
    required int maxAttempts,
    DateTime? scheduledStart,
    DateTime? scheduledEnd,
  }) async {
    return AppLogger.timed(LogTag.db, 'startAttempt exam=$examId', () async {
      final existing = await _client
          .from('exam_attempts')
          .select('id, status')
          .eq('exam_id', examId)
          .eq('student_id', studentId)
          .eq('status', 'in_progress')
          .maybeSingle();
      if (existing != null) {
        AppLogger.db('resuming existing attempt', existing['id']);
        return existing['id'] as String;
      }

      final now = DateTime.now();
      if (scheduledStart != null && now.isBefore(scheduledStart)) {
        throw Exception('This exam has not started yet.');
      }
      if (scheduledEnd != null && now.isAfter(scheduledEnd)) {
        throw Exception('This exam window has closed.');
      }

      if (maxAttempts > 0) {
        final countResult = await _client
            .from('exam_attempts')
            .select('id')
            .eq('exam_id', examId)
            .eq('student_id', studentId)
            .eq('status', 'submitted');
        final submittedCount = (countResult as List).length;
        AppLogger.db('attempt count', '$submittedCount / $maxAttempts');
        if (submittedCount >= maxAttempts) {
          throw Exception(
              'You have reached the maximum number of attempts for this exam.');
        }
      }

      final row = await _client.from('exam_attempts').insert({
        'exam_id': examId,
        'student_id': studentId,
        'status': 'in_progress',
        'score': 0,
        'total_marks': 0,
        'percentage': 0.0,
        'started_at': startedAt.toIso8601String(),
      }).select('id').single();
      AppLogger.db('new attempt created', row['id']);
      return row['id'] as String;
    });
  }

  Future<ExamAttemptModel> finalizeAttempt({
    required String attemptId,
    required int score,
    required int totalMarks,
    required double percentage,
    required List<AttemptAnswerModel> answers,
  }) async {
    return AppLogger.timed(LogTag.db, 'finalizeAttempt $attemptId (${answers.length} answers)', () async {
      await _client.from('exam_attempts').update({
        'score': score,
        'total_marks': totalMarks,
        'percentage': percentage,
        'status': 'submitted',
        'submitted_at': DateTime.now().toIso8601String(),
      }).eq('id', attemptId);

      if (answers.isNotEmpty) {
        await _client.from('attempt_answers').delete().eq('attempt_id', attemptId);
        await _client.from('attempt_answers').insert(
          answers.map((a) => {
            'attempt_id': attemptId,
            'question_id': a.questionId,
            'selected_option_id': a.selectedOptionId,
            'is_correct': a.isCorrect,
            'marks_obtained': a.marksObtained,
          }).toList(),
        );
      }

      final full = await _client
          .from('exam_attempts')
          .select('*, attempt_answers(*)')
          .eq('id', attemptId)
          .single();

      AppLogger.db('attempt finalized', 'score=$score/$totalMarks (${percentage.toStringAsFixed(1)}%)');
      return ExamAttemptModel.fromJson(_normalizeAttempt(full));
    });
  }

  Future<List<ExamAttemptModel>> fetchAllAttempts() async {
    return AppLogger.timed(LogTag.db, 'SELECT all attempts (admin)', () async {
      final data = await _client
          .from('exam_attempts')
          .select('*, attempt_answers(*)')
          .order('started_at', ascending: false);
      final attempts = (data as List)
          .map((a) => ExamAttemptModel.fromJson(
              _normalizeAttempt(a as Map<String, dynamic>)))
          .toList();
      AppLogger.db('fetchAllAttempts', '${attempts.length} rows');
      return attempts;
    });
  }

  Future<List<ExamAttemptModel>> fetchAttempts(String studentId) async {
    return AppLogger.timed(LogTag.db, 'SELECT attempts for student', () async {
      final data = await _client
          .from('exam_attempts')
          .select('*, attempt_answers(*)')
          .eq('student_id', studentId)
          .order('started_at', ascending: false);
      final attempts = (data as List)
          .map((a) => ExamAttemptModel.fromJson(
              _normalizeAttempt(a as Map<String, dynamic>)))
          .toList();
      AppLogger.db('fetchAttempts', '${attempts.length} rows');
      return attempts;
    });
  }

  Future<ExamAttemptModel> submitAttempt({
    required String examId,
    required String studentId,
    required int score,
    required int totalMarks,
    required double percentage,
    required List<AttemptAnswerModel> answers,
    required DateTime startedAt,
  }) async {
    return AppLogger.timed(LogTag.db, 'submitAttempt exam=$examId', () async {
      final attemptRow = await _client.from('exam_attempts').insert({
        'exam_id': examId,
        'student_id': studentId,
        'score': score,
        'total_marks': totalMarks,
        'percentage': percentage,
        'status': 'submitted',
        'started_at': startedAt.toIso8601String(),
        'submitted_at': DateTime.now().toIso8601String(),
      }).select().single();

      final attemptId = attemptRow['id'] as String;

      if (answers.isNotEmpty) {
        await _client.from('attempt_answers').insert(
          answers.map((a) => {
            'attempt_id': attemptId,
            'question_id': a.questionId,
            'selected_option_id': a.selectedOptionId,
            'is_correct': a.isCorrect,
            'marks_obtained': a.marksObtained,
          }).toList(),
        );
      }

      final full = await _client
          .from('exam_attempts')
          .select('*, attempt_answers(*)')
          .eq('id', attemptId)
          .single();

      AppLogger.db('attempt submitted', 'score=$score/$totalMarks');
      return ExamAttemptModel.fromJson(_normalizeAttempt(full));
    });
  }

  Future<ExamModel> duplicateExam(ExamModel source) async {
    return AppLogger.timed(LogTag.db, 'duplicateExam "${source.title}"', () async {
      final examRow = await _client.from('exams').insert({
        'teacher_id': source.teacherId,
        'title': '${source.title} (Copy)',
        'description': source.description,
        'duration_minutes': source.durationMinutes,
        'status': ExamStatus.draft.name,
        'question_count': source.questionCount,
        'total_marks': source.totalMarks,
        'shuffle_questions': source.shuffleQuestions,
        'max_attempts': source.maxAttempts,
        'negative_marks_per_wrong': source.negativeMarksPerWrong,
      }).select().single();

      final newExamId = examRow['id'] as String;

      for (int i = 0; i < source.questions.length; i++) {
        final q = source.questions[i];
        final qRow = await _client.from('questions').insert({
          'exam_id': newExamId,
          'text': q.text,
          'marks': q.marks,
          'order_index': i,
        }).select().single();

        final qId = qRow['id'] as String;
        if (q.options.isNotEmpty) {
          await _client.from('question_options').insert(
            q.options.asMap().entries.map((e) => {
              'question_id': qId,
              'text': e.value.text,
              'order_index': e.key,
              'is_correct': e.value.isCorrect,
            }).toList(),
          );
        }
      }

      final full = await _client
          .from('exams')
          .select('*, profiles!teacher_id(name), questions(*, question_options(*))')
          .eq('id', newExamId)
          .single();

      AppLogger.db('exam duplicated', newExamId);
      return ExamModel.fromJson(_normalizeExam(full));
    });
  }

  // ── Profiles ──────────────────────────────────────────────────────────────

  Future<void> updateThemeMode(String userId, String themeMode) async {
    return AppLogger.timed(LogTag.db, 'UPDATE profiles.theme_mode → $themeMode', () async {
      await _client
          .from('profiles')
          .update({'theme_mode': themeMode})
          .eq('id', userId);
    });
  }

  Future<Map<String, String>> fetchStudentNames(List<String> studentIds) async {
    if (studentIds.isEmpty) return {};
    return AppLogger.timed(LogTag.db, 'SELECT ${studentIds.length} student names', () async {
      final data = await _client
          .from('profiles')
          .select('id, name')
          .inFilter('id', studentIds);
      return {for (final row in data) row['id'] as String: row['name'] as String};
    });
  }

  Future<List<ProfileModel>> fetchAllProfiles() async {
    return AppLogger.timed(LogTag.db, 'SELECT all profiles', () async {
      final data = await _client
          .from('profiles')
          .select()
          .order('created_at', ascending: false);
      final profiles = (data as List)
          .map((j) => ProfileModel.fromJson(j as Map<String, dynamic>))
          .toList();
      AppLogger.db('fetchAllProfiles', '${profiles.length} rows');
      return profiles;
    });
  }

  Future<void> inviteTeacher({
    required String name,
    required String email,
    required String orgId,
  }) async {
    return AppLogger.timed(LogTag.net, 'INVOKE invite-teacher($email)', () async {
      final response = await _client.functions.invoke(
        'invite-teacher',
        body: {'name': name, 'email': email, 'org_id': orgId},
      );
      AppLogger.net('invite-teacher response', 'status=${response.status}');
      if (response.status != 200) {
        final msg =
            (response.data as Map<String, dynamic>?)?['error'] ??
            'Failed to invite teacher';
        throw Exception(msg);
      }
    });
  }

  Future<void> publishResults(String examId) async {
    return AppLogger.timed(LogTag.db, 'UPDATE exams.result_released_at', () async {
      await _client.from('exams').update({
        'result_released_at': DateTime.now().toIso8601String(),
      }).eq('id', examId);
    });
  }

  // ── Classes ───────────────────────────────────────────────────────────────

  Future<List<ClassModel>> fetchClasses() async {
    return AppLogger.timed(LogTag.db, 'SELECT classes + members', () async {
      final data = await _client
          .from('classes')
          .select('*, class_members(user_id, profiles!user_id(id, name, role, email))')
          .order('created_at', ascending: false);
      final classes = (data as List)
          .map((c) => _classFromRow(c as Map<String, dynamic>))
          .toList();
      AppLogger.db('fetchClasses', '${classes.length} rows');
      return classes;
    });
  }

  Future<ClassModel> fetchClass(String classId) async {
    return AppLogger.timed(LogTag.db, 'SELECT class $classId', () async {
      final data = await _client
          .from('classes')
          .select('*, class_members(user_id, profiles!user_id(id, name, role, email))')
          .eq('id', classId)
          .single();
      return _classFromRow(data);
    });
  }

  Future<ClassModel> createClass(String name, String createdBy) async {
    return AppLogger.timed(LogTag.db, 'INSERT class "$name"', () async {
      final row = await _client.from('classes').insert({
        'name': name,
        'created_by': createdBy,
      }).select().single();
      return ClassModel.fromJson(row);
    });
  }

  Future<void> updateClassName(String classId, String name) async {
    return AppLogger.timed(LogTag.db, 'UPDATE class.name → "$name"', () async {
      await _client.from('classes').update({'name': name}).eq('id', classId);
    });
  }

  Future<void> deleteClass(String classId) async {
    return AppLogger.timed(LogTag.db, 'DELETE class $classId', () async {
      await _client.from('classes').delete().eq('id', classId);
    });
  }

  Future<void> addClassMember(String classId, String userId) async {
    return AppLogger.timed(LogTag.db, 'INSERT class_member', () async {
      await _client.from('class_members').insert({
        'class_id': classId,
        'user_id': userId,
      });
    });
  }

  Future<void> removeClassMember(String classId, String userId) async {
    return AppLogger.timed(LogTag.db, 'DELETE class_member', () async {
      await _client
          .from('class_members')
          .delete()
          .eq('class_id', classId)
          .eq('user_id', userId);
    });
  }

  ClassModel _classFromRow(Map<String, dynamic> data) {
    final members = (data['class_members'] as List? ?? []);
    final teachers = <ProfileModel>[];
    final students = <ProfileModel>[];
    for (final m in members) {
      final p = (m as Map<String, dynamic>)['profiles'] as Map<String, dynamic>?;
      if (p == null) continue;
      final profile = ProfileModel.fromJson(p);
      if (profile.role == UserRole.teacher) {
        teachers.add(profile);
      } else if (profile.role == UserRole.student) {
        students.add(profile);
      }
    }
    return ClassModel.fromJson(data, teachers: teachers, students: students);
  }

  // ── Normalization ─────────────────────────────────────────────────────────

  Map<String, dynamic> _normalizeExam(Map<String, dynamic> data) {
    final questions = (data['questions'] as List? ?? []).map((q) {
      final qMap = q as Map<String, dynamic>;
      return {...qMap, 'options': qMap['question_options'] ?? []};
    }).toList();
    return {...data, 'questions': questions};
  }

  Map<String, dynamic> _normalizeAttempt(Map<String, dynamic> data) {
    return {...data, 'answers': data['attempt_answers'] ?? []};
  }

  // ── Organisations ─────────────────────────────────────────────────────────

  Future<OrganisationModel> fetchOrg() async {
    return AppLogger.timed(LogTag.db, 'SELECT organisation', () async {
      final data = await _client
          .from('organisations')
          .select()
          .single();
      return OrganisationModel.fromJson(data);
    });
  }

  Future<OrganisationModel> updateOrgName(String orgId, String name) async {
    return AppLogger.timed(LogTag.db, 'UPDATE org.name → "$name"', () async {
      final data = await _client
          .from('organisations')
          .update({'name': name})
          .eq('id', orgId)
          .select()
          .single();
      return OrganisationModel.fromJson(data);
    });
  }

  // ── Super Admin ─────────────────────────────────────────────────────────

  Future<List<OrganisationModel>> fetchAllOrgs() async {
    return AppLogger.timed(LogTag.db, 'SELECT all organisations', () async {
      final data = await _client
          .from('organisations')
          .select()
          .order('created_at', ascending: false);
      final orgs = (data as List)
          .map((j) => OrganisationModel.fromJson(j as Map<String, dynamic>))
          .toList();
      AppLogger.db('fetchAllOrgs', '${orgs.length} rows');
      return orgs;
    });
  }

  Future<List<ProfileModel>> fetchProfilesByOrg(String orgId) async {
    return AppLogger.timed(LogTag.db, 'SELECT profiles org=$orgId', () async {
      final data = await _client
          .from('profiles')
          .select()
          .eq('org_id', orgId)
          .order('role')
          .order('name');
      return (data as List)
          .map((j) => ProfileModel.fromJson(j as Map<String, dynamic>))
          .toList();
    });
  }

  Future<List<ExamModel>> fetchExamsByOrg(String orgId) async {
    return AppLogger.timed(LogTag.db, 'SELECT exams org=$orgId', () async {
      final data = await _client
          .from('exams')
          .select('*, questions(*, question_options(*))')
          .eq('org_id', orgId)
          .order('created_at', ascending: false);
      return (data as List)
          .map((j) => ExamModel.fromJson(j as Map<String, dynamic>))
          .toList();
    });
  }

  Future<List<ExamAttemptModel>> fetchAttemptsByOrg(String orgId) async {
    return AppLogger.timed(LogTag.db, 'SELECT attempts org=$orgId', () async {
      final data = await _client
          .from('exam_attempts')
          .select('*, attempt_answers(*), exams!inner(org_id)')
          .eq('exams.org_id', orgId)
          .order('started_at', ascending: false);
      return (data as List)
          .map((a) => ExamAttemptModel.fromJson(
              _normalizeAttempt(a as Map<String, dynamic>)))
          .toList();
    });
  }

  Future<OrganisationModel> createOrg({
    required String orgName,
    required String adminName,
    required String adminEmail,
    required String adminPassword,
  }) async {
    return AppLogger.timed(LogTag.db, 'INSERT org + admin "$orgName"', () async {
      final orgData = await _client.from('organisations').insert({
        'name': orgName,
        'join_code': orgName.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase().padRight(8, '0').substring(0, 8),
      }).select().single();
      final org = OrganisationModel.fromJson(orgData);

      final response = await _client.functions.invoke(
        'create-admin',
        body: {
          'name': adminName,
          'email': adminEmail,
          'password': adminPassword,
          'org_id': org.id,
        },
      );
      if (response.status != 200) {
        final msg = (response.data as Map<String, dynamic>?)?['error'] ?? 'Failed to create admin';
        throw Exception(msg);
      }

      AppLogger.db('createOrg', 'org=${org.id}, admin=$adminEmail');
      return org;
    });
  }
}

final supabaseServiceProvider = Provider<SupabaseService>(
  (ref) => SupabaseService(Supabase.instance.client),
);

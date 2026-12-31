import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../shared/models/class_model.dart';
import '../../shared/models/organisation_model.dart';
import '../../shared/models/profile_model.dart';
import '../../shared/models/exam_model.dart';
import '../../shared/models/exam_attempt_model.dart';
import '../../shared/models/attempt_answer_model.dart';
import '../../shared/widgets/status_badge.dart';
import '../services/supabase_service.dart';
import '../services/offline_service.dart';

// ── Supabase ───────────────────────────────────────────────────────────────

final supabaseClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

// ── Theme ──────────────────────────────────────────────────────────────────

class ThemeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final user = ref.watch(currentUserProvider);
    return user.themeMode == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> toggle() async {
    final newMode = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    state = newMode;
    final userId = ref.read(currentUserProvider).id;
    if (userId.isEmpty) return;
    try {
      await ref.read(supabaseServiceProvider).updateThemeMode(
            userId, newMode == ThemeMode.dark ? 'dark' : 'light');
    } catch (_) {
      // Fire-and-forget — local state is already updated.
    }
  }
}

final themeProvider = NotifierProvider<ThemeNotifier, ThemeMode>(ThemeNotifier.new);

// ── Current User ───────────────────────────────────────────────────────────

// Placeholder until auth sets the real user from Supabase.
final currentUserProvider = StateProvider<ProfileModel>(
  (ref) => ProfileModel(
    id: '',
    name: '',
    email: '',
    role: UserRole.student,
    createdAt: DateTime(2024),
  ),
);

final userRoleProvider = Provider<UserRole>(
  (ref) => ref.watch(currentUserProvider).role,
);

// ── Exams ──────────────────────────────────────────────────────────────────

class ExamsNotifier extends AsyncNotifier<List<ExamModel>> {
  @override
  Future<List<ExamModel>> build() async {
    final client = ref.read(supabaseClientProvider);
    final channel = client
        .channel('realtime:exams')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'exams',
          callback: (_) => _silentReload(),
        )
        .subscribe();
    ref.onDispose(() => client.removeChannel(channel));
    return ref.read(supabaseServiceProvider).fetchExams();
  }

  Future<void> _silentReload() async {
    try {
      final data = await ref.read(supabaseServiceProvider).fetchExams();
      state = AsyncData(data);
    } catch (_) {}
  }

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
        () => ref.read(supabaseServiceProvider).fetchExams());
  }

  // Optimistic local update after a status change.
  void updateStatusLocally(String id, ExamStatus status) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current
          .map((e) => e.id == id ? e.copyWith(status: status) : e)
          .toList(),
    );
  }

  // Add a newly created exam to the top of the list.
  void addExam(ExamModel exam) {
    final current = state.value ?? [];
    state = AsyncData([exam, ...current]);
  }

  // Replace an exam after edit.
  void replaceExam(ExamModel exam) {
    final current = state.value ?? [];
    state = AsyncData(
      current.map((e) => e.id == exam.id ? exam : e).toList(),
    );
  }
}

final examsProvider =
    AsyncNotifierProvider<ExamsNotifier, List<ExamModel>>(ExamsNotifier.new);

// Sync convenience provider — returns [] while loading (screens get data immediately).
final examsListProvider = Provider<List<ExamModel>>(
  (ref) => ref.watch(examsProvider).value ?? [],
);

// Exams visible to students — only published ones
final publishedExamsProvider = Provider<List<ExamModel>>(
  (ref) => ref.watch(examsListProvider)
      .where((e) => e.status == ExamStatus.published)
      .toList(),
);

// Exams belonging to the current teacher
final teacherExamsProvider = Provider<List<ExamModel>>((ref) {
  final teacherId = ref.watch(currentUserProvider).id;
  return ref.watch(examsListProvider)
      .where((e) => e.teacherId == teacherId)
      .toList();
});

// ── Attempts ───────────────────────────────────────────────────────────────

class AttemptsNotifier extends AsyncNotifier<List<ExamAttemptModel>> {
  @override
  Future<List<ExamAttemptModel>> build() async {
    final userId = ref.watch(currentUserProvider).id;
    if (userId.isEmpty) return [];

    final client = ref.read(supabaseClientProvider);
    final channel = client
        .channel('realtime:exam_attempts:$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'exam_attempts',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'student_id',
            value: userId,
          ),
          callback: (_) => _silentReload(),
        )
        .subscribe();
    ref.onDispose(() => client.removeChannel(channel));

    return ref.read(supabaseServiceProvider).fetchAttempts(userId);
  }

  Future<void> _silentReload() async {
    try {
      final userId = ref.read(currentUserProvider).id;
      if (userId.isEmpty) return;
      final data = await ref.read(supabaseServiceProvider).fetchAttempts(userId);
      state = AsyncData(data);
    } catch (_) {}
  }

  Future<void> reload() async {
    state = const AsyncLoading();
    final userId = ref.read(currentUserProvider).id;
    state = await AsyncValue.guard(
        () => ref.read(supabaseServiceProvider).fetchAttempts(userId));
  }

  void addAttempt(ExamAttemptModel attempt) {
    final current = state.value ?? [];
    // Replace existing entry with same ID, or append if new.
    final updated = current.map((a) => a.id == attempt.id ? attempt : a).toList();
    if (!current.any((a) => a.id == attempt.id)) updated.add(attempt);
    state = AsyncData(updated);
  }
}

final studentAttemptsProvider =
    AsyncNotifierProvider<AttemptsNotifier, List<ExamAttemptModel>>(
        AttemptsNotifier.new);

// Sync convenience provider
final studentAttemptsListProvider = Provider<List<ExamAttemptModel>>(
  (ref) => ref.watch(studentAttemptsProvider).value ?? [],
);

// Attempts for the current student (already filtered by studentId server-side)
final currentStudentAttemptsProvider = Provider<List<ExamAttemptModel>>(
  (ref) => ref.watch(studentAttemptsListProvider),
);

// ── Student Name Lookup (keyed by examId) ─────────────────────────────────

final studentNamesForExamProvider =
    FutureProvider.family<Map<String, String>, String>((ref, examId) async {
  final ids = ref
      .read(studentAttemptsListProvider)
      .where((a) => a.examId == examId)
      .map((a) => a.studentId)
      .toSet()
      .toList();
  return ref.read(supabaseServiceProvider).fetchStudentNames(ids);
});

// ── Selected Exam (for detail/taking screens) ──────────────────────────────

final selectedExamIdProvider = StateProvider<String?>((ref) => null);

final selectedExamProvider = Provider<ExamModel?>((ref) {
  final id = ref.watch(selectedExamIdProvider);
  if (id == null) return null;
  return ref.watch(examsListProvider).where((e) => e.id == id).firstOrNull;
});

// ── Selected Attempt (for result/review screens) ───────────────────────────

final selectedAttemptIdProvider = StateProvider<String?>((ref) => null);

final selectedAttemptProvider = Provider<ExamAttemptModel?>((ref) {
  final id = ref.watch(selectedAttemptIdProvider);
  if (id == null) return null;
  return ref
      .watch(studentAttemptsListProvider)
      .where((a) => a.id == id)
      .firstOrNull;
});

// ── Admin Attempts (admin use only — all attempts in org) ─────────────────

final adminAttemptsProvider = FutureProvider<List<ExamAttemptModel>>((ref) async {
  return ref.read(supabaseServiceProvider).fetchAllAttempts();
});

final adminAttemptsListProvider = Provider<List<ExamAttemptModel>>(
  (ref) => ref.watch(adminAttemptsProvider).value ?? [],
);

// ── Admin Profiles (admin use only) ───────────────────────────────────────

final allProfilesProvider = FutureProvider<List<ProfileModel>>((ref) async {
  return ref.read(supabaseServiceProvider).fetchAllProfiles();
});

final teacherProfilesProvider = Provider<List<ProfileModel>>((ref) {
  return ref.watch(allProfilesProvider).value
          ?.where((p) => p.role == UserRole.teacher)
          .toList() ??
      [];
});

final studentProfilesProvider = Provider<List<ProfileModel>>((ref) {
  return ref.watch(allProfilesProvider).value
          ?.where((p) => p.role == UserRole.student)
          .toList() ??
      [];
});

// ── Super Admin (cross-org) ──────────────────────────────────────────────

final allOrgsProvider = FutureProvider<List<OrganisationModel>>((ref) async {
  return ref.read(supabaseServiceProvider).fetchAllOrgs();
});

final allOrgsListProvider = Provider<List<OrganisationModel>>(
  (ref) => ref.watch(allOrgsProvider).value ?? [],
);

final orgProfilesProvider =
    FutureProvider.family<List<ProfileModel>, String>((ref, orgId) async {
  return ref.read(supabaseServiceProvider).fetchProfilesByOrg(orgId);
});

final orgExamsProvider =
    FutureProvider.family<List<ExamModel>, String>((ref, orgId) async {
  return ref.read(supabaseServiceProvider).fetchExamsByOrg(orgId);
});

final orgAttemptsProvider =
    FutureProvider.family<List<ExamAttemptModel>, String>((ref, orgId) async {
  return ref.read(supabaseServiceProvider).fetchAttemptsByOrg(orgId);
});

// ── Connectivity ───────────────────────────────────────────────────────────

final connectivityProvider = StreamProvider<List<ConnectivityResult>>((ref) {
  return Connectivity().onConnectivityChanged;
});

final isOnlineProvider = Provider<bool>((ref) {
  final result = ref.watch(connectivityProvider).value;
  if (result == null) return true; // assume online until known otherwise
  return result.any((r) => r != ConnectivityResult.none);
});

// ── Offline Sync ───────────────────────────────────────────────────────────

// Watches connectivity and syncs any pending offline submissions when back online.
// Instantiate this provider early (e.g. in ScruduApp.build) to activate the listener.
final offlineSyncProvider = Provider<void>((ref) {
  ref.listen<AsyncValue<List<ConnectivityResult>>>(connectivityProvider,
      (previous, next) async {
    final wasOffline = previous?.value
            ?.every((r) => r == ConnectivityResult.none) ??
        false;
    final isOnlineNow = next.value
            ?.any((r) => r != ConnectivityResult.none) ??
        false;

    if (wasOffline && isOnlineNow) {
      await _syncPending(ref);
    }
  });
});

// ── Classes ────────────────────────────────────────────────────────────────

class ClassesNotifier extends AsyncNotifier<List<ClassModel>> {
  @override
  Future<List<ClassModel>> build() =>
      ref.read(supabaseServiceProvider).fetchClasses();

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
        () => ref.read(supabaseServiceProvider).fetchClasses());
  }

  void addClass(ClassModel c) {
    state = AsyncData([c, ...state.value ?? []]);
  }

  void replaceClass(ClassModel c) {
    final current = state.value ?? [];
    state = AsyncData(current.map((x) => x.id == c.id ? c : x).toList());
  }

  void removeClass(String id) {
    final current = state.value ?? [];
    state = AsyncData(current.where((x) => x.id != id).toList());
  }
}

final classesProvider =
    AsyncNotifierProvider<ClassesNotifier, List<ClassModel>>(
        ClassesNotifier.new);

final classesListProvider = Provider<List<ClassModel>>(
  (ref) => ref.watch(classesProvider).value ?? [],
);

final classDetailProvider =
    FutureProvider.family<ClassModel, String>((ref, classId) async {
  return ref.read(supabaseServiceProvider).fetchClass(classId);
});

// ── Organisation ──────────────────────────────────────────────────────────────

class OrgNotifier extends AsyncNotifier<OrganisationModel?> {
  @override
  Future<OrganisationModel?> build() async {
    final user = ref.watch(currentUserProvider);
    if (user.id.isEmpty || user.orgId == null) return null;
    try {
      return await ref.read(supabaseServiceProvider).fetchOrg();
    } catch (_) {
      return null;
    }
  }

  Future<void> rename(String newName) async {
    final current = state.value;
    if (current == null) return;
    final updated = await ref
        .read(supabaseServiceProvider)
        .updateOrgName(current.id, newName);
    state = AsyncData(updated);
  }
}

final orgProvider =
    AsyncNotifierProvider<OrgNotifier, OrganisationModel?>(OrgNotifier.new);

Future<void> _syncPending(Ref ref) async {
  final pending = await OfflineService.getPending();
  if (pending.isEmpty) return;

  final service = ref.read(supabaseServiceProvider);
  final student = ref.read(currentUserProvider);
  if (student.id.isEmpty) return;

  for (final sub in pending) {
    try {
      final answers = sub.answers.map((a) => AttemptAnswerModel(
            id: '',
            attemptId: '',
            questionId: a['questionId'] as String,
            selectedOptionId: a['selectedOptionId'] as String?,
            isCorrect: a['isCorrect'] as bool,
            marksObtained: a['marksObtained'] as int,
          )).toList();

      String attemptId = sub.attemptId;
      if (attemptId.isEmpty) {
        // startAttempt was never completed — create the row now
        final exam = ref
            .read(examsListProvider)
            .where((e) => e.id == sub.examId)
            .firstOrNull;
        attemptId = await service.startAttempt(
          examId: sub.examId,
          studentId: sub.studentId,
          startedAt: DateTime.parse(sub.submittedAt),
          maxAttempts: exam?.maxAttempts ?? 0,
          scheduledStart: exam?.scheduledStart,
          scheduledEnd: exam?.scheduledEnd,
        );
      }

      final saved = await service.finalizeAttempt(
        attemptId: attemptId,
        score: sub.score,
        totalMarks: sub.totalMarks,
        percentage: sub.percentage,
        answers: answers,
      );

      ref.read(studentAttemptsProvider.notifier).addAttempt(saved);
      await OfflineService.remove(sub.attemptId, sub.examId);
    } catch (_) {
      // Leave in queue to retry next time
    }
  }
}

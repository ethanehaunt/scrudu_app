import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supa;
import '../../core/providers/app_providers.dart';
import '../../shared/models/profile_model.dart';

// ── Auth ──────────────────────────────────────────────────────────────────
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/signup_screen.dart';
import '../../features/auth/screens/otp_verification_screen.dart';

// ── Dashboard ─────────────────────────────────────────────────────────────
import '../../features/dashboard/screens/student_dashboard_screen.dart';
import '../../features/dashboard/screens/teacher_dashboard_screen.dart';

// ── Exam ──────────────────────────────────────────────────────────────────
import '../../features/exam/screens/exam_list_screen.dart';
import '../../features/exam/screens/exam_detail_screen.dart';
import '../../features/exam/screens/exam_list_teacher_screen.dart';
import '../../features/exam/screens/exam_detail_teacher_screen.dart';
import '../../features/exam/screens/create_exam_step1_screen.dart';
import '../../features/exam/screens/create_exam_step2_screen.dart';
import '../../features/exam/screens/create_exam_step3_screen.dart';
import '../../features/exam/screens/edit_exam_screen.dart';

// ── Attempt ───────────────────────────────────────────────────────────────
import '../../features/attempt/screens/exam_taking_screen.dart';
import '../../features/attempt/screens/exam_submission_screen.dart';
import '../../features/attempt/screens/exam_result_screen.dart';
import '../../features/attempt/screens/exam_result_pending_screen.dart';
import '../../features/attempt/screens/exam_review_screen.dart';

// ── Results ───────────────────────────────────────────────────────────────
import '../../features/results/screens/progress_screen.dart';
import '../../features/results/screens/exam_results_list_screen.dart';

// ── User ──────────────────────────────────────────────────────────────────
import '../../features/user/screens/student_profile_screen.dart';
import '../../features/user/screens/teacher_profile_screen.dart';
import '../../features/user/screens/change_password_screen.dart';

// ── Admin ─────────────────────────────────────────────────────────────────
import '../../features/admin/screens/admin_dashboard_screen.dart';
import '../../features/admin/screens/admin_teacher_list_screen.dart';
import '../../features/admin/screens/admin_student_list_screen.dart';
import '../../features/admin/screens/admin_class_list_screen.dart';
import '../../features/admin/screens/admin_class_detail_screen.dart';
import '../../features/admin/screens/admin_profile_screen.dart';
import '../../features/admin/screens/admin_org_screen.dart';

// ── Super Admin ──────────────────────────────────────────────────────────
import '../../features/super_admin/screens/super_admin_dashboard_screen.dart';
import '../../features/super_admin/screens/super_admin_orgs_list_screen.dart';
import '../../features/super_admin/screens/super_admin_org_detail_screen.dart';
import '../../features/super_admin/screens/super_admin_create_org_screen.dart';
import '../../features/super_admin/screens/super_admin_profile_screen.dart';

// Route name constants
class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const signup = '/signup';

  static const studentDashboard = '/student-dashboard';
  static const studentExams = '/student-exams';
  static const studentExamDetails = '/student-exam-details/:id';
  static const examTaking = '/exam-taking/:attemptId';
  static const examSubmission = '/exam-submission/:attemptId';
  static const examResult = '/exam-result/:attemptId';
  static const examResultPending = '/exam-result-pending/:examId';
  static const examReview = '/exam-review/:attemptId';
  static const studentProgress = '/student-progress';
  static const studentProfile = '/student-profile';

  static const teacherDashboard = '/teacher-dashboard';
  static const teacherExams = '/teacher-exams';
  static const teacherExamDetails = '/teacher-exam-details/:id';
  static const createExamStep1 = '/create-exam/step1';
  static const createExamStep2 = '/create-exam/step2';
  static const createExamStep3 = '/create-exam/step3';
  static const editExam = '/edit-exam/:id';
  static const examResultsList = '/exam-results/:id';
  static const studentResultDetail = '/student-result/:attemptId';
  static const teacherProfile = '/teacher-profile';

  static const changePassword = '/change-password';
  static const verifyEmail = '/verify-email';

  static const superAdminDashboard = '/super-admin-dashboard';
  static const superAdminOrgsList = '/super-admin-orgs';
  static const superAdminCreateOrg = '/super-admin-create-org';
  static const superAdminProfile = '/super-admin-profile';
  static const superAdminOrgDetail = '/super-admin-org/:id';

  static String superAdminOrgDetailPath(String id) => '/super-admin-org/$id';

  static const adminDashboard = '/admin-dashboard';
  static const adminTeachers = '/admin-teachers';
  static const adminStudents = '/admin-students';
  static const adminClasses = '/admin-classes';
  static const adminOrg = '/admin-org';
  static const adminProfile = '/admin-profile';

  // Helpers for path params
  static String adminClassDetailPath(String id) => '/admin-class/$id';
  static String studentExamDetailsPath(String id) => '/student-exam-details/$id';
  static String examTakingPath(String attemptId) => '/exam-taking/$attemptId';
  static String examSubmissionPath(String attemptId) => '/exam-submission/$attemptId';
  static String examResultPath(String attemptId) => '/exam-result/$attemptId';
  static String examResultPendingPath(String examId) => '/exam-result-pending/$examId';
  static String examReviewPath(String attemptId) => '/exam-review/$attemptId';
  static String teacherExamDetailsPath(String id) => '/teacher-exam-details/$id';
  static String editExamPath(String id) => '/edit-exam/$id';
  static String examResultsListPath(String id) => '/exam-results/$id';
  static String studentResultDetailPath(String attemptId) => '/student-result/$attemptId';
}

// Notifies GoRouter whenever Supabase auth state changes (login/logout).
class _AuthRefreshStream extends ChangeNotifier {
  late final StreamSubscription<supa.AuthState> _sub;

  _AuthRefreshStream() {
    _sub = supa.Supabase.instance.client.auth.onAuthStateChange
        .listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

CustomTransitionPage<void> _fade(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 200),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

GoRouter buildAppRouter(Ref ref) {
  final authRefresh = _AuthRefreshStream();
  ref.onDispose(authRefresh.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: authRefresh,
    redirect: (context, state) {
      final isAuthenticated =
          supa.Supabase.instance.client.auth.currentUser != null;
      final loc = state.matchedLocation;
      final isAuthRoute = loc == AppRoutes.login ||
          loc == AppRoutes.signup ||
          loc == AppRoutes.splash ||
          loc == AppRoutes.verifyEmail;

      // Deep links: unauthenticated users hitting any route are redirected to /login.
      // After login, the router naturally restores the intended route via go_router's redirect.
      if (!isAuthenticated && !isAuthRoute) return AppRoutes.login;

      // Authenticated users shouldn't see login/signup
      if (isAuthenticated && (loc == AppRoutes.login || loc == AppRoutes.signup)) {
        final user = ref.read(currentUserProvider);
        // Profile not loaded yet — let splash handle navigation
        if (user.id.isEmpty) return AppRoutes.splash;
        if (user.role == UserRole.superAdmin) return AppRoutes.superAdminDashboard;
        if (user.role == UserRole.admin) return AppRoutes.adminDashboard;
        return user.role == UserRole.teacher
            ? AppRoutes.teacherDashboard
            : AppRoutes.studentDashboard;
      }

      if (isAuthRoute) return null;

      // Profile not yet loaded — splash will fetch it and route correctly.
      final user = ref.read(currentUserProvider);
      if (user.id.isEmpty) return AppRoutes.splash;

      // Super admin can only access super-admin routes.
      if (user.role == UserRole.superAdmin && !loc.startsWith('/super-admin') && loc != AppRoutes.changePassword) {
        return AppRoutes.superAdminDashboard;
      }
      // Admin can only access admin routes.
      if (user.role == UserRole.admin && !loc.startsWith('/admin') && loc != AppRoutes.changePassword) {
        return AppRoutes.adminDashboard;
      }
      if (user.role == UserRole.student && loc.startsWith('/teacher')) {
        return AppRoutes.studentDashboard;
      }
      if (user.role == UserRole.student && loc.startsWith('/admin')) {
        return AppRoutes.studentDashboard;
      }
      if (user.role == UserRole.teacher &&
          loc.startsWith('/student') &&
          !loc.startsWith('/student-result')) {
        return AppRoutes.teacherDashboard;
      }
      if (user.role == UserRole.teacher && loc.startsWith('/admin')) {
        return AppRoutes.teacherDashboard;
      }
      return null;
    },
    routes: [
      // ── Auth ──────────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (ctx, state) => _fade(state, const SplashScreen()),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (ctx, state) => _fade(state, const LoginScreen()),
      ),
      GoRoute(
        path: AppRoutes.signup,
        pageBuilder: (ctx, state) => _fade(state, const SignupScreen()),
      ),

      // ── Student Dashboard ────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.studentDashboard,
        pageBuilder: (ctx, state) => _fade(state, const StudentDashboardScreen()),
      ),

      // ── Exam (Student) ────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.studentExams,
        pageBuilder: (ctx, state) => _fade(state, const ExamListScreen()),
      ),
      GoRoute(
        path: AppRoutes.studentExamDetails,
        pageBuilder: (ctx, state) => _fade(state, ExamDetailScreen(
          examId: state.pathParameters['id']!,
          from: state.uri.queryParameters['from'] ?? 'exams',
        )),
      ),

      // ── Attempt (Exam Taking) ─────────────────────────────────────────
      GoRoute(
        path: AppRoutes.examTaking,
        pageBuilder: (ctx, state) => _fade(state, ExamTakingScreen(
          attemptId: state.pathParameters['attemptId']!,
        )),
      ),
      GoRoute(
        path: AppRoutes.examSubmission,
        pageBuilder: (ctx, state) => _fade(state, ExamSubmissionScreen(
          attemptId: state.pathParameters['attemptId']!,
        )),
      ),
      GoRoute(
        path: AppRoutes.examResult,
        pageBuilder: (ctx, state) => _fade(state, ExamResultScreen(
          attemptId: state.pathParameters['attemptId']!,
        )),
      ),
      GoRoute(
        path: AppRoutes.examResultPending,
        pageBuilder: (ctx, state) => _fade(state, ExamResultPendingScreen(
          examId: state.pathParameters['examId']!,
        )),
      ),
      GoRoute(
        path: AppRoutes.examReview,
        pageBuilder: (ctx, state) => _fade(state, ExamReviewScreen(
          attemptId: state.pathParameters['attemptId']!,
        )),
      ),

      // ── Results (Student Progress) ────────────────────────────────────
      GoRoute(
        path: AppRoutes.studentProgress,
        pageBuilder: (ctx, state) => _fade(state, const ProgressScreen()),
      ),

      // ── User (Student Profile) ────────────────────────────────────────
      GoRoute(
        path: AppRoutes.studentProfile,
        pageBuilder: (ctx, state) => _fade(state, const StudentProfileScreen()),
      ),

      // ── Teacher Dashboard ────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.teacherDashboard,
        pageBuilder: (ctx, state) => _fade(state, const TeacherDashboardScreen()),
      ),

      // ── Exam (Teacher) ────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.teacherExams,
        pageBuilder: (ctx, state) => _fade(state, ExamListTeacherScreen(
          initialFilter: state.uri.queryParameters['filter'] ?? 'all',
        )),
      ),
      GoRoute(
        path: AppRoutes.teacherExamDetails,
        pageBuilder: (ctx, state) => _fade(state, ExamDetailTeacherScreen(
          examId: state.pathParameters['id']!,
        )),
      ),
      GoRoute(
        path: AppRoutes.createExamStep1,
        pageBuilder: (ctx, state) => _fade(state, CreateExamStep1Screen(
          from: state.uri.queryParameters['from'] ?? 'exams',
        )),
      ),
      GoRoute(
        path: AppRoutes.createExamStep2,
        pageBuilder: (ctx, state) => _fade(state, const CreateExamStep2Screen()),
      ),
      GoRoute(
        path: AppRoutes.createExamStep3,
        pageBuilder: (ctx, state) => _fade(state, const CreateExamStep3Screen()),
      ),
      GoRoute(
        path: AppRoutes.editExam,
        pageBuilder: (ctx, state) => _fade(state, EditExamScreen(
          examId: state.pathParameters['id']!,
        )),
      ),

      // ── Results (Teacher) ─────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.examResultsList,
        pageBuilder: (ctx, state) => _fade(state, ExamResultsListScreen(
          examId: state.pathParameters['id']!,
        )),
      ),
      GoRoute(
        path: AppRoutes.studentResultDetail,
        pageBuilder: (ctx, state) => _fade(state, ExamReviewScreen(
          attemptId: state.pathParameters['attemptId']!,
        )),
      ),

      // ── User (Teacher Profile) ────────────────────────────────────────
      GoRoute(
        path: AppRoutes.teacherProfile,
        pageBuilder: (ctx, state) => _fade(state, const TeacherProfileScreen()),
      ),

      // ── User (Change Password) ────────────────────────────────────────
      GoRoute(
        path: AppRoutes.changePassword,
        pageBuilder: (ctx, state) =>
            _fade(state, const ChangePasswordScreen()),
      ),

      // ── Auth (OTP Email Verification) ─────────────────────────────────
      GoRoute(
        path: AppRoutes.verifyEmail,
        pageBuilder: (ctx, state) =>
            _fade(state, const OtpVerificationScreen()),
      ),

      // ── Super Admin ──────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.superAdminDashboard,
        pageBuilder: (ctx, state) =>
            _fade(state, const SuperAdminDashboardScreen()),
      ),
      GoRoute(
        path: AppRoutes.superAdminOrgsList,
        pageBuilder: (ctx, state) =>
            _fade(state, const SuperAdminOrgsListScreen()),
      ),
      GoRoute(
        path: AppRoutes.superAdminCreateOrg,
        pageBuilder: (ctx, state) =>
            _fade(state, const SuperAdminCreateOrgScreen()),
      ),
      GoRoute(
        path: AppRoutes.superAdminProfile,
        pageBuilder: (ctx, state) =>
            _fade(state, const SuperAdminProfileScreen()),
      ),
      GoRoute(
        path: AppRoutes.superAdminOrgDetail,
        pageBuilder: (ctx, state) => _fade(
            state,
            SuperAdminOrgDetailScreen(
                orgId: state.pathParameters['id']!,
                from: state.uri.queryParameters['from'] ?? 'dashboard')),
      ),

      // ── Admin ─────────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.adminDashboard,
        pageBuilder: (ctx, state) =>
            _fade(state, const AdminDashboardScreen()),
      ),
      GoRoute(
        path: AppRoutes.adminTeachers,
        pageBuilder: (ctx, state) =>
            _fade(state, const AdminTeacherListScreen()),
      ),
      GoRoute(
        path: AppRoutes.adminStudents,
        pageBuilder: (ctx, state) =>
            _fade(state, const AdminStudentListScreen()),
      ),
      GoRoute(
        path: AppRoutes.adminClasses,
        pageBuilder: (ctx, state) =>
            _fade(state, const AdminClassListScreen()),
      ),
      GoRoute(
        path: '/admin-class/:id',
        pageBuilder: (ctx, state) => _fade(
            state,
            AdminClassDetailScreen(
                classId: state.pathParameters['id']!)),
      ),
      GoRoute(
        path: AppRoutes.adminOrg,
        pageBuilder: (ctx, state) =>
            _fade(state, const AdminOrgScreen()),
      ),
      GoRoute(
        path: AppRoutes.adminProfile,
        pageBuilder: (ctx, state) =>
            _fade(state, const AdminProfileScreen()),
      ),
    ],

    errorBuilder: (ctx, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri}'),
      ),
    ),
  );
}

final appRouterProvider = Provider<GoRouter>((ref) => buildAppRouter(ref));

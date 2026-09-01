# Scrúdú — Architecture

## Product
Scrúdú is an MCQ exam platform with two roles in V1, three in V2:
- **Student** — discover published exams, take timed MCQs, view results and progress
- **Teacher** — create/publish exams, monitor attempts and student performance
- **Admin** *(V2)* — manage teachers, students, classes, and global scoreboard

---

## Technology Stack
- Flutter + Dart (Material 3)
- Riverpod — state management
- go_router — navigation and role-based routing
- Supabase Auth — sign-in, sign-up, session management
- Supabase PostgreSQL — all data
- Supabase Realtime — live exam/attempt updates
- Supabase Storage *(V2)* — profile photos, question images
- Supabase Edge Functions *(future)* — server-side processing

No custom backend required for V1.

---

## One App, Three Roles
Single Flutter app. Role-based routing after login:

```
Login → fetch profile.role → route to correct area
  student  → /student-dashboard
  teacher  → /teacher-dashboard
  admin    → /admin-dashboard  (V2)
```

Authorization is enforced by Supabase RLS — never by UI alone.

---

## Folder Structure (Actual)

```
lib/
  main.dart
  app/
    router/
      app_router.dart
    localization/
      localization_provider.dart
  core/
    theme/
      colors.dart, text_styles.dart, spacing.dart,
      radius.dart, durations.dart, shadows.dart,
      app_theme.dart, theme.dart
    extensions/
      context_extensions.dart
      string_extensions.dart
    providers/
      app_providers.dart
    services/
      supabase_service.dart
    utils/
      dummy_data.dart
  features/
    auth/
      screens/   (splash, login, signup)
      providers/ (auth_providers)
    dashboard/
      screens/   (student_dashboard, teacher_dashboard)
    exam/
      screens/   (exam_list, exam_detail, create step1/2/3, edit, teacher_detail)
      providers/ (create_exam_provider)
    attempt/
      screens/   (exam_taking, submission, result, review)
      providers/ (exam_session_provider, exam_submission_provider)
    results/
      screens/   (exam_results_list, student_result_detail, progress)
    user/
      screens/   (student_profile, teacher_profile)
  shared/
    models/
      profile_model.dart, exam_model.dart, question_model.dart,
      question_option_model.dart, exam_attempt_model.dart,
      attempt_answer_model.dart
    widgets/
      student_bottom_nav.dart, teacher_bottom_nav.dart,
      status_badge.dart, exam_step_indicator.dart,
      question_card.dart, review_row.dart, form_label.dart,
      app_button.dart, app_card.dart, loading_widget.dart,
      empty_state_widget.dart, app_error_widget.dart
  l10n/
    app_en.arb
```

---

## Routes (Actual)

```
/splash
/login
/signup
/student-dashboard
/student-exams
/student-exam-details/:id
/exam-taking/:attemptId
/exam-result/:attemptId
/exam-review/:attemptId
/student-progress
/student-profile
/teacher-dashboard
/teacher-exams
/teacher-exam-details/:id
/create-exam/step1
/create-exam/step2
/create-exam/step3
/edit-exam/:id
/exam-results/:examId
/student-result-detail/:attemptId
/teacher-profile
```

---

## Data Flow

**Student:** Login → session restore → exam list → start attempt (DB row created) → answer MCQs (local state) → submit → grade & persist → result screen

**Teacher:** Login → create exam (3-step draft) → publish → monitor attempts → view ranked results

---

## Security
RLS policies enforce:
- Students read only published exams
- Students read/write only their own attempts and answers
- Students cannot see other students' results
- Teachers CRUD only their own exams and questions
- Teachers read attempts/results for their own exams only

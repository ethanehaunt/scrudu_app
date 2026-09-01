# Scrúdú V1 — What We Built

**Stack:** Flutter · Riverpod · go_router · Supabase · Dart

---

## Phase 1 — Foundation & Theme System ✅
Set up the project with a centralized design system (`colors`, `text_styles`, `spacing`, `radius`, `durations`, `shadows`) as a single source of truth — no hardcoded values anywhere in the app. Configured go_router, Riverpod, English localization (150+ ARB keys), and Chrome web testing.

## Phase 2 — Auth UI ✅
Splash, Login, and Signup screens with form validation, password strength indicator, and role selector (Student / Teacher). Dummy auth logic navigates to the correct dashboard based on role.

## Phase 3 — Student UI ✅
10 student screens: Dashboard, Exam List, Exam Detail, Exam Taking (timer + MCQ + navigator), Submission Confirmation, Result (with confetti on pass), Answer Review, Progress/History (bar chart), Profile, and Bottom Navigation — all with dummy data.

## Phase 4 — Teacher UI ✅
11 teacher screens: Dashboard, Exam List (with filter chips), Exam Detail (Publish/Unpublish/Close), Create Exam (3-step flow), Edit Exam, Results List (ranked), Student Result Detail, Profile, and Bottom Navigation — all with dummy data.

## Phase 5 — Polish & State Management ✅
Wired exam taking/submission/grading logic, added fade transitions on all routes, fixed dark mode across all screens, replaced hardcoded route strings with `AppRoutes.*` constants, extracted shared widgets (`QuestionCard`, `ReviewRow`, `FormLabel`), and cleaned up all warnings. Zero errors in `flutter analyze`.

## Phase 6 — Supabase Backend ✅
Added Supabase + dotenv. Created the full DB schema (6 tables, RLS policies, indexes, auto-profile trigger). Rewrote auth with real sign-in/sign-up/sign-out and session restore. Built `SupabaseService` covering all CRUD operations. Replaced all dummy providers with live Supabase data across 20+ screens. Added pull-to-refresh everywhere and persisted in-progress exam attempts.

## Phase 7 — Realtime ✅
Subscribed `ExamsNotifier` and `AttemptsNotifier` to Supabase Realtime channels. Live updates arrive silently (no loading flash). Channels are cleaned up on logout/re-login.

## Phase 8 — Exam Taking & Auto-Evaluation ✅
`startAttempt()` creates an in-progress DB row when the student begins. On submit, `gradeAndSaveAttempt()` scores every answer (marks obtained, correct/wrong/skipped), calculates score + percentage, and persists everything via `finalizeAttempt()`. Duplicate submission protected via `maybeSingle()` guard.

## Phase 9 — Results & Analytics ✅
Result screen shows real score, percentage, pass/fail (≥70%), and actual elapsed time. Answer review uses live Supabase data with per-question marks. Student progress bar chart and teacher results list (ranked by %, student names resolved from profiles join) are both fully live.

## Phase 10 — Polish & Optimization ✅
Full-screen error widget with retry on all dashboard/list screens. Silent realtime reload (no flicker). Accessibility tooltips on all icon buttons. Empty states distinct from error states throughout.

## Phase 11 — Testing & Bug Fixes ✅
76 tests passing: model JSON serialization, grading logic, edge cases (zero marks, float precision, null fields), and RLS security rules. Fixed 10+ device bugs including duplicate submission, wrong count, auth error display, teacher UUID shown to users, and session restore on page refresh.

## Phase 12 — Release Config ✅
App name "Scrúdú" and package ID `com.scrudu.app` set in Android + iOS. Version `1.0.0+1`. Android SDK set up (no Android Studio). Debug APK built and installed on device successfully.

---

*V2 plan → see `docs/01_V2_PLAN.md`*

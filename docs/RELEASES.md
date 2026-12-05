# Scrúdú — Release History

One entry per released version. Includes the high-level summary and the full phase plan.

---

## V1.0.0 — Initial Release

**Stack:** Flutter · Riverpod · go_router · Supabase · Dart

**What shipped:**
- Full design system (colors, typography, spacing, radius, durations, shadows) — zero hardcoded values
- Auth: sign-up, login, sign-out, session restore, role-based routing (Student / Teacher)
- Student flow: Dashboard, Exam List, Exam Detail, Exam Taking (timer + MCQ + navigator), Submission, Result (confetti on pass), Answer Review, Progress/History (bar chart), Profile
- Teacher flow: Dashboard, Exam List (filter chips), Exam Detail (Publish/Unpublish/Close), Create Exam (3-step), Edit Exam, Results List (ranked), Student Result Detail, Profile
- Supabase backend: 6 tables, RLS policies, indexes, auto-profile trigger, full CRUD via `SupabaseService`
- Realtime: live exam and attempt updates via Supabase channels, cleaned up on logout
- Exam taking & grading: `startAttempt()`, `gradeAndSaveAttempt()`, `finalizeAttempt()` — scores, marks, percentage persisted
- 76 tests passing: model serialization, grading logic, edge cases, RLS rules
- Release config: app name "Scrúdú", package `com.scrudu.app`, version `1.0.0+1`, debug APK built and installed

---

## V2.0.0 — Classes, Offline Mode & Multi-tenancy

**Stack:** Flutter · Riverpod · go_router · Supabase · connectivity_plus · shared_preferences · pdf · share_plus

**What shipped:**

**Phase 1 — Backend / Config**
- Dark mode preference persisted to `profiles` table; restored on login
- Deep links via go_router for shared exam URLs
- Question shuffling per attempt (questions + options); toggle in create/edit exam
- Attempt limits — teacher sets max retakes; enforced at `startAttempt()`

**Phase 2 — Form Additions**
- Negative marking per wrong answer; grading logic updated
- Exam scheduling — start/end date-time windows; enforced server-side
- Question bookmarking during exam taking (local state, highlighted in jump grid)
- Duplicate exam — one-tap copy of exam + questions + options

**Phase 3 — New Screens**
- Change Password screen (all roles); uses Supabase `updateUser()`
- OTP email verification screen; shown on login if email not confirmed

**Phase 4 — Teacher Productivity**
- Per-question analytics tab on results screen (% correct per question, color-coded bars)
- Bulk CSV question import — parsed into question drafts in Step 2

**Phase 5 — Admin Role & Teacher Onboarding**
- `UserRole.admin` with dedicated dashboard, teacher list, student list
- Teacher invite flow via Edge Function (temp password → forced change on first login)
- `must_change_password` flag drives redirect to Change Password before dashboard

**Phase 6 — Exports & Pass Threshold**
- Pass threshold field on exams (default 70%); replaces all hardcoded values
- Scoreboard export (PDF/CSV) from results screen via system share sheet
- Student marksheet PDF from result detail screen
- New packages: `pdf`, `path_provider`, `share_plus`; new `ExportService`

**Phase 7 — Question Types & Offline Mode**
- Multiple question types without schema change: min 2 / max 4 options; True/False = 2 opts; FIB uses `___` in question text
- Full offline mode: answers queued to `SharedPreferences` on submit when offline; auto-synced via `offlineSyncProvider` on reconnect
- New packages: `connectivity_plus`, `shared_preferences`; new `OfflineService`

**Phase 8 — Structural Changes**
- **Classes** — admin creates classes, assigns teachers + students; exams optionally scoped to a class; new `classes` + `class_members` tables; new Admin Class screens
- **Question Pool** — teacher sets "Questions per Attempt" count; random subset picked per attempt; `question_pool_size` on `exams`
- **Result Release** — Immediate or Scheduled release mode; student sees pending screen until released; teacher "Release Now" button on exam detail; `result_release_mode` + `result_released_at` on `exams`
- **Multi-tenancy / Orgs** — `organisations` table with `join_code`; `org_id` on profiles/exams/classes; RLS fully org-scoped; admin signup auto-creates org; student signup via join code; new Admin Organisation screen

**Schema additions:** `classes`, `class_members`, `organisations`; new columns: `class_id`, `question_pool_size`, `result_release_mode`, `result_released_at`, `org_id` (profiles, exams, classes); `my_org_id()` helper function; org-scoped triggers and updated RLS policies across all tables

---

### V2 — Full Phase Plan

Ordered from smallest to largest change. Phases that touch only logic/config come first, new screens come later, big structural changes come last.

#### ~~Phase 1 — Pure Backend / Config (No UI changes, no new screens)~~

- ~~**Dark mode persistence** — save theme preference to `profiles` table on toggle; read on login. No new screen, toggle already exists in profile.~~
- ~~**Deep links** — configure go_router to handle shared exam URLs that open directly to exam detail. Routing config change only.~~
- ~~**Question shuffling** — randomize question + option order per student at exam start. Backend logic only; add one toggle field to create/edit exam form (existing screen).~~
- ~~**Attempt limits** — teacher sets max retakes per exam. Add one integer field to create/edit exam form + enforce on start attempt. No new screen.~~

---

#### ~~Phase 2 — Small Form Additions (Existing screens modified)~~

- ~~**Negative marking** — add a "negative marks per wrong answer" field to create/edit exam (e.g. -0.5). Update grading logic in `gradeAndSaveAttempt()`. No new screen.~~
- ~~**Exam scheduling** — add start date/time + end date/time pickers to create/edit exam. Enforce window in `startAttempt()`. No new screen.~~
- ~~**Bookmarking questions** — add a bookmark icon on the exam taking screen. Flagged questions highlighted in the jump grid. Local state only, no DB change.~~
- ~~**Duplicate exam** — add a "Duplicate" action button on exam detail screen. One Supabase call to copy exam + questions + options. No new screen.~~

---

#### ~~Phase 3 — Simple New Screens~~

- ~~**Change password** — one form screen (current password + new password + confirm). Available from all profile screens. Uses Supabase `updateUser()`. One new screen, all roles.~~
- ~~**OTP email verification** — on login, if `emailConfirmedAt == null` → redirect to OTP screen instead of dashboard. 6-digit input, resend button with cooldown. One new screen.~~

---

#### ~~Phase 4 — Teacher Productivity~~

- ~~**Per-question analytics** — tab layout on exam results screen (Students / Analytics). Analytics tab shows % correct per question with color-coded bar. No new screen.~~
- ~~**Bulk import questions** — "Import CSV" button in Step 2 opens a bottom sheet; CSV parsed into question drafts and appended to existing questions.~~

---

#### ~~Phase 5 — Admin Role & Teacher Onboarding~~

- ~~**Admin role** — `UserRole.admin` added. Admin account created manually in Supabase. New admin screens: dashboard (global stats), teacher list, student list. Teacher role option removed from public signup.~~
- ~~**Teacher invite flow** — admin enters teacher email → Edge Function generates temp password and creates auth user → teacher logs in with temp password → forced password change (`must_change_password` flag in profiles). No OTP required for teacher invite.~~
- ~~**Forced password change** — `must_change_password` flag drives redirect to Change Password screen before dashboard. Flag cleared on completion.~~

---

#### ~~Phase 6 — Improvements & Exports~~

- ~~**Pass threshold** — teacher sets a minimum % to pass per exam (e.g. 60%). Field added to create/edit exam (Step 1). All pass/fail logic uses this value; no more hardcoded 70%.~~
- ~~**Exam scoreboard export (teacher)** — blue download icon in app bar on results screen → bottom sheet → PDF or CSV file shared via system share sheet.~~
- ~~**Marksheet (student)** — "Download Marksheet" button on student result detail screen → PDF shared via system share sheet.~~
- ~~**New packages:** `pdf`, `path_provider`, `share_plus`. New `ExportService` at `lib/features/exam/services/export_service.dart`.~~
- ~~**DB:** `pass_threshold integer NOT NULL DEFAULT 70` added to `exams` table.~~

---

#### ~~Phase 7 — Larger Features~~

- ~~**Multiple question types** — No separate question_type field in DB. Min 2, max 4 options per question. Empty options filtered before saving to DB and hidden from students in exam UI. True/False = 2 options; FIB = use `___` in question text. No schema change. New packages: none.~~
- ~~**Offline mode** — Answers queued locally (SharedPreferences) when submit is attempted offline. Auto-syncs when connectivity restores via `offlineSyncProvider` listener. New packages: `connectivity_plus`, `shared_preferences`. New `OfflineService`. Modified: `exam_submission_screen.dart`, `exam_submission_provider.dart`, `app_providers.dart`, `main.dart`.~~

---

#### ~~Phase 8 — Structural Changes~~

- ~~**Classes** — admin creates classes (e.g. "Class 10-A"), assigns teachers + students. New screens: class list, class detail. Schema: `classes` + `class_members` tables. Exams optionally scoped to a class.~~
- ~~**Question Pool (Subset per Attempt)** — teacher sets a "Questions per Attempt" count on the exam (e.g. exam has 50 questions, show 20 per attempt). On each attempt start, a random subset is picked — each retake feels different. If not set, all questions are shown (current behaviour). Schema: `question_pool_size` nullable integer on `exams`. No new screen — one new field in create/edit exam Step 1.~~
- ~~**Result Release** — teacher controls when students see their result. Two modes: **Immediate** (default, current behaviour) or **Scheduled release** (teacher sets a release date/time; students see "pending" screen until then; teacher taps "Publish Results" on exam detail to release for all). Schema: `result_released_at` field on `exams`; computed `is_result_visible` flag.~~
- ~~**Multi-tenancy / Orgs** — multiple organisations (schools/institutes) can use the same app independently — each with their own admins, teachers, and students. Data is fully isolated between orgs. Depends on Classes being stable first. Schema change: new `organisations` table; all tables scoped by `org_id`.~~

---

*Active working doc for next version → see `V3_RELEASE.md`*

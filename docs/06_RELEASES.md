# Scrúdú — Release History

One entry per released version. Each summary is added here once that version is complete.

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

*Active working doc for next version → see `07_V2_RELEASE.md`*

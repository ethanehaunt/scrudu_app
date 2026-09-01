# Scrúdú V2 — Feature Plan

Ordered from smallest to largest change. Phases that touch only logic/config come first, new screens come later, big structural changes come last.

---

## ~~Phase 1 — Pure Backend / Config (No UI changes, no new screens)~~

- ~~**Dark mode persistence** — save theme preference to `profiles` table on toggle; read on login. No new screen, toggle already exists in profile.~~
- ~~**Deep links** — configure go_router to handle shared exam URLs that open directly to exam detail. Routing config change only.~~
- ~~**Question shuffling** — randomize question + option order per student at exam start. Backend logic only; add one toggle field to create/edit exam form (existing screen).~~
- ~~**Attempt limits** — teacher sets max retakes per exam. Add one integer field to create/edit exam form + enforce on start attempt. No new screen.~~

---

## ~~Phase 2 — Small Form Additions (Existing screens modified)~~

- ~~**Negative marking** — add a "negative marks per wrong answer" field to create/edit exam (e.g. -0.5). Update grading logic in `gradeAndSaveAttempt()`. No new screen.~~
- ~~**Exam scheduling** — add start date/time + end date/time pickers to create/edit exam. Enforce window in `startAttempt()`. No new screen.~~
- ~~**Bookmarking questions** — add a bookmark icon on the exam taking screen. Flagged questions highlighted in the jump grid. Local state only, no DB change.~~
- ~~**Duplicate exam** — add a "Duplicate" action button on exam detail screen. One Supabase call to copy exam + questions + options. No new screen.~~

---

## ~~Phase 3 — Simple New Screens~~

- ~~**Change password** — one form screen (current password + new password + confirm). Available from all profile screens. Uses Supabase `updateUser()`. One new screen, all roles.~~
- ~~**OTP email verification** — on login, if `emailConfirmedAt == null` → redirect to OTP screen instead of dashboard. 6-digit input, resend button with cooldown. One new screen.~~

---

## ~~Phase 4 — Teacher Productivity~~

- ~~**Per-question analytics** — tab layout on exam results screen (Students / Analytics). Analytics tab shows % correct per question with color-coded bar. No new screen.~~
- ~~**Bulk import questions** — "Import CSV" button in Step 2 opens a bottom sheet; CSV parsed into question drafts and appended to existing questions.~~

---

## ~~Phase 7 — Admin Role & Teacher Onboarding~~

- ~~**Admin role** — `UserRole.admin` added. Admin account created manually in Supabase. New admin screens: dashboard (global stats), teacher list, student list. Teacher role option removed from public signup.~~
- ~~**Teacher invite flow** — admin enters teacher email → Edge Function generates temp password and creates auth user → teacher logs in with temp password → forced password change (`must_change_password` flag in profiles). No OTP required for teacher invite.~~
- ~~**Forced password change** — `must_change_password` flag drives redirect to Change Password screen before dashboard. Flag cleared on completion.~~

---

## Later Phase — Deferred Items

> These were intentionally skipped in V2 and grouped here for the next release.

- **Exam sections** — teacher toggles "Use sections" at exam creation. When off (default), a single default section is auto-created silently — DB structure is identical, but section UI is hidden from both teacher and student, preserving today's experience. When on, teacher adds named sections (e.g. "Physics", "Chemistry") each with its own time limit, negative marking, and questions; sections run sequentially during exam taking with their own countdown timer. One unified schema: `exam_sections` table always used; questions always belong to a section.
- **Image in questions** — teacher attaches one image per question via Supabase Storage. Image picker in `QuestionCard`, image display in exam taking screen.
- **Profile photo upload** — avatar uploads to Supabase Storage instead of showing initials.
- **Classes** — admin creates classes (e.g. "Class 10-A"), assigns teachers + students. New screens: class list, class detail. Schema: `classes` + `class_members` tables. Exams optionally scoped to a class.

---

## Phase 5 — Student Engagement

- **Leaderboard** — teacher toggles per exam; students see a ranked list after submitting. Adds a tab to the result/results-list screen. One toggle in create exam, one new tab.
- **Certificates** — auto-generate a pass certificate when score ≥ pass threshold. PDF or shareable card. One new screen triggered from result screen.

---

## Phase 6 — Larger Features

- **Question bank** — questions saved independently from exams, reusable across multiple exams. New screens: question bank list, add/edit question. Schema change: new `question_bank` table.
- **Multiple question types** — True/False, Fill in the blank alongside MCQ. Schema change to `questions.question_type`. New question card variants in Step 2 / edit exam.
- **Manual grading** — for short-answer questions, teacher reviews and scores each answer. New grading screen per attempt. Requires multiple question types to be done first.
- **Offline mode** — cache exam questions locally on start; submit when back online. Uses local storage + sync queue. Significant architecture change.

---

## Separate Track — Decide When Ready

| Track | What it needs |
|---|---|
| **Notifications** | Push (FCM) or Supabase Edge Functions + email provider — independent decision |
| **Multi-tenancy / Orgs** | Depends on Classes being stable first |
| **Localization (Hindi)** | Can be done any time — ARB structure already in place from V1 |

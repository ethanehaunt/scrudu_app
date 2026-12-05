# Scrúdú V3 — Feature Plan

---

## Phase 1 — Manual Grading

For free-text / short-answer question types (future). Teacher reviews each student's written answer and assigns a score manually. New grading screen per attempt, per question. Requires free-text question type to be added first.

> **Prerequisite:** Multiple question types (Phase 9 of V2) must include a free-text/short-answer type before this is relevant.

---

## Phase 2 — Exam Sections

Teacher toggles "Use sections" at exam creation. When off (default), a single default section is auto-created silently — DB structure is identical, but section UI is hidden from both teacher and student. When on, teacher adds named sections (e.g. "Physics", "Chemistry") each with its own time limit, negative marking, and questions; sections run sequentially during exam taking with their own countdown timer. One unified schema: `exam_sections` table always used; questions always belong to a section.

---

## Phase 3 — Notifications

Push notifications (FCM) or email via Supabase Edge Functions. Examples: exam published → notify students, result published → notify students, invite sent → notify teacher. Requires choosing a notification provider (FCM for push, SMTP/Resend for email).

---

## Future Scope

- **Question Bank** — questions saved independently from exams and reusable across multiple exams. Teacher builds a bank of questions, then picks from it when creating an exam. New screens: question bank list, add/edit question. Schema change: new `question_bank` table; questions reference bank entry optionally. Prerequisite: Multiple question types (V2) stable first.

---

## Separate Track — Decide When Ready

| Track | Notes |
|---|---|
| **Image in questions** | Supabase Storage cost — hold until out of dev stage |
| **Profile photo upload** | Supabase Storage cost — hold until out of dev stage |
| **Localization** | Language not yet decided — revisit before implementing |

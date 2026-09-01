# Scrúdú — Technical Decisions

## 1. One Flutter App, Role-Based UX
Student, teacher, and admin share auth, design system, models, and exam infrastructure. Separate apps would duplicate all of this for no gain. Role is read from `profiles.role` after login and drives routing.

## 2. Supabase (No Custom Backend)
Supabase provides Auth + PostgreSQL + RLS + Realtime + Storage in one platform. No custom backend server needed for V1 or V2. Edge Functions added only when server-side processing is required.

## 3. Feature-Based Folder Structure
Code organized by feature (`auth/`, `exam/`, `attempt/`, `results/`) not by layer (`controllers/`, `repositories/`). Makes it easy to find, change, and delete a feature without touching unrelated code.

## 4. Riverpod (AsyncNotifierProvider)
`AsyncNotifierProvider` for all Supabase data — handles loading/error/data states cleanly. `StateProvider` for lightweight UI state (draft forms, theme). Sync convenience providers (`examsListProvider`) wrap async providers for backward-compatible screen access.

## 5. go_router with Fade Transitions
Clean declarative route definitions. Role-based redirects via `_AuthRefreshStream` (ChangeNotifier) that reacts to Supabase auth state changes. All 22 routes use a shared `_fade()` helper (200ms `CustomTransitionPage`).

## 6. Separate Questions and Options Tables
`questions` + `question_options` instead of hardcoded `option_a/b/c/d` columns. Supports variable option counts and future question types (True/False, short answer) without schema changes.

## 7. Persist Results at Submission Time
`attempt_answers` stores `is_correct` and `marks_obtained` at the moment of submission. Editing an exam later never changes historical results.

## 8. RLS is the Authorization Boundary
Client-side role checks are for UX only. Every data operation is enforced by Supabase Row Level Security policies. The client cannot be trusted.

## 9. Supabase Realtime for Live Updates
`ExamsNotifier` and `AttemptsNotifier` subscribe to Supabase Realtime channels. Updates arrive via `_silentReload()` — no loading flash. Channels cleaned up on provider dispose (handles logout/re-login correctly).

## 10. Centralized Design Tokens
All colors, typography, spacing, radius, durations, and shadows in `lib/core/theme/`. Change a color in one place → entire app updates. No hardcoded values in widget files.

## 11. Duplicate Submission Guard
`startAttempt()` uses `maybeSingle()` to return an existing in-progress row instead of inserting a duplicate. `finalizeAttempt()` deletes old answers before re-inserting, making it idempotent.

## 12. Avoid Over-Engineering
No unnecessary abstraction layers. Pattern: `UI → Provider → SupabaseService → Supabase`. More abstraction only if complexity genuinely justifies it.

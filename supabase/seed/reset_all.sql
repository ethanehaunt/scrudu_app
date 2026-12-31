-- ============================================================
-- Scrúdú — Full Database Reset
-- Run BEFORE scrudu_supabase.sql to start fresh.
-- Drops ALL data, tables, types, functions, triggers, and policies.
-- Safe to run on a clean DB (uses IF EXISTS everywhere).
-- ============================================================

-- ── 1. Drop auth trigger (public table triggers are removed by CASCADE) ──
drop trigger if exists on_auth_user_created on auth.users;

-- ── 2. Drop tables (CASCADE removes triggers, policies, indexes, FKs) ──
drop table if exists public.attempt_answers cascade;
drop table if exists public.exam_attempts cascade;
drop table if exists public.question_options cascade;
drop table if exists public.questions cascade;
drop table if exists public.exams cascade;
drop table if exists public.class_members cascade;
drop table if exists public.classes cascade;
drop table if exists public.profiles cascade;
drop table if exists public.organisations cascade;

-- ── 3. Drop functions (now safe — policies that referenced them are gone) ──
drop function if exists public.handle_new_user();
drop function if exists public.my_org_id();
drop function if exists public.is_super_admin();
drop function if exists public.set_org_id_from_user();
drop function if exists public.cleanup_orphan_orgs();

-- ── 4. Clean up auth users ─────────────────────────────────────
delete from auth.identities;
delete from auth.sessions;
delete from auth.refresh_tokens;
delete from auth.mfa_amr_claims;
delete from auth.mfa_challenges;
delete from auth.mfa_factors;
delete from auth.users;

-- ── 5. Drop custom enum types ──────────────────────────────────
drop type if exists public.user_role;
drop type if exists public.exam_status;
drop type if exists public.attempt_status;

-- ============================================================
-- Done! Database is clean and ready for scrudu_supabase.sql.
-- ============================================================

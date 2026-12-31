-- ============================================================
-- Scrúdú — Super Admin Seed
-- Run AFTER scrudu_supabase.sql (needs the super_admin enum value).
-- Safe to re-run: cleans the super admin row before inserting.
--
-- Login: superadmin@scrudu.test / Super@1234
-- ============================================================

-- ── Clean previous super admin seed ─────────────────────────
delete from public.profiles    where id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee';
delete from auth.identities    where user_id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee';
delete from auth.users         where id = 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee';

-- ── Auth user ───────────────────────────────────────────────
insert into auth.users (
  id, instance_id, aud, role, email,
  encrypted_password, email_confirmed_at,
  created_at, updated_at,
  raw_app_meta_data, raw_user_meta_data,
  is_sso_user,
  confirmation_token, recovery_token,
  email_change_token_new, email_change
) values (
  'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee',
  '00000000-0000-0000-0000-000000000000',
  'authenticated', 'authenticated',
  'superadmin@scrudu.test',
  crypt('Super@1234', gen_salt('bf')),
  now(), now(), now(),
  '{"provider":"email","providers":["email"]}',
  '{"name":"Platform Super Admin","role":"super_admin"}',
  false, '', '', '', ''
);

-- ── Identity (required for email/password login) ────────────
insert into auth.identities (
  id, user_id, identity_data, provider, provider_id,
  last_sign_in_at, created_at, updated_at
) values (
  gen_random_uuid(),
  'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee',
  '{"sub":"eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee","email":"superadmin@scrudu.test","email_verified":true}',
  'email', 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee',
  now(), now(), now()
);

-- ============================================================
-- Done! Super admin is ready:
--   Email:    superadmin@scrudu.test
--   Password: Super@1234
--   Role:     super_admin (no org — platform-level)
-- ============================================================

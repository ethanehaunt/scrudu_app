# User Management Guide

## Overview

Scrudu has four roles — **Super Admin**, **Admin**, **Teacher**, and **Student**.

- **Super Admin** is a single platform-level user (no org) who can view all orgs and create new ones
- **Signup screen** is for **students only** (no role selector in UI)
- **Teachers** are added by an admin via the **Invite Teacher** flow
- **Admins** are created by the **Super Admin** via the Create Organisation screen, or directly in the **database** (Supabase SQL Editor)

The `handle_new_user` database trigger automatically creates profiles and wires org membership.

---

## 1. Super Admin (Platform Level)

The super admin is a single user who manages all organisations from the app. There is no org assignment for this role.

### Via Supabase SQL Editor (one-time setup)

```sql
insert into auth.users (
  id, instance_id, email,
  encrypted_password, email_confirmed_at,
  raw_user_meta_data,
  aud, role,
  confirmation_token, recovery_token,
  email_change_token_new, email_change
) values (
  gen_random_uuid(),
  '00000000-0000-0000-0000-000000000000',
  'superadmin@yourdomain.com',
  crypt('YourSecurePassword', gen_salt('bf')),
  now(),
  '{"name": "Platform Admin", "role": "super_admin"}'::jsonb,
  'authenticated', 'authenticated',
  '', '', '', ''
);
```

The trigger creates a profile with `role = super_admin` and `org_id = NULL`.

### What Super Admin Can Do

- **Dashboard**: View all organisations with member counts (admins, teachers, students)
- **Org Detail**: Drill into any org to see teachers (with exam counts), students (with attempt counts), and admins
- **Create Organisation**: Create a new org + its first admin user. The admin receives a temporary password and must change it on first login. This calls the `create-admin` Edge Function.

---

## 2. Create an Admin (new Organisation)

Admins are created by the Super Admin from the app, or via the Supabase SQL Editor.

### Option A: Super Admin Creates via the App (recommended)

1. Log in as **Super Admin**
2. Go to **Create Org** tab
3. Enter org name, admin name, admin email, and a temporary password
4. Submit

This creates the org row and invokes the `create-admin` Edge Function, which creates the admin user via `auth.admin.createUser()`, fixes the org assignment, and sets `must_change_password = true`.

> **Deploy:** `supabase functions deploy create-admin`

### Option B: Via Supabase SQL Editor

```sql
insert into auth.users (
  id, instance_id, email,
  encrypted_password, email_confirmed_at,
  raw_user_meta_data,
  aud, role,
  confirmation_token, recovery_token,
  email_change_token_new, email_change
) values (
  gen_random_uuid(),
  '00000000-0000-0000-0000-000000000000',
  'newadmin@example.com',
  crypt('SecurePass@123', gen_salt('bf')),
  now(),
  '{"name": "New Admin", "role": "admin", "org_name": "My School"}'::jsonb,
  'authenticated', 'authenticated',
  '', '', '', ''
);
```

The `handle_new_user` trigger fires automatically and:
- Creates a new organisation (name from `org_name`, or the email domain if omitted)
- Generates a unique 8-character **join code** (e.g. `A3F1B9C2`)
- Creates the admin profile linked to that org

### After Creation

The admin logs in and can find the org's **join code** in the Organisation / Settings screen. Share this code with teachers and students who need to join.

---

## 3. Add a Teacher

Teachers cannot sign up themselves. An admin must invite them.

### Option A: Admin Invites via the App (recommended)

1. Log in as **Admin**
2. Go to **Teachers** section
3. Tap **Invite Teacher**
4. Enter the teacher's name and email
5. Submit

This calls the `invite-teacher` Supabase Edge Function, which:
- Sends an **invite link email** to the teacher via Supabase's configured email provider (`auth.admin.inviteUserByEmail`)
- Passes `org_id` in metadata so the `handle_new_user` trigger auto-joins the teacher to the admin's org
- Sets `must_change_password = true` on the profile

The teacher receives the email, clicks the invite link, and is redirected to the app to set their password.

> **Prerequisite:** An SMTP provider must be configured in the Supabase Dashboard (Auth > Email Settings) for invite emails to be delivered. Supabase provides a built-in email provider for development (rate-limited). For production, configure a custom SMTP (e.g. Resend, SendGrid, AWS SES).

> **Deploy:** After updating the Edge Function, deploy it with: `supabase functions deploy invite-teacher`

### Option B: Via Supabase SQL Editor

```sql
-- Replace <ORG_UUID> with the organisation's UUID
insert into auth.users (
  id, instance_id, email,
  encrypted_password, email_confirmed_at,
  raw_user_meta_data,
  aud, role,
  confirmation_token, recovery_token,
  email_change_token_new, email_change
) values (
  gen_random_uuid(),
  '00000000-0000-0000-0000-000000000000',
  'teacher@example.com',
  crypt('TempPass@123', gen_salt('bf')),
  now(),
  '{"name": "Ms. Jane Smith", "role": "teacher", "org_id": "<ORG_UUID>"}'::jsonb,
  'authenticated', 'authenticated',
  '', '', '', ''
);
```

> When `org_id` is passed in metadata, the trigger skips org creation and directly assigns the teacher to that org.

### Finding Your Org UUID

```sql
select id, name, join_code from public.organisations;
```

---

## 4. Add a Student

Students sign up through the app using the organisation's **join code**.

### Via the App (Signup Screen)

1. The admin shares the org's **join code** with students
2. Student opens the app and taps **Sign Up**
3. Enters name, email, password, and the **Organisation Code** (join code)
4. Submits

The signup screen is student-only — there is no role selector. The trigger looks up the org by join code and links the student's profile to it.

### Via Supabase SQL Editor

```sql
insert into auth.users (
  id, instance_id, email,
  encrypted_password, email_confirmed_at,
  raw_user_meta_data,
  aud, role,
  confirmation_token, recovery_token,
  email_change_token_new, email_change
) values (
  gen_random_uuid(),
  '00000000-0000-0000-0000-000000000000',
  'student@example.com',
  crypt('Student@123', gen_salt('bf')),
  now(),
  '{"name": "John Doe", "role": "student", "join_code": "SCRUDU01"}'::jsonb,
  'authenticated', 'authenticated',
  '', '', '', ''
);
```

> The join code is case-insensitive and trimmed automatically.

---

## Email Flows

All emails are sent by **Supabase Auth's configured email provider** — no custom SMTP code in the app.

| Flow | What's Sent | Triggered By |
|------|-------------|-------------|
| **Student signup** | OTP confirmation code | `supabase.auth.signUp()` — Supabase sends automatically |
| **Teacher invite** | Invite link to set password | `auth.admin.inviteUserByEmail()` in the Edge Function |
| **Forgot password** | Password reset link | `supabase.auth.resetPasswordForEmail()` on login screen |
| **Admin (SQL insert)** | None — email pre-confirmed | `email_confirmed_at: now()` in the INSERT |

### Setup Required

Configure an email provider in the **Supabase Dashboard → Auth → Email Settings**:
- **Development:** Supabase's built-in provider works out of the box (rate-limited to ~4 emails/hour)
- **Production:** Configure custom SMTP (Resend, SendGrid, AWS SES, etc.)

The invite email template can be customised in **Auth → Email Templates → Invite User**.

---

## How the Trigger Works

The `handle_new_user` trigger (`public.handle_new_user()`) runs on every `auth.users` INSERT:

| Role | Metadata | Trigger Behaviour |
|------|----------|-------------------|
| `super_admin` | `role: "super_admin"` | Creates profile with **no org** (`org_id = NULL`) |
| `admin` | `role: "admin"` | Creates a **new org** (name from `org_name` or email domain), generates a join code |
| `teacher` | `role: "teacher"`, `org_id: "<uuid>"` | Joins the **specified org** directly |
| `student` | `role: "student"`, `join_code: "CODE"` | Looks up org by **join code** and joins it |
| Any role | `org_id: "<uuid>"` | Joins the specified org (bypass for SQL inserts) |

---

## Token Columns

When inserting directly into `auth.users`, these columns **must be empty strings** (not NULL):

```
confirmation_token, recovery_token, email_change_token_new, email_change
```

Setting them to NULL causes a GoTrue 500 error on login.

---

## Quick Reference — Test Credentials

| Role | Email | Password |
|------|-------|----------|
| Super Admin | `superadmin@scrudu.test` | `Test@1234` |
| Admin | `admin@scrudu.test` | `Test@1234` |
| Teacher | `teacher@scrudu.test` | `Test@1234` |
| Student 1 | `student1@scrudu.test` | `Test@1234` |
| Student 2 | `student2@scrudu.test` | `Test@1234` |

**Org join code:** `SCRUDU01`

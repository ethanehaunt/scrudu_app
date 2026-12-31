-- ============================================================
-- Scrúdú — Master Database Schema (V1 + V2)
-- Run this in: Supabase Dashboard → SQL Editor
-- One file = one source of truth. Re-run on a fresh project
-- to get a complete, working database from scratch.
-- ============================================================

-- ── 1. profiles ──────────────────────────────────────────────
-- Mirrors auth.users; one row per user, created on sign-up.
create type user_role as enum ('student', 'teacher', 'admin');

create table public.profiles (
  id                   uuid        primary key references auth.users(id) on delete cascade,
  name                 text        not null,
  email                text        not null unique,
  role                 user_role   not null default 'student',
  avatar_url           text,
  theme_mode           text        not null default 'light',
  must_change_password boolean     not null default false,
  created_at           timestamptz not null default now()
);

-- ── 2. exams ─────────────────────────────────────────────────
create type exam_status as enum ('draft', 'published', 'closed');

create table public.exams (
  id                     uuid        primary key default gen_random_uuid(),
  teacher_id             uuid        not null references public.profiles(id) on delete cascade,
  title                  text        not null,
  description            text        not null default '',
  status                 exam_status not null default 'draft',
  total_marks            integer     not null default 0,
  duration_minutes       integer     not null default 30,
  question_count         integer     not null default 0,
  shuffle_questions      boolean     not null default false,
  max_attempts           integer     not null default 0,
  negative_marks_per_wrong numeric(4,2) not null default 0,
  scheduled_start        timestamptz,
  scheduled_end          timestamptz,
  pass_threshold         integer     not null default 70,
  created_at             timestamptz not null default now(),
  published_at           timestamptz
);

-- ── 3. questions ─────────────────────────────────────────────
create table public.questions (
  id          uuid    primary key default gen_random_uuid(),
  exam_id     uuid    not null references public.exams(id) on delete cascade,
  text        text    not null,
  marks       integer not null default 1,
  order_index integer not null default 0
);

-- ── 4. question_options ──────────────────────────────────────
create table public.question_options (
  id          uuid    primary key default gen_random_uuid(),
  question_id uuid    not null references public.questions(id) on delete cascade,
  text        text    not null,
  order_index integer not null default 0,
  is_correct  boolean not null default false
);

-- ── 5. exam_attempts ─────────────────────────────────────────
create type attempt_status as enum ('inProgress', 'submitted', 'graded');

create table public.exam_attempts (
  id           uuid           primary key default gen_random_uuid(),
  exam_id      uuid           not null references public.exams(id) on delete cascade,
  student_id   uuid           not null references public.profiles(id) on delete cascade,
  score        integer        not null default 0,
  total_marks  integer        not null default 0,
  percentage   numeric(5, 2)  not null default 0,
  status       attempt_status not null default 'inProgress',
  started_at   timestamptz    not null default now(),
  submitted_at timestamptz,
  unique (exam_id, student_id)
);

-- ── 6. attempt_answers ───────────────────────────────────────
-- question_id is SET NULL (not CASCADE) so historical answers
-- survive when a teacher edits an exam (delete + re-insert questions).
create table public.attempt_answers (
  id                 uuid    primary key default gen_random_uuid(),
  attempt_id         uuid    not null references public.exam_attempts(id) on delete cascade,
  question_id        uuid    references public.questions(id) on delete set null,
  selected_option_id uuid    references public.question_options(id) on delete set null,
  is_correct         boolean not null default false,
  marks_obtained     integer not null default 0,
  unique (attempt_id, question_id)
);

-- ── Indexes ──────────────────────────────────────────────────
create index on public.exams (teacher_id);
create index on public.questions (exam_id, order_index);
create index on public.question_options (question_id, order_index);
create index on public.exam_attempts (student_id);
create index on public.exam_attempts (exam_id);
create index on public.attempt_answers (attempt_id);

-- ── RLS: enable on all tables ────────────────────────────────
alter table public.profiles         enable row level security;
alter table public.exams            enable row level security;
alter table public.questions        enable row level security;
alter table public.question_options enable row level security;
alter table public.exam_attempts    enable row level security;
alter table public.attempt_answers  enable row level security;

-- ── RLS Policies ─────────────────────────────────────────────

-- profiles
create policy "profiles: read all"
  on public.profiles for select using (true);

create policy "profiles: insert own"
  on public.profiles for insert
  with check (id = auth.uid());

create policy "profiles: update own"
  on public.profiles for update
  using (id = auth.uid());

create policy "profiles: admin update any"
  on public.profiles for update
  using (
    exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'admin'
    )
  );

-- exams
create policy "exams: read published or own"
  on public.exams for select
  using (status = 'published' or teacher_id = auth.uid());

create policy "exams: teacher insert"
  on public.exams for insert
  with check (teacher_id = auth.uid());

create policy "exams: teacher update"
  on public.exams for update
  using (teacher_id = auth.uid());

create policy "exams: teacher delete"
  on public.exams for delete
  using (teacher_id = auth.uid());

-- questions
create policy "questions: read"
  on public.questions for select using (
    exists (
      select 1 from public.exams e
      where e.id = exam_id
        and (e.status = 'published' or e.teacher_id = auth.uid())
    )
  );

create policy "questions: teacher write"
  on public.questions for all
  using (
    exists (
      select 1 from public.exams e
      where e.id = exam_id and e.teacher_id = auth.uid()
    )
  );

-- question_options
create policy "question_options: read"
  on public.question_options for select using (
    exists (
      select 1 from public.questions q
      join public.exams e on e.id = q.exam_id
      where q.id = question_id
        and (e.status = 'published' or e.teacher_id = auth.uid())
    )
  );

create policy "question_options: teacher write"
  on public.question_options for all
  using (
    exists (
      select 1 from public.questions q
      join public.exams e on e.id = q.exam_id
      where q.id = question_id and e.teacher_id = auth.uid()
    )
  );

-- exam_attempts
create policy "attempts: student read own or teacher read"
  on public.exam_attempts for select
  using (
    student_id = auth.uid()
    or exists (
      select 1 from public.exams e
      where e.id = exam_id and e.teacher_id = auth.uid()
    )
  );

create policy "attempts: student insert"
  on public.exam_attempts for insert
  with check (student_id = auth.uid());

create policy "attempts: student update own"
  on public.exam_attempts for update
  using (student_id = auth.uid());

-- attempt_answers
create policy "answers: read"
  on public.attempt_answers for select
  using (
    exists (
      select 1 from public.exam_attempts a
      where a.id = attempt_id
        and (
          a.student_id = auth.uid()
          or exists (
            select 1 from public.exams e
            where e.id = a.exam_id and e.teacher_id = auth.uid()
          )
        )
    )
  );

create policy "answers: student write"
  on public.attempt_answers for all
  using (
    exists (
      select 1 from public.exam_attempts a
      where a.id = attempt_id and a.student_id = auth.uid()
    )
  );

-- ── Auto-create profile on sign-up ───────────────────────────
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, name, email, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'name', split_part(new.email, '@', 1)),
    new.email,
    coalesce((new.raw_user_meta_data->>'role')::user_role, 'student')
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- ── Phase 8.2 — Classes ───────────────────────────────────────
create table public.classes (
  id         uuid        primary key default gen_random_uuid(),
  name       text        not null,
  created_by uuid        not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table public.class_members (
  id       uuid        primary key default gen_random_uuid(),
  class_id uuid        not null references public.classes(id) on delete cascade,
  user_id  uuid        not null references public.profiles(id) on delete cascade,
  added_at timestamptz not null default now(),
  unique (class_id, user_id)
);

alter table public.exams
  add column class_id uuid references public.classes(id) on delete set null;

create index on public.classes (created_by);
create index on public.class_members (class_id);
create index on public.class_members (user_id);
create index on public.exams (class_id);

alter table public.classes       enable row level security;
alter table public.class_members enable row level security;

create policy "classes: admin all"
  on public.classes for all
  using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'));

create policy "classes: member read"
  on public.classes for select
  using (
    exists (
      select 1 from public.class_members cm
      where cm.class_id = id and cm.user_id = auth.uid()
    )
  );

create policy "class_members: admin all"
  on public.class_members for all
  using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'));

create policy "class_members: member read own"
  on public.class_members for select
  using (user_id = auth.uid());

-- ── Phase 8.3 — Question Pool Size ───────────────────────────
alter table public.exams
  add column question_pool_size integer check (question_pool_size > 0);

-- ── Phase 8.4 — Result Release Mode ───────────────────────────
alter table public.exams
  add column result_release_mode text not null default 'immediate'
    check (result_release_mode in ('immediate', 'scheduled')),
  add column result_released_at timestamptz;
-- Phase 8.5 — Multi-tenancy / Organisations
-- Run in: Supabase Dashboard → SQL Editor

-- ── 1. organisations table ────────────────────────────────────
create table public.organisations (
  id        uuid        primary key default gen_random_uuid(),
  name      text        not null,
  join_code text        not null unique,
  created_at timestamptz not null default now()
);

alter table public.organisations enable row level security;

-- ── 2. Add org_id to profiles ─────────────────────────────────
alter table public.profiles
  add column org_id uuid references public.organisations(id) on delete set null;

create index on public.profiles (org_id);

-- ── 3. Create a default org for existing data ─────────────────
insert into public.organisations (id, name, join_code)
values ('00000000-0000-0000-0000-000000000001', 'Default Organisation', 'DEFAULT1');

update public.profiles
set org_id = '00000000-0000-0000-0000-000000000001'
where org_id is null;

-- ── 4. Add org_id to exams & classes ─────────────────────────
alter table public.exams
  add column org_id uuid references public.organisations(id) on delete cascade;

update public.exams e
set org_id = (select org_id from public.profiles p where p.id = e.teacher_id);

alter table public.exams alter column org_id set not null;
create index on public.exams (org_id);

alter table public.classes
  add column org_id uuid references public.organisations(id) on delete cascade;

update public.classes c
set org_id = (select org_id from public.profiles p where p.id = c.created_by);

alter table public.classes alter column org_id set not null;
create index on public.classes (org_id);

-- ── 5. Helper: get current user's org_id ──────────────────────
create or replace function public.my_org_id()
returns uuid language sql stable security definer as $$
  select org_id from public.profiles where id = auth.uid()
$$;

-- ── 6. Trigger: auto-set org_id on exams & classes inserts ────
create or replace function public.set_org_id_from_user()
returns trigger language plpgsql security definer as $$
begin
  new.org_id := public.my_org_id();
  return new;
end;
$$;

create trigger exams_set_org_id
  before insert on public.exams
  for each row execute function public.set_org_id_from_user();

create trigger classes_set_org_id
  before insert on public.classes
  for each row execute function public.set_org_id_from_user();

-- ── 7. handle_new_user: wire org_id from metadata ─────────────
-- Admin signup → creates a new org automatically.
-- Student signup → looks up org by join_code from metadata.
-- Teacher invite → org_id passed directly in metadata.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  v_org_id  uuid;
  v_role    user_role;
  v_code    text;
begin
  v_role := coalesce(
    (new.raw_user_meta_data->>'role')::user_role,
    'student'
  );

  if v_role = 'admin' then
    -- Admin: create a new org named after their email domain
    insert into public.organisations (name, join_code)
    values (
      coalesce(
        new.raw_user_meta_data->>'org_name',
        split_part(new.email, '@', 2)
      ),
      upper(substring(gen_random_uuid()::text, 1, 8))
    )
    returning id into v_org_id;

  elsif new.raw_user_meta_data->>'org_id' is not null then
    -- Invited teacher/student: org_id passed directly
    v_org_id := (new.raw_user_meta_data->>'org_id')::uuid;

  elsif new.raw_user_meta_data->>'join_code' is not null then
    -- Self-signup student: look up org by join_code
    v_code := upper(trim(new.raw_user_meta_data->>'join_code'));
    select id into v_org_id from public.organisations where join_code = v_code;

  end if;

  insert into public.profiles (id, name, email, role, org_id)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'name', split_part(new.email, '@', 1)),
    new.email,
    v_role,
    v_org_id
  );
  return new;
end;
$$;

-- ── 8. RLS: organisations ─────────────────────────────────────
create policy "orgs: read own"
  on public.organisations for select
  using (id = public.my_org_id());

create policy "orgs: admin update own"
  on public.organisations for update
  using (id = public.my_org_id())
  with check (id = public.my_org_id());

-- ── 9. RLS: update profiles policies ─────────────────────────
-- Drop the broad "read all" and replace with same-org read.
drop policy if exists "profiles: read all" on public.profiles;

create policy "profiles: read same org"
  on public.profiles for select
  using (org_id = public.my_org_id() or id = auth.uid());

-- Admin update any: restrict to same org
drop policy if exists "profiles: admin update any" on public.profiles;

create policy "profiles: admin update same org"
  on public.profiles for update
  using (
    org_id = public.my_org_id()
    and exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'admin'
    )
  );

-- ── 10. RLS: update exams policies ───────────────────────────
drop policy if exists "exams: read published or own" on public.exams;

create policy "exams: read published or own"
  on public.exams for select
  using (
    (status = 'published' and org_id = public.my_org_id())
    or teacher_id = auth.uid()
    or (
      org_id = public.my_org_id()
      and exists (
        select 1 from public.profiles p
        where p.id = auth.uid() and p.role = 'admin'
      )
    )
  );

drop policy if exists "exams: teacher insert" on public.exams;

create policy "exams: teacher insert"
  on public.exams for insert
  with check (teacher_id = auth.uid());
-- org_id is auto-set by trigger; no explicit check needed here

-- ── 11. RLS: update classes policies ─────────────────────────
drop policy if exists "classes: admin all" on public.classes;

create policy "classes: admin all"
  on public.classes for all
  using (
    org_id = public.my_org_id()
    and exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'admin'
    )
  );

drop policy if exists "classes: member read" on public.classes;

create policy "classes: member read"
  on public.classes for select
  using (
    org_id = public.my_org_id()
    and exists (
      select 1 from public.class_members cm
      where cm.class_id = id and cm.user_id = auth.uid()
    )
  );

-- ── 12. RLS: update attempts & answers policies ─────────────
drop policy if exists "attempts: student read own or teacher read" on public.exam_attempts;

create policy "attempts: student read own or teacher read"
  on public.exam_attempts for select
  using (
    student_id = auth.uid()
    or exists (
      select 1 from public.exams e
      where e.id = exam_id and e.teacher_id = auth.uid()
    )
    or exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'admin'
      and exists (
        select 1 from public.exams e
        where e.id = exam_id and e.org_id = public.my_org_id()
      )
    )
  );

drop policy if exists "answers: read" on public.attempt_answers;

create policy "answers: read"
  on public.attempt_answers for select
  using (
    exists (
      select 1 from public.exam_attempts a
      where a.id = attempt_id
        and (
          a.student_id = auth.uid()
          or exists (
            select 1 from public.exams e
            where e.id = a.exam_id and e.teacher_id = auth.uid()
          )
          or exists (
            select 1 from public.profiles p
            where p.id = auth.uid() and p.role = 'admin'
            and exists (
              select 1 from public.exams e
              where e.id = a.exam_id and e.org_id = public.my_org_id()
            )
          )
        )
    )
  );

-- ============================================================
-- Phase 9 — Super Admin Role
-- ============================================================

-- ── 1. Add super_admin to the enum ──────────────────────────
alter type user_role add value 'super_admin';

-- ── 2. Helper: check if current user is super_admin ─────────
-- SECURITY DEFINER bypasses RLS — avoids infinite recursion
-- when profiles policies need to check the caller's role.
create or replace function public.is_super_admin()
returns boolean language sql stable security definer as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'super_admin'
  )
$$;

-- ── 3. Update handle_new_user: skip org creation for super_admin ──
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  v_org_id  uuid;
  v_role    user_role;
  v_code    text;
begin
  v_role := coalesce(
    (new.raw_user_meta_data->>'role')::user_role,
    'student'
  );

  if v_role = 'super_admin' then
    v_org_id := null;

  elsif v_role = 'admin' then
    insert into public.organisations (name, join_code)
    values (
      coalesce(
        new.raw_user_meta_data->>'org_name',
        split_part(new.email, '@', 2)
      ),
      upper(substring(gen_random_uuid()::text, 1, 8))
    )
    returning id into v_org_id;

  elsif new.raw_user_meta_data->>'org_id' is not null then
    v_org_id := (new.raw_user_meta_data->>'org_id')::uuid;

  elsif new.raw_user_meta_data->>'join_code' is not null then
    v_code := upper(trim(new.raw_user_meta_data->>'join_code'));
    select id into v_org_id from public.organisations where join_code = v_code;

  end if;

  insert into public.profiles (id, name, email, role, org_id)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'name', split_part(new.email, '@', 1)),
    new.email,
    v_role,
    v_org_id
  );
  return new;
end;
$$;

-- ── 4. RLS: super_admin cross-org read access ───────────────

-- organisations: super_admin can read all orgs
create policy "orgs: super_admin read all"
  on public.organisations for select
  using (public.is_super_admin());

-- organisations: super_admin can insert new orgs
create policy "orgs: super_admin insert"
  on public.organisations for insert
  with check (public.is_super_admin());

-- profiles: super_admin can read all profiles
drop policy if exists "profiles: read same org" on public.profiles;

create policy "profiles: read same org or super_admin"
  on public.profiles for select
  using (
    org_id = public.my_org_id()
    or id = auth.uid()
    or public.is_super_admin()
  );

-- exams: super_admin can read all exams
drop policy if exists "exams: read published or own" on public.exams;

create policy "exams: read published or own or super_admin"
  on public.exams for select
  using (
    (status = 'published' and org_id = public.my_org_id())
    or teacher_id = auth.uid()
    or (
      org_id = public.my_org_id()
      and exists (
        select 1 from public.profiles p
        where p.id = auth.uid() and p.role = 'admin'
      )
    )
    or public.is_super_admin()
  );

-- exam_attempts: super_admin can read all attempts
drop policy if exists "attempts: student read own or teacher read" on public.exam_attempts;

create policy "attempts: student read own or teacher read or super_admin"
  on public.exam_attempts for select
  using (
    student_id = auth.uid()
    or exists (
      select 1 from public.exams e
      where e.id = exam_id and e.teacher_id = auth.uid()
    )
    or exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'admin'
      and exists (
        select 1 from public.exams e
        where e.id = exam_id and e.org_id = public.my_org_id()
      )
    )
    or public.is_super_admin()
  );

-- ── 5. cleanup_orphan_orgs RPC ──────────────────────────────
create or replace function public.cleanup_orphan_orgs()
returns void language sql security definer as $$
  delete from public.organisations
  where id not in (
    select distinct org_id from public.profiles where org_id is not null
  );
$$;

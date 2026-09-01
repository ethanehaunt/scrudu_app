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

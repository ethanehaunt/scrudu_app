-- ============================================================
-- Scrúdú — Seed Data for Testing
-- Run AFTER scrudu_supabase.sql on a fresh Supabase project.
-- Creates: 1 org, 4 users (admin/teacher/2 students),
--          2 classes, 3 exams (published/draft/closed),
--          questions with options, and 2 student attempts.
--
-- All passwords: Test@1234
-- ============================================================

-- ── 0. Disable the signup trigger so we control everything ──
alter table auth.users disable trigger on_auth_user_created;

-- ── 1. Organisation ─────────────────────────────────────────
insert into public.organisations (id, name, join_code) values
  ('11111111-1111-1111-1111-111111111111', 'Scrúdú Demo School', 'SCRUDU01');

-- ── 2. Auth users (password = Test@1234 for all) ────────────
insert into auth.users (
  id, instance_id, aud, role, email, encrypted_password,
  email_confirmed_at, created_at, updated_at,
  raw_app_meta_data, raw_user_meta_data, is_sso_user
) values
  -- Admin
  (
    'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
    '00000000-0000-0000-0000-000000000000',
    'authenticated', 'authenticated',
    'admin@scrudu.test',
    crypt('Test@1234', gen_salt('bf')),
    now(), now(), now(),
    '{"provider":"email","providers":["email"]}',
    '{"name":"Demo Admin","role":"admin"}',
    false
  ),
  -- Teacher
  (
    'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
    '00000000-0000-0000-0000-000000000000',
    'authenticated', 'authenticated',
    'teacher@scrudu.test',
    crypt('Test@1234', gen_salt('bf')),
    now(), now(), now(),
    '{"provider":"email","providers":["email"]}',
    '{"name":"Ms. Sarah Chen","role":"teacher"}',
    false
  ),
  -- Student 1
  (
    'cccccccc-cccc-cccc-cccc-cccccccccccc',
    '00000000-0000-0000-0000-000000000000',
    'authenticated', 'authenticated',
    'student1@scrudu.test',
    crypt('Test@1234', gen_salt('bf')),
    now(), now(), now(),
    '{"provider":"email","providers":["email"]}',
    '{"name":"Rahul Sharma","role":"student"}',
    false
  ),
  -- Student 2
  (
    'dddddddd-dddd-dddd-dddd-dddddddddddd',
    '00000000-0000-0000-0000-000000000000',
    'authenticated', 'authenticated',
    'student2@scrudu.test',
    crypt('Test@1234', gen_salt('bf')),
    now(), now(), now(),
    '{"provider":"email","providers":["email"]}',
    '{"name":"Priya Patel","role":"student"}',
    false
  );

-- ── 3. Auth identities (required for email/password login) ──
insert into auth.identities (
  id, user_id, identity_data, provider, provider_id,
  last_sign_in_at, created_at, updated_at
) values
  (
    gen_random_uuid(),
    'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
    '{"sub":"aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa","email":"admin@scrudu.test","email_verified":true}',
    'email', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
    now(), now(), now()
  ),
  (
    gen_random_uuid(),
    'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
    '{"sub":"bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb","email":"teacher@scrudu.test","email_verified":true}',
    'email', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
    now(), now(), now()
  ),
  (
    gen_random_uuid(),
    'cccccccc-cccc-cccc-cccc-cccccccccccc',
    '{"sub":"cccccccc-cccc-cccc-cccc-cccccccccccc","email":"student1@scrudu.test","email_verified":true}',
    'email', 'cccccccc-cccc-cccc-cccc-cccccccccccc',
    now(), now(), now()
  ),
  (
    gen_random_uuid(),
    'dddddddd-dddd-dddd-dddd-dddddddddddd',
    '{"sub":"dddddddd-dddd-dddd-dddd-dddddddddddd","email":"student2@scrudu.test","email_verified":true}',
    'email', 'dddddddd-dddd-dddd-dddd-dddddddddddd',
    now(), now(), now()
  );

-- ── 4. Profiles ─────────────────────────────────────────────
insert into public.profiles (id, name, email, role, org_id) values
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Demo Admin',     'admin@scrudu.test',    'admin',   '11111111-1111-1111-1111-111111111111'),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'Ms. Sarah Chen', 'teacher@scrudu.test',  'teacher', '11111111-1111-1111-1111-111111111111'),
  ('cccccccc-cccc-cccc-cccc-cccccccccccc', 'Rahul Sharma',   'student1@scrudu.test', 'student', '11111111-1111-1111-1111-111111111111'),
  ('dddddddd-dddd-dddd-dddd-dddddddddddd', 'Priya Patel',    'student2@scrudu.test', 'student', '11111111-1111-1111-1111-111111111111');

-- ── 5. Re-enable the signup trigger ─────────────────────────
alter table auth.users enable trigger on_auth_user_created;

-- ── 6. Classes ──────────────────────────────────────────────
insert into public.classes (id, name, created_by, org_id) values
  ('22222222-2222-2222-2222-222222222222', 'Class 10-A', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '11111111-1111-1111-1111-111111111111'),
  ('33333333-3333-3333-3333-333333333333', 'Class 12-B', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '11111111-1111-1111-1111-111111111111');

-- Class members: teacher + both students in Class 10-A; student2 in Class 12-B
insert into public.class_members (class_id, user_id) values
  ('22222222-2222-2222-2222-222222222222', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb'),
  ('22222222-2222-2222-2222-222222222222', 'cccccccc-cccc-cccc-cccc-cccccccccccc'),
  ('22222222-2222-2222-2222-222222222222', 'dddddddd-dddd-dddd-dddd-dddddddddddd'),
  ('33333333-3333-3333-3333-333333333333', 'dddddddd-dddd-dddd-dddd-dddddddddddd');

-- ── 7. Exams ────────────────────────────────────────────────

-- Exam 1: Published — Mathematics Mid-Term (5 questions, 10 marks each)
insert into public.exams (
  id, teacher_id, title, description, status,
  total_marks, duration_minutes, question_count,
  shuffle_questions, pass_threshold,
  class_id, org_id, published_at,
  result_release_mode
) values (
  '44444444-4444-4444-4444-444444444444',
  'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
  'Mathematics Mid-Term',
  'Covers algebra, geometry and arithmetic. 5 MCQs, 10 marks each. 30 minutes.',
  'published', 50, 30, 5,
  true, 60,
  '22222222-2222-2222-2222-222222222222',
  '11111111-1111-1111-1111-111111111111',
  now(),
  'immediate'
);

-- Exam 2: Draft — Science Quiz (3 questions, 5 marks each)
insert into public.exams (
  id, teacher_id, title, description, status,
  total_marks, duration_minutes, question_count,
  pass_threshold, class_id, org_id,
  result_release_mode
) values (
  '55555555-5555-5555-5555-555555555555',
  'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
  'Science Quiz — Chapter 4',
  'Quick quiz on photosynthesis and cell biology. Still being prepared.',
  'draft', 15, 15, 3,
  70, '22222222-2222-2222-2222-222222222222',
  '11111111-1111-1111-1111-111111111111',
  'immediate'
);

-- Exam 3: Closed — English Basics (4 questions, 5 marks each)
insert into public.exams (
  id, teacher_id, title, description, status,
  total_marks, duration_minutes, question_count,
  pass_threshold, org_id, published_at,
  result_release_mode
) values (
  '66666666-6666-6666-6666-666666666666',
  'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
  'English Basics — Grammar Test',
  'Parts of speech, tenses, and articles. This exam is now closed.',
  'closed', 20, 20, 4,
  50, '11111111-1111-1111-1111-111111111111',
  now() - interval '7 days',
  'immediate'
);

-- ── 8. Questions + Options ──────────────────────────────────

-- ── Exam 1: Mathematics Mid-Term ────────────────────────────

-- Q1
insert into public.questions (id, exam_id, text, marks, order_index) values
  ('a1000001-0000-0000-0000-000000000001', '44444444-4444-4444-4444-444444444444', 'What is the value of x in: 2x + 6 = 14?', 10, 0);
insert into public.question_options (id, question_id, text, order_index, is_correct) values
  ('b1000001-0000-0000-0000-000000000001', 'a1000001-0000-0000-0000-000000000001', '2',   0, false),
  ('b1000001-0000-0000-0000-000000000002', 'a1000001-0000-0000-0000-000000000001', '4',   1, true),
  ('b1000001-0000-0000-0000-000000000003', 'a1000001-0000-0000-0000-000000000001', '6',   2, false),
  ('b1000001-0000-0000-0000-000000000004', 'a1000001-0000-0000-0000-000000000001', '8',   3, false);

-- Q2
insert into public.questions (id, exam_id, text, marks, order_index) values
  ('a1000002-0000-0000-0000-000000000001', '44444444-4444-4444-4444-444444444444', 'The area of a rectangle with length 8 cm and width 5 cm is:', 10, 1);
insert into public.question_options (id, question_id, text, order_index, is_correct) values
  ('b1000002-0000-0000-0000-000000000001', 'a1000002-0000-0000-0000-000000000001', '13 cm²', 0, false),
  ('b1000002-0000-0000-0000-000000000002', 'a1000002-0000-0000-0000-000000000001', '26 cm²', 1, false),
  ('b1000002-0000-0000-0000-000000000003', 'a1000002-0000-0000-0000-000000000001', '40 cm²', 2, true),
  ('b1000002-0000-0000-0000-000000000004', 'a1000002-0000-0000-0000-000000000001', '80 cm²', 3, false);

-- Q3
insert into public.questions (id, exam_id, text, marks, order_index) values
  ('a1000003-0000-0000-0000-000000000001', '44444444-4444-4444-4444-444444444444', 'What is 15% of 200?', 10, 2);
insert into public.question_options (id, question_id, text, order_index, is_correct) values
  ('b1000003-0000-0000-0000-000000000001', 'a1000003-0000-0000-0000-000000000001', '15', 0, false),
  ('b1000003-0000-0000-0000-000000000002', 'a1000003-0000-0000-0000-000000000001', '20', 1, false),
  ('b1000003-0000-0000-0000-000000000003', 'a1000003-0000-0000-0000-000000000001', '30', 2, true),
  ('b1000003-0000-0000-0000-000000000004', 'a1000003-0000-0000-0000-000000000001', '45', 3, false);

-- Q4
insert into public.questions (id, exam_id, text, marks, order_index) values
  ('a1000004-0000-0000-0000-000000000001', '44444444-4444-4444-4444-444444444444', 'Which of the following is a prime number?', 10, 3);
insert into public.question_options (id, question_id, text, order_index, is_correct) values
  ('b1000004-0000-0000-0000-000000000001', 'a1000004-0000-0000-0000-000000000001', '9',  0, false),
  ('b1000004-0000-0000-0000-000000000002', 'a1000004-0000-0000-0000-000000000001', '15', 1, false),
  ('b1000004-0000-0000-0000-000000000003', 'a1000004-0000-0000-0000-000000000001', '21', 2, false),
  ('b1000004-0000-0000-0000-000000000004', 'a1000004-0000-0000-0000-000000000001', '23', 3, true);

-- Q5
insert into public.questions (id, exam_id, text, marks, order_index) values
  ('a1000005-0000-0000-0000-000000000001', '44444444-4444-4444-4444-444444444444', 'If a triangle has angles 60° and 70°, what is the third angle?', 10, 4);
insert into public.question_options (id, question_id, text, order_index, is_correct) values
  ('b1000005-0000-0000-0000-000000000001', 'a1000005-0000-0000-0000-000000000001', '40°', 0, false),
  ('b1000005-0000-0000-0000-000000000002', 'a1000005-0000-0000-0000-000000000001', '50°', 1, true),
  ('b1000005-0000-0000-0000-000000000003', 'a1000005-0000-0000-0000-000000000001', '60°', 2, false),
  ('b1000005-0000-0000-0000-000000000004', 'a1000005-0000-0000-0000-000000000001', '80°', 3, false);

-- ── Exam 2: Science Quiz (Draft) ────────────────────────────

-- Q1
insert into public.questions (id, exam_id, text, marks, order_index) values
  ('a2000001-0000-0000-0000-000000000001', '55555555-5555-5555-5555-555555555555', 'What is the powerhouse of the cell?', 5, 0);
insert into public.question_options (id, question_id, text, order_index, is_correct) values
  ('b2000001-0000-0000-0000-000000000001', 'a2000001-0000-0000-0000-000000000001', 'Nucleus',       0, false),
  ('b2000001-0000-0000-0000-000000000002', 'a2000001-0000-0000-0000-000000000001', 'Mitochondria',  1, true),
  ('b2000001-0000-0000-0000-000000000003', 'a2000001-0000-0000-0000-000000000001', 'Ribosome',      2, false),
  ('b2000001-0000-0000-0000-000000000004', 'a2000001-0000-0000-0000-000000000001', 'Golgi body',    3, false);

-- Q2
insert into public.questions (id, exam_id, text, marks, order_index) values
  ('a2000002-0000-0000-0000-000000000001', '55555555-5555-5555-5555-555555555555', 'Which gas do plants absorb during photosynthesis?', 5, 1);
insert into public.question_options (id, question_id, text, order_index, is_correct) values
  ('b2000002-0000-0000-0000-000000000001', 'a2000002-0000-0000-0000-000000000001', 'Oxygen',         0, false),
  ('b2000002-0000-0000-0000-000000000002', 'a2000002-0000-0000-0000-000000000001', 'Nitrogen',       1, false),
  ('b2000002-0000-0000-0000-000000000003', 'a2000002-0000-0000-0000-000000000001', 'Carbon dioxide', 2, true),
  ('b2000002-0000-0000-0000-000000000004', 'a2000002-0000-0000-0000-000000000001', 'Hydrogen',       3, false);

-- Q3
insert into public.questions (id, exam_id, text, marks, order_index) values
  ('a2000003-0000-0000-0000-000000000001', '55555555-5555-5555-5555-555555555555', 'What pigment gives leaves their green color?', 5, 2);
insert into public.question_options (id, question_id, text, order_index, is_correct) values
  ('b2000003-0000-0000-0000-000000000001', 'a2000003-0000-0000-0000-000000000001', 'Melanin',       0, false),
  ('b2000003-0000-0000-0000-000000000002', 'a2000003-0000-0000-0000-000000000001', 'Chlorophyll',   1, true),
  ('b2000003-0000-0000-0000-000000000003', 'a2000003-0000-0000-0000-000000000001', 'Carotene',      2, false),
  ('b2000003-0000-0000-0000-000000000004', 'a2000003-0000-0000-0000-000000000001', 'Hemoglobin',    3, false);

-- ── Exam 3: English Basics (Closed) ─────────────────────────

-- Q1
insert into public.questions (id, exam_id, text, marks, order_index) values
  ('a3000001-0000-0000-0000-000000000001', '66666666-6666-6666-6666-666666666666', 'Which of the following is a noun?', 5, 0);
insert into public.question_options (id, question_id, text, order_index, is_correct) values
  ('b3000001-0000-0000-0000-000000000001', 'a3000001-0000-0000-0000-000000000001', 'Quickly',    0, false),
  ('b3000001-0000-0000-0000-000000000002', 'a3000001-0000-0000-0000-000000000001', 'Beautiful',  1, false),
  ('b3000001-0000-0000-0000-000000000003', 'a3000001-0000-0000-0000-000000000001', 'Happiness',  2, true),
  ('b3000001-0000-0000-0000-000000000004', 'a3000001-0000-0000-0000-000000000001', 'Run',        3, false);

-- Q2
insert into public.questions (id, exam_id, text, marks, order_index) values
  ('a3000002-0000-0000-0000-000000000001', '66666666-6666-6666-6666-666666666666', 'Choose the correct past tense: She ___ to school yesterday.', 5, 1);
insert into public.question_options (id, question_id, text, order_index, is_correct) values
  ('b3000002-0000-0000-0000-000000000001', 'a3000002-0000-0000-0000-000000000001', 'go',     0, false),
  ('b3000002-0000-0000-0000-000000000002', 'a3000002-0000-0000-0000-000000000001', 'goes',   1, false),
  ('b3000002-0000-0000-0000-000000000003', 'a3000002-0000-0000-0000-000000000001', 'went',   2, true),
  ('b3000002-0000-0000-0000-000000000004', 'a3000002-0000-0000-0000-000000000001', 'going',  3, false);

-- Q3
insert into public.questions (id, exam_id, text, marks, order_index) values
  ('a3000003-0000-0000-0000-000000000001', '66666666-6666-6666-6666-666666666666', 'Which article should be used: ___ apple a day keeps the doctor away.', 5, 2);
insert into public.question_options (id, question_id, text, order_index, is_correct) values
  ('b3000003-0000-0000-0000-000000000001', 'a3000003-0000-0000-0000-000000000001', 'A',    0, false),
  ('b3000003-0000-0000-0000-000000000002', 'a3000003-0000-0000-0000-000000000001', 'An',   1, true),
  ('b3000003-0000-0000-0000-000000000003', 'a3000003-0000-0000-0000-000000000001', 'The',  2, false),
  ('b3000003-0000-0000-0000-000000000004', 'a3000003-0000-0000-0000-000000000001', 'No article needed', 3, false);

-- Q4
insert into public.questions (id, exam_id, text, marks, order_index) values
  ('a3000004-0000-0000-0000-000000000001', '66666666-6666-6666-6666-666666666666', 'Identify the adjective: "The tall man walked slowly."', 5, 3);
insert into public.question_options (id, question_id, text, order_index, is_correct) values
  ('b3000004-0000-0000-0000-000000000001', 'a3000004-0000-0000-0000-000000000001', 'man',     0, false),
  ('b3000004-0000-0000-0000-000000000002', 'a3000004-0000-0000-0000-000000000001', 'tall',    1, true),
  ('b3000004-0000-0000-0000-000000000003', 'a3000004-0000-0000-0000-000000000001', 'walked',  2, false),
  ('b3000004-0000-0000-0000-000000000004', 'a3000004-0000-0000-0000-000000000001', 'slowly',  3, false);

-- ── 9. Exam Attempts ────────────────────────────────────────

-- Rahul Sharma: scored 40/50 (80%) on Math Mid-Term — passed
insert into public.exam_attempts (
  id, exam_id, student_id, score, total_marks, percentage, status, submitted_at
) values (
  '77777777-7777-7777-7777-777777777777',
  '44444444-4444-4444-4444-444444444444',
  'cccccccc-cccc-cccc-cccc-cccccccccccc',
  40, 50, 80.00, 'graded', now() - interval '2 days'
);

-- Priya Patel: scored 30/50 (60%) on Math Mid-Term — failed
insert into public.exam_attempts (
  id, exam_id, student_id, score, total_marks, percentage, status, submitted_at
) values (
  '88888888-8888-8888-8888-888888888888',
  '44444444-4444-4444-4444-444444444444',
  'dddddddd-dddd-dddd-dddd-dddddddddddd',
  30, 50, 60.00, 'graded', now() - interval '1 day'
);

-- Rahul: scored 15/20 (75%) on English Basics (closed exam)
insert into public.exam_attempts (
  id, exam_id, student_id, score, total_marks, percentage, status, submitted_at
) values (
  '99999999-9999-9999-9999-999999999999',
  '66666666-6666-6666-6666-666666666666',
  'cccccccc-cccc-cccc-cccc-cccccccccccc',
  15, 20, 75.00, 'graded', now() - interval '5 days'
);

-- ── 10. Attempt Answers ─────────────────────────────────────

-- Rahul's Math attempt: Q1 correct, Q2 correct, Q3 correct, Q4 correct, Q5 wrong
insert into public.attempt_answers (attempt_id, question_id, selected_option_id, is_correct, marks_obtained) values
  ('77777777-7777-7777-7777-777777777777', 'a1000001-0000-0000-0000-000000000001', 'b1000001-0000-0000-0000-000000000002', true,  10),
  ('77777777-7777-7777-7777-777777777777', 'a1000002-0000-0000-0000-000000000001', 'b1000002-0000-0000-0000-000000000003', true,  10),
  ('77777777-7777-7777-7777-777777777777', 'a1000003-0000-0000-0000-000000000001', 'b1000003-0000-0000-0000-000000000003', true,  10),
  ('77777777-7777-7777-7777-777777777777', 'a1000004-0000-0000-0000-000000000001', 'b1000004-0000-0000-0000-000000000004', true,  10),
  ('77777777-7777-7777-7777-777777777777', 'a1000005-0000-0000-0000-000000000001', 'b1000005-0000-0000-0000-000000000001', false, 0);

-- Priya's Math attempt: Q1 correct, Q2 wrong, Q3 correct, Q4 wrong, Q5 correct
insert into public.attempt_answers (attempt_id, question_id, selected_option_id, is_correct, marks_obtained) values
  ('88888888-8888-8888-8888-888888888888', 'a1000001-0000-0000-0000-000000000001', 'b1000001-0000-0000-0000-000000000002', true,  10),
  ('88888888-8888-8888-8888-888888888888', 'a1000002-0000-0000-0000-000000000001', 'b1000002-0000-0000-0000-000000000001', false, 0),
  ('88888888-8888-8888-8888-888888888888', 'a1000003-0000-0000-0000-000000000001', 'b1000003-0000-0000-0000-000000000003', true,  10),
  ('88888888-8888-8888-8888-888888888888', 'a1000004-0000-0000-0000-000000000001', 'b1000004-0000-0000-0000-000000000001', false, 0),
  ('88888888-8888-8888-8888-888888888888', 'a1000005-0000-0000-0000-000000000001', 'b1000005-0000-0000-0000-000000000002', true,  10);

-- Rahul's English attempt: Q1 correct, Q2 correct, Q3 correct, Q4 wrong
insert into public.attempt_answers (attempt_id, question_id, selected_option_id, is_correct, marks_obtained) values
  ('99999999-9999-9999-9999-999999999999', 'a3000001-0000-0000-0000-000000000001', 'b3000001-0000-0000-0000-000000000003', true,  5),
  ('99999999-9999-9999-9999-999999999999', 'a3000002-0000-0000-0000-000000000001', 'b3000002-0000-0000-0000-000000000003', true,  5),
  ('99999999-9999-9999-9999-999999999999', 'a3000003-0000-0000-0000-000000000001', 'b3000003-0000-0000-0000-000000000002', true,  5),
  ('99999999-9999-9999-9999-999999999999', 'a3000004-0000-0000-0000-000000000001', 'b3000004-0000-0000-0000-000000000004', false, 0);

-- ============================================================
-- Done! You now have:
--   1 org     : Scrúdú Demo School (join code: SCRUDU01)
--   1 admin   : admin@scrudu.test     / Test@1234
--   1 teacher : teacher@scrudu.test   / Test@1234
--   2 students: student1@scrudu.test  / Test@1234
--               student2@scrudu.test  / Test@1234
--   2 classes : Class 10-A, Class 12-B
--   3 exams   : 1 published, 1 draft, 1 closed
--   3 attempts: 2 on math (Rahul 80%, Priya 60%), 1 on English (Rahul 75%)
-- ============================================================

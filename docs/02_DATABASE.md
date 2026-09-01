# Scrúdú — Database Design

## Auth
Supabase `auth.users` handles authentication. Application data lives in `profiles`.

---

## Tables

### profiles
| Column | Type | Notes |
|---|---|---|
| id | UUID PK | references auth.users.id |
| name | text | |
| email | text | unique |
| role | text | `student`, `teacher`, `admin` *(V2)* |
| avatar_url | text | nullable |
| must_change_password | boolean | *(V2)* teacher first-login flag |
| created_at | timestamp | |
| updated_at | timestamp | |

Auto-created via trigger on `auth.users` insert.

---

### exams
| Column | Type | Notes |
|---|---|---|
| id | UUID PK | |
| teacher_id | UUID FK | → profiles.id |
| title | text | |
| description | text | nullable |
| duration_minutes | integer | nullable |
| status | text | `draft`, `published`, `closed` |
| total_marks | integer | |
| teacher_name | text | denormalized from profiles join |
| created_at | timestamp | |
| updated_at | timestamp | |
| published_at | timestamp | nullable |

---

### questions
| Column | Type | Notes |
|---|---|---|
| id | UUID PK | |
| exam_id | UUID FK | → exams.id (cascade delete) |
| question_text | text | |
| question_type | text | `mcq` in V1; future: `true_false`, `short_answer` |
| marks | integer | |
| order_index | integer | |
| created_at | timestamp | |

---

### question_options
| Column | Type | Notes |
|---|---|---|
| id | UUID PK | |
| question_id | UUID FK | → questions.id (cascade delete) |
| option_text | text | |
| order_index | integer | |
| is_correct | boolean | |

Separate table (not columns A/B/C/D) — allows variable option counts and future question types.

---

### exam_attempts
| Column | Type | Notes |
|---|---|---|
| id | UUID PK | |
| exam_id | UUID FK | → exams.id |
| student_id | UUID FK | → profiles.id |
| started_at | timestamp | |
| submitted_at | timestamp | nullable |
| status | text | `in_progress`, `submitted` |
| score | integer | nullable |
| total_marks | integer | nullable |
| percentage | decimal | nullable |

---

### attempt_answers
| Column | Type | Notes |
|---|---|---|
| id | UUID PK | |
| attempt_id | UUID FK | → exam_attempts.id (cascade delete) |
| question_id | UUID FK | → questions.id |
| selected_option_id | UUID | nullable → question_options.id (SET NULL) |
| is_correct | boolean | nullable |
| marks_obtained | integer | nullable |
| answered_at | timestamp | nullable |

Results are stored at submission time — editing an exam later does not change historical results.

---

## Indexes
- `exams(teacher_id)`
- `questions(exam_id)`
- `question_options(question_id)`
- `exam_attempts(exam_id)`
- `exam_attempts(student_id)`
- `attempt_answers(attempt_id)`

---

## RLS Summary

| Role | Can Do |
|---|---|
| Student | Read published exams + questions + options; create/read/update own attempts; create/read own answers |
| Teacher | CRUD own exams + questions + options; read attempts + answers for own exams |
| Admin *(V2)* | Full read access; manage profiles and classes |

---

## Planned V2 Tables
`classes`, `class_members`, `question_bank`, `certificates`, `notifications`

Not created until needed.

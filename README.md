# Scrúdú — Online Examination Platform

A mobile-first MCQ examination platform built with Flutter and Supabase. Teachers create exams, students take them with auto-grading, admins manage the organisation — all in one app with role-based routing.

## Tech Stack

| Layer             | Tech                                        |
|-------------------|---------------------------------------------|
| Frontend          | Flutter 3.11+, Material 3, Dark Mode        |
| State             | Riverpod 2.4                                |
| Navigation        | GoRouter 12                                 |
| Backend           | Supabase (PostgreSQL, Auth, RLS, Realtime)  |
| Multi-tenancy     | `organisations` table, `org_id` FK, `my_org_id()` |
| Design system     | Centralized tokens — `context.colors.*`, `context.ts.*` |

## Project Structure

```
lib/
├── app/                    # App config & GoRouter routes
├── core/
│   ├── theme/             # Design tokens: colors, typography, spacing, shadows
│   │   ├── colors.dart    # All color constants (light + dark)
│   │   ├── tokens.dart    # context.colors / context.ts / context.shadows
│   │   ├── text_styles.dart
│   │   ├── spacing.dart, radius.dart, shadows.dart, durations.dart
│   │   └── app_theme.dart # Material ThemeData builder
│   ├── extensions/        # BuildContext helpers
│   ├── services/          # SupabaseService (all CRUD)
│   └── providers/         # Riverpod providers
├── features/
│   ├── auth/              # Login, signup, OTP, splash
│   ├── admin/             # Dashboard, teachers, students, classes, org
│   ├── dashboard/         # Student & teacher home screens
│   ├── exam/              # Create, edit, list, detail (student + teacher)
│   ├── attempt/           # Exam taking, submission, results, review
│   ├── results/           # Result lists, progress charts
│   └── user/              # Profiles, change password
├── shared/
│   ├── models/            # Data models (ExamModel, ProfileModel, etc.)
│   └── widgets/           # Reusable: AppCard, AppButton, StatusBadge, etc.
supabase/
├── migrations/
│   └── scrudu_supabase.sql   # Full schema (run first on fresh DB)
└── seed/
    └── seed_data.sql          # Dummy data for testing (run second)
```

---

## Setup — New Developer

### 1. Prerequisites

- Flutter SDK 3.11.5+
- A [Supabase](https://supabase.com) project (free tier works)

### 2. Clone & install

```bash
git clone <repository-url>
cd scrudu
flutter pub get
```

### 3. Configure Supabase

Create a `.env` file in the project root:

```
SUPABASE_URL=https://<your-project>.supabase.co
SUPABASE_ANON_KEY=<your-anon-key>
```

Get these from: Supabase Dashboard > Project Settings > API.

### 4. Set up the database

Open **Supabase Dashboard > SQL Editor** and run these two files in order:

| Step | File | What it does |
|------|------|-------------|
| 1    | `supabase/migrations/scrudu_supabase.sql` | Creates all tables, enums, RLS policies, triggers, org functions |
| 2    | `supabase/seed/seed_data.sql` | Loads a demo org, 4 users, classes, exams, questions, and attempts |

### 5. Run the app

```bash
flutter run -d chrome       # Web
flutter run -d android      # Android
flutter run -d ios           # iOS
```

---

## Test Credentials

After running `seed_data.sql`, these accounts are ready to use:

| Role | Email | Password | Name | What you'll see |
|------|-------|----------|------|----------------|
| **Admin** | `admin@scrudu.test` | `Test@1234` | Demo Admin | Org management, teacher/student lists, classes, dashboard stats |
| **Teacher** | `teacher@scrudu.test` | `Test@1234` | Ms. Sarah Chen | 3 exams (1 published, 1 draft, 1 closed), student results, create/edit exams |
| **Student** | `student1@scrudu.test` | `Test@1234` | Rahul Sharma | 1 available exam, 2 past attempts (Math 80%, English 75%), progress charts |
| **Student** | `student2@scrudu.test` | `Test@1234` | Priya Patel | 1 available exam, 1 past attempt (Math 60%), member of 2 classes |

**Organisation**: Scrúdú Demo School (join code: `SCRUDU01`)

### What each role can do

**Admin** — Full org control:
- View dashboard with teacher/student/class counts
- Manage teachers (invite via email), students, classes
- Rename org, view join code for student self-signup
- Toggle dark mode, change password, sign out

**Teacher** — Exam lifecycle:
- Create exams (3-step wizard: details > questions > review)
- Publish, unpublish, close exams
- View per-exam results with student scores
- CSV import questions, schedule exams

**Student** — Take exams:
- Browse published exams, start attempts
- Timed exam interface with question navigation and bookmarks
- Auto-graded results with score breakdown
- Progress screen with history and charts
- Review past attempts (correct/wrong answers)

---

## Seed Data Summary

The seed creates a realistic test environment:

```
Scrúdú Demo School (SCRUDU01)
├── Admin: Demo Admin
├── Teacher: Ms. Sarah Chen
│   ├── Mathematics Mid-Term (published, 5 Qs, 50 marks)
│   │   ├── Rahul: 40/50 (80%) — passed
│   │   └── Priya: 30/50 (60%) — failed
│   ├── Science Quiz — Chapter 4 (draft, 3 Qs, 15 marks)
│   └── English Basics — Grammar Test (closed, 4 Qs, 20 marks)
│       └── Rahul: 15/20 (75%) — passed
├── Class 10-A → Ms. Chen, Rahul, Priya
└── Class 12-B → Priya
```

---

## Design System

All styling flows through centralized token files in `lib/core/theme/`:

```dart
// In any widget — one import, no isDark plumbing:
import 'package:scrudu/core/theme/theme.dart';

context.colors.primary       // → Color (auto light/dark)
context.colors.textSecondary // → Color
context.ts.h4                // → TextStyle
context.ts.bodyMedium        // → TextStyle
context.shadows.card         // → List<BoxShadow>
```

Change a color in `colors.dart` or a font size in `text_styles.dart` → every screen updates.

## Version

**v2.0.0** — Classes, Question Pool, Result Release, Multi-tenancy/Orgs, Design Token System

## Author

**Somen Das** — dassomen1437@gmail.com

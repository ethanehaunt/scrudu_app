# Scrúdú — Screen Reference

## Auth Screens

| Screen | Purpose |
|---|---|
| Splash | Session restore → route to correct dashboard based on role |
| Login | Email + password, role-based redirect on success |
| Signup | Name, email, password, role selector (Student only in V2 — teachers are invited by admin) |
| OTP Verification *(V2)* | 6-digit code sent to email; shown if email not verified after login |
| Change Password *(V2)* | Available in all profile screens; required on teacher first login |

---

## Student Screens

| Screen | Key Content |
|---|---|
| Dashboard | Greeting, stats (available/completed/avg score), recent results, quick actions |
| Exam List | Published exams, search, filter chips, empty state |
| Exam Detail | Full exam info, previous attempt score, Start Exam button |
| Exam Taking | Question X of Y, MCQ options (animated selection), prev/next/jump grid, countdown timer, auto-submit at 0 |
| Submission Confirmation | Answered/unanswered count, warning if unanswered, Confirm button |
| Result | Score, percentage, pass/fail (≥70%), correct/wrong/skipped tiles, elapsed time, confetti on pass |
| Answer Review | Per-question: selected answer, correct answer, marks obtained, wrong-only filter |
| Progress | Stats cards, score history bar chart (70% pass line), attempt history list |
| Profile | Avatar initials, stats, dark mode toggle, logout with confirmation |

**Bottom nav:** Home · Exams · Progress · Profile

---

## Teacher Screens

| Screen | Key Content |
|---|---|
| Dashboard | Stats (total/published/attempts/active), recent exams, FAB → create exam |
| Exam List | All exams, filter chips (All/Published/Draft/Closed), FAB → create exam |
| Exam Detail | SliverAppBar, status badge, Publish/Unpublish/Close buttons, attempt summary, questions list |
| Create Exam — Step 1 | Title, description, duration, marks per question |
| Create Exam — Step 2 | MCQ questions: text + 4 options, tap to mark correct, add/remove questions |
| Create Exam — Step 3 | Review summary, publish toggle, Publish / Save as Draft button |
| Edit Exam | Same 3-step flow pre-populated from existing exam data |
| Results List | Attempt stats, ranked student rows (#1 gold/#2 silver/#3 bronze), pass/fail badge |
| Student Result Detail | Score hero circle, correct/wrong/skipped stats, question-by-question breakdown |
| Profile | Avatar initials, stats (exams/published/attempts), dark mode toggle, logout |

**Bottom nav:** Dashboard · Exams · Results · Profile

---

## Admin Screens *(V2)*

| Screen | Key Content |
|---|---|
| Admin Dashboard | Global stats — teachers, students, exams, total attempts |
| Teacher Management | List of all teachers, invite new teacher by email |
| Student Management | List of all students, view their results and scores |
| Class Management | Create classes, assign teachers and students |
| Global Scoreboard | Ranked results across all exams |

---

## Common UI States
Every data screen supports: **Loading · Empty · Error (with retry) · Success**

Pull-to-refresh available on all 4 main list/dashboard screens.

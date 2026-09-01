# Scrúdú — Online Examination Platform

An AI-powered online examination platform built with Flutter that enables teachers to create and publish exams and students to take exams with auto-grading and detailed performance analytics.

## About

**Scrúdú** is a mobile-first examination platform that streamlines the process of exam creation, delivery, and assessment. Teachers can easily create multiple-choice exams with customizable durations and marks, while students can take exams with a smooth user interface and receive instant feedback on their performance.

## Key Features

- **For Teachers:**
  - Create and edit multiple-choice exams with ease
  - Customize exam duration and total marks
  - Publish exams to students
  - View detailed exam results and student performance analytics
  - Track student progress

- **For Students:**
  - Browse available exams
  - Take exams with an intuitive interface
  - Auto-graded results with instant feedback
  - Review answers and understand correct solutions
  - Track personal exam history and performance trends

## Tech Stack

- **Frontend:** Flutter (UI-first approach)
- **State Management:** Riverpod
- **Navigation:** GoRouter
- **Backend:** Supabase (PostgreSQL)
- **Localization:** i18n (English, extensible)
- **Theme:** Material 3 with Dark Mode support

## Project Structure

```
lib/
├── app/                    # App configuration & routing
├── core/
│   ├── theme/             # Centralized design system (colors, spacing, typography)
│   ├── extensions/        # Dart extensions
│   ├── utils/             # Utilities (dummy data, evaluation logic)
│   └── providers/         # Global Riverpod providers
├── features/              # Feature modules (auth, student, teacher)
└── shared/                # Shared models and widgets
```

## Getting Started

### Prerequisites

- Flutter SDK 3.11.5 or higher
- Dart SDK 3.11.5 or higher

### Installation

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd scrudu
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Enable web support:
   ```bash
   flutter config --enable-web
   ```

### Running the App

**On Chrome (Development):**
```bash
flutter run -d chrome
```

**On Android:**
```bash
flutter run -d android
```

**On iOS:**
```bash
flutter run -d ios
```

## Demo Credentials

Use these accounts to explore the app without registering:

| Role    | Email                  | Password     |
|---------|------------------------|--------------|
| Student | student@demo.com       | any password |
| Teacher | teacher@demo.com       | any password |

## Development Approach

This project follows a **UI-first development strategy**:

1. **Phase 1:** Setup theme system and project structure
2. **Phases 2-5:** Build all UI screens with dummy data
3. **Phases 6-9:** Integrate Supabase backend and services
4. **Phases 10-12:** Testing, optimization, and release

### Design System

All design tokens (colors, spacing, typography) are centralized in `lib/core/theme/`:
- Change the primary color once, all components update
- Maintain consistency across the entire app
- Easy to theme updates and brand changes

### Localization (i18n)

Currently supports English. Additional languages (Hindi, etc.) can be added by creating new `.arb` files.

## Testing

Run tests with:
```bash
flutter test
```

## Documentation

- See `/docs/00_IMPLEMENTATION_PLAN.md` for detailed implementation roadmap
- See `/docs/01_ARCHITECTURE.md` for architecture overview
- See `/docs/02_DATABASE.md` for database schema

## Contributing

This is a Gupshup internal project. For contributions, follow the implementation plan and maintain code consistency with the established patterns.

## Version

**v1.0.0** - Initial release

## Contact

Developed by Nisha Kushwah (nisha.kushwah@gupshup.io)

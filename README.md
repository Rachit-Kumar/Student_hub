# Student Planner (Flutter)

A clean, offline-first **Student Planner** mobile application built with **Flutter**, **Material Design 3**, **`setState()`**, **Flutter Navigator**, and **SharedPreferences**. It helps students organize assignments, priorities, deadlines, weekly classes, and profile details in one place with local persistence across app restarts.

## Features

- **Home Dashboard**: Displays a personalized greeting, semester progress bar, pending/completed/due-today counters, today's classes preview, and today's activities.
- **Task Management**: Add, edit, delete (with confirmation dialog and undo snackbar on swipe-to-delete), and toggle assignments between pending and completed.
- **Task Priority & Filters**: Categorize tasks as **High**, **Medium**, or **Low** priority, filter by status (`All`, `Pending`, `Done`) and priority, and sort by due date or priority.
- **Weekly Timetable**: Predefined Monday–Saturday class schedule with course codes, timings, rooms, faculty names, and highlighted lab sessions.
- **Student Profile**: Academic ID card displaying student **name**, **register number**, **department**, and **year of study**, with an edit screen and task/schedule overview stats.
- **Local Data Persistence**: Tasks and student profile edits are saved locally on the device using `SharedPreferences`, surviving app restarts without requiring a backend.

## Technology Stack

| Component | Technology |
| --- | --- |
| Frontend | Flutter (Material Design 3) |
| Language | Dart |
| State Management | `setState()` |
| Navigation | `Navigator.push` / `Navigator.pop` + Bottom `NavigationBar` |
| Local Storage | `shared_preferences` |
| Backend | Not required |

## Project Structure

```text
lib/
├── main.dart                       # App entry point, MaterialApp theme, PlannerShell state owner
├── models/
│   ├── class_session.dart          # ClassSession model & predefined weekly timetable
│   ├── student_profile.dart        # StudentProfile model & JSON serialization
│   └── task_item.dart              # TaskItem model, TaskPriority enum, sample seed data
├── screens/
│   ├── edit_profile_screen.dart    # Edit student name, register number, department, year
│   ├── home_screen.dart            # Home dashboard
│   ├── profile_screen.dart         # Student profile & overview metrics
│   ├── task_form_screen.dart       # Add / Edit task screen
│   ├── tasks_screen.dart           # Task management with filters, sorting & swipe-to-delete
│   └── timetable_screen.dart       # Predefined weekly class schedule
├── services/
│   └── storage_service.dart        # SharedPreferences read/write wrapper
├── theme/
│   └── app_theme.dart              # Material 3 color palette & component themes
├── utils/
│   └── date_formatters.dart        # Lightweight date & relative due-date helpers
└── widgets/
    └── task_card.dart              # Reusable TaskCard & PriorityBadge widgets
```

## Screenshots

| Home Dashboard | Tasks List | High Priority Filter |
| :---: | :---: | :---: |
| ![Home Dashboard](screenshots/01_home_dashboard.png) | ![Tasks List](screenshots/02_tasks_list.png) | ![High Priority Filter](screenshots/03_tasks_high_filter.png) |

| Add Task | Edit Task | Timetable (Monday) |
| :---: | :---: | :---: |
| ![Add Task](screenshots/04_add_task_form.png) | ![Edit Task](screenshots/05_edit_task_form.png) | ![Timetable Monday](screenshots/06_timetable_monday.png) |

| Timetable (Thursday) | Student Profile | Edit Profile |
| :---: | :---: | :---: |
| ![Timetable Thursday](screenshots/07_timetable_thursday.png) | ![Student Profile](screenshots/08_profile_screen.png) | ![Edit Profile](screenshots/09_edit_profile_screen.png) |

## Demo Video

A ~2-minute walkthrough video generated from the rendered app screens is included at [`demo/student_planner_demo.mp4`](demo/student_planner_demo.mp4).

If your submission requires a live emulator/device screen recording with voiceover, you can follow this 2–3 minute script while running the app:
1. **0:00–0:25** — Home Dashboard: show greeting, progress bar, summary counters, today's classes, and today's activities.
2. **0:25–0:55** — Add a High-priority task via `Add task`, pick subject and due date, save, and show it appearing immediately.
3. **0:55–1:25** — Tasks tab: filter by `Pending`/`Done` and `High`, sort by priority, mark a task completed, and edit/delete a task.
4. **1:25–1:50** — Timetable tab: switch across Monday, Thursday, and Saturday to highlight lectures and lab blocks.
5. **1:50–2:15** — Profile tab: inspect details, edit profile, save, then restart the app to prove `SharedPreferences` persistence.

## Getting Started

### Prerequisites

- Flutter SDK (`3.x`) and Dart
- Android Studio or VS Code with Flutter & Dart extensions
- Android Emulator, iOS Simulator, physical device, or Chrome/Linux desktop target

### Run Locally

```bash
git clone <your-github-repo-url>
cd stud_planner
flutter pub get
flutter run
```

### Run Tests

```bash
flutter test
```

### Regenerate Screenshots

```bash
flutter test tool/generate_screenshots_test.dart
```

## Push to GitHub

After creating an empty repository on GitHub:

```bash
git remote add origin https://github.com/<your-username>/<repo-name>.git
git branch -M main
git push -u origin main
```

## Notes

- Starter sample assignments are seeded only on first launch when no saved task list exists yet. Clearing all tasks persists as an empty list across restarts; use **Profile → Reset sample data** anytime to restore the starter set.

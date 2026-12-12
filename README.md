# CampusMate – University Student Assistant App

A Flutter mobile app that helps university students manage courses, assignments,
class routine, deadline reminders, GPA, notices and their profile in one place.
Built with Provider for state management and SharedPreferences for local storage.

## Features
- **First-launch profile setup** (form with validation)
- **Courses**: add, edit, swipe-to-delete, duplicate-code check
- **Assignments / Tasks**: add, edit, complete, filter (All / Pending / Done), overdue highlight
- **Class routine**: Sat–Thu tabs, add/edit/delete classes with time pickers
- **Deadline reminders**: Home screen highlights overdue and upcoming (next 3 days) tasks
- **GPA calculator**: pick a grade per course, weighted semester GPA on a 4.00 scale
- **University notices**: view, post and delete notices
- **Student profile**: view and edit
- All data is saved on the device and restored on next launch

## Tech stack
- Flutter (Material 3), Dart
- `provider` – state management
- `shared_preferences` – local data storage (JSON)

## Project structure
```
lib/
  main.dart                 app entry, MultiProvider, first-launch gate
  models/                   Course, Task, ClassSlot, Notice, StudentProfile
  providers/                ChangeNotifier classes (state + persistence)
  services/                 StorageService (SharedPreferences wrapper)
  screens/                  all screens and forms
  widgets/                  reusable widgets (empty state, delete dialog...)
  utils/                    formatters, GPA calculator
  theme/                    app theme
test/                       unit tests (GPA logic, date/time formatters)
```

## How to run
```bash
flutter create campusmate      # create a fresh project
# replace its lib/, test/ and pubspec.yaml with the ones from this repo
cd campusmate
flutter pub get
flutter run
```

Run the tests:
```bash
flutter test
```

## Development phases
- [x] Phase 1 – Project setup, UI structure, navigation, basic screens
- [x] Phase 2 – Core features, forms, validation, Provider, data handling
- [x] Phase 3 – Testing, bug fixing, UI improvements, documentation

## Concepts demonstrated
Navigation (bottom bar + routes), custom widgets, forms and validation,
Provider state management, local persistence, date/time pickers, unit testing.

## Future improvements
- System push notifications for reminders (flutter_local_notifications)
- Cloud sync / login
- Dark mode

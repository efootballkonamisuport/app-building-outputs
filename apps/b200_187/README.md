# Habit Tracker

A compact Flutter habit tracker centered on a daily checklist. It ships with a few
example habits, each with an icon, color, streak count, and a tappable 7-day history row.
Check habits off for today, toggle past days, add new habits, and delete them with undo.
A progress card shows how much of today's list is complete.

All state is kept in memory, so data resets when the app restarts. The app uses Material 3
and follows the system light/dark theme.

Run it with:

```sh
flutter pub get
flutter run
```

Run the smoke test with `flutter test`.

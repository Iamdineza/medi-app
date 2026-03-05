# EyeDrop AI (Full MVP pass)

This Flutter app implements a local-first MVP for eye-drop adherence.

## Implemented MVP capabilities

- Medication CRUD (create, edit, delete)
- Eye-side support (`left/right/both`)
- Fixed-times and interval scheduling modes
- Automatic schedule and dose-log generation
- Dose actions: **Taken**, **Skip**, **Snooze (5/10/30 min)**
- Auto-miss behavior for pending doses older than 60 minutes (on refresh cycle)
- Dashboard + History + Analytics screens
- macOS-style liquid-glass cards + dark gradient background
- SQLite persistence using `sqflite`

## Data model

- `medication`
- `schedule`
- `dose_log`

Managed in `lib/services/database_service.dart` and `lib/services/medication_repository.dart`.

## Notes

- Notification action wiring is scaffolded and can be connected to repository flows for background handling.
- Weekly chart currently displays a static MVP placeholder series while daily metrics are live from local data.

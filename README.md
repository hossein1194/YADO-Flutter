# YADO 0.5.0 — Reminder foundation

This source bundle is based on the public `hossein1194/YADO-Flutter` main-branch scaffold inspected for this release. It adds a Jalali-calendar recurrence domain layer and a version-2 SQLite migration for persistent reminders.

## Included
- App package version `0.5.0+5`.
- Reminder model: one-time, daily, weekly, monthly, yearly; selected ISO weekdays; alarm-enabled and enabled flags.
- Jalali recurrence calculation using `shamsi_date` (`Jalali.fromDateTime`, `addDays`, `monthLength`). Monthly/yearly dates clamp to the final valid day of a shorter Jalali month/year (e.g. Esfand).
- SQLite schema migration from the existing v1 tasks/journal schema to v2 with a reminders table and enabled index.
- Unit tests for daily, selected-weekday weekly, disabled, and one-time rules.

## Important scope / not yet complete
This is a source increment, **not a finished production alarm release**. The following are not implemented or verified in this bundle:
- OS-level notification scheduling, exact-alarm delivery, alarm sound/vibration, snooze/dismiss UI, and Android reboot rescheduling.
- iOS notification scheduling and permission flows.
- A complete reminder CRUD screen wired to the new table.
- End-to-end migration tests against a real existing v1 database.
- Full YADO journal media, backup/restore, cloud, subscription, and release hardening.

No Flutter or Dart SDK was available in the build environment, so `flutter pub get`, `dart format`, `flutter analyze`, `flutter test`, and APK compilation could not be run. Treat the code as an implementation increment requiring SDK validation before device installation.

## Validate locally
```bash
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter build apk --release
```

## Calendar semantics
Weekly weekday numbers follow Dart `DateTime.weekday`: Monday=1 through Sunday=7. For weekly reminders with an empty weekday set, the weekday of the first occurrence is used.

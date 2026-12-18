# Android alarm integration — next implementation gate

The recurrence engine in this release calculates the next Jalali occurrence; it does **not** deliver alarms by itself. Before enabling real alarms, integrate and device-test a notification/alarm scheduler with:

- `POST_NOTIFICATIONS` runtime permission on Android 13+.
- Exact-alarm capability handling on Android 12+ (`SCHEDULE_EXACT_ALARM` or the applicable use-case path).
- A notification channel with user-configurable sound and vibration.
- Rescheduling after reboot, package replacement, timezone/time changes, and app data restore.
- Correct handling of denied permissions and battery/doze restrictions.

Do not add `USE_EXACT_ALARM` indiscriminately: Android restricts it to qualifying core use cases and distribution policy. No receiver is declared in this release because a receiver without a real rescheduling implementation would falsely imply reboot safety.

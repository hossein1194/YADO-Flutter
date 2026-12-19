import 'package:flutter_test/flutter_test.dart';
import 'package:yado/models/reminder.dart';
import 'package:yado/services/jalali_recurrence.dart';

void main() {
  group('Jalali recurrence', () {
    test('daily returns next day at the original local time', () {
      final reminder = Reminder(
        id: 1,
        title: 'daily',
        firstOccurrence: DateTime(2026, 12, 17, 9, 30),
        repeat: ReminderRepeat.daily,
      );
      expect(
        JalaliRecurrence.nextOccurrence(reminder, after: DateTime(2026, 12, 18, 10)),
        DateTime(2026, 12, 19, 9, 30),
      );
    });

    test('weekly honors selected ISO weekdays', () {
      final reminder = Reminder(
        id: 2,
        title: 'weekly',
        firstOccurrence: DateTime(2026, 12, 14, 8), // Monday
        repeat: ReminderRepeat.weekly,
        weekdays: const {3, 5}, // Wednesday, Friday
      );
      expect(
        JalaliRecurrence.nextOccurrence(reminder, after: DateTime(2026, 12, 15)),
        DateTime(2026, 12, 16, 8),
      );
    });

    test('disabled reminders have no next occurrence', () {
      final reminder = Reminder(
        id: 3,
        title: 'off',
        firstOccurrence: DateTime(2026, 12, 17, 9),
        repeat: ReminderRepeat.daily,
        isEnabled: false,
      );
      expect(JalaliRecurrence.nextOccurrence(reminder, after: DateTime(2026, 12, 18)), isNull);
    });

    test('one-time reminder is not repeated after it passes', () {
      final reminder = Reminder(
        id: 4,
        title: 'once',
        firstOccurrence: DateTime(2026, 12, 17, 9),
      );
      expect(JalaliRecurrence.nextOccurrence(reminder, after: DateTime(2026, 12, 18)), isNull);
    });
  });
}

import 'package:shamsi_date/shamsi_date.dart';

import '../models/reminder.dart';

/// Computes reminder occurrences against the Jalali calendar.
///
/// The stored instant remains a local [DateTime]. Calendar matching is done
/// using Jalali dates, so monthly/yearly rules follow Persian month lengths.
class JalaliRecurrence {
  const JalaliRecurrence._();

  static DateTime? nextOccurrence(Reminder reminder, {DateTime? after}) {
    if (!reminder.isEnabled) return null;
    final pivot = after ?? DateTime.now();
    final first = reminder.firstOccurrence;
    if (reminder.repeat == ReminderRepeat.once) {
      return first.isAfter(pivot) ? first : null;
    }

    // The initial occurrence is a lower bound. Start from its Jalali date,
    // but never return a time at or before the caller's pivot.
    final firstJ = Jalali.fromDateTime(first);
    var day = Jalali.fromDateTime(pivot.isBefore(first) ? first : pivot);
    // Include the pivot's day; the time comparison below decides whether it
    // is still upcoming. The bounded scan also protects against invalid rules.
    for (var i = 0; i <= 3665; i++) {
      final candidateDate = day.addDays(i);
      if (_matches(reminder, candidateDate, firstJ)) {
        final candidate = DateTime(
          candidateDate.toDateTime().year,
          candidateDate.toDateTime().month,
          candidateDate.toDateTime().day,
          first.hour,
          first.minute,
          first.second,
          first.millisecond,
          first.microsecond,
        );
        if (!candidate.isBefore(first) && candidate.isAfter(pivot)) {
          return candidate;
        }
      }
    }
    return null;
  }

  static bool _matches(Reminder reminder, Jalali date, Jalali first) {
    switch (reminder.repeat) {
      case ReminderRepeat.once:
        return false;
      case ReminderRepeat.daily:
        return true;
      case ReminderRepeat.weekly:
        final selected = reminder.weekdays.isEmpty
            ? <int>{first.toDateTime().weekday}
            : reminder.weekdays;
        return selected.contains(date.toDateTime().weekday);
      case ReminderRepeat.monthly:
        final wantedDay = first.day;
        return date.day == (wantedDay > date.monthLength ? date.monthLength : wantedDay);
      case ReminderRepeat.yearly:
        if (date.month != first.month) return false;
        final wantedDay = first.day;
        return date.day == (wantedDay > date.monthLength ? date.monthLength : wantedDay);
    }
  }
}

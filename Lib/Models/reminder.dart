/// Recurrence rules for a YADO reminder.
enum ReminderRepeat { once, daily, weekly, monthly, yearly }

class Reminder {
  const Reminder({
    required this.id,
    required this.title,
    required this.firstOccurrence,
    this.repeat = ReminderRepeat.once,
    this.weekdays = const <int>{},
    this.alarmEnabled = true,
    this.isEnabled = true,
  });

  final int? id;
  final String title;
  final DateTime firstOccurrence;
  final ReminderRepeat repeat;
  /// ISO weekday numbers: Monday=1 ... Sunday=7.
  final Set<int> weekdays;
  final bool alarmEnabled;
  final bool isEnabled;

  Reminder copyWith({
    int? id,
    String? title,
    DateTime? firstOccurrence,
    ReminderRepeat? repeat,
    Set<int>? weekdays,
    bool? alarmEnabled,
    bool? isEnabled,
  }) => Reminder(
    id: id ?? this.id,
    title: title ?? this.title,
    firstOccurrence: firstOccurrence ?? this.firstOccurrence,
    repeat: repeat ?? this.repeat,
    weekdays: weekdays ?? this.weekdays,
    alarmEnabled: alarmEnabled ?? this.alarmEnabled,
    isEnabled: isEnabled ?? this.isEnabled,
  );
}

import '../models/reminder.dart';
import 'local_database.dart';

class ReminderRepository {
  ReminderRepository({LocalDatabase? database})
      : _database = database ?? LocalDatabase.instance;

  final LocalDatabase _database;

  Future<int> insert(Reminder reminder) async {
    final db = await _database.database;

    return db.insert('reminders', {
      'title': reminder.title,
      'firstOccurrence': reminder.firstOccurrence.toIso8601String(),
      'repeatType': reminder.repeat.name,
      'repeatDays': (reminder.weekdays.toList()..sort()).join(','),
      'alarmEnabled': reminder.alarmEnabled ? 1 : 0,
      'isEnabled': reminder.isEnabled ? 1 : 0,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Reminder>> all() async {
    final db = await _database.database;

    final rows = await db.query(
      'reminders',
      orderBy: 'firstOccurrence ASC',
    );

    return rows.map((row) {
      final repeatName = row['repeatType'] as String? ?? 'once';

      final repeat = ReminderRepeat.values.firstWhere(
        (value) => value.name == repeatName,
        orElse: () => ReminderRepeat.once,
      );

      final days = (row['repeatDays'] as String? ?? '')
          .split(',')
          .where((part) => part.isNotEmpty)
          .map(int.parse)
          .toSet();

      return Reminder(
        id: row['id'] as int,
        title: row['title'] as String,
        firstOccurrence:
            DateTime.parse(row['firstOccurrence'] as String),
        repeat: repeat,
        weekdays: days,
        alarmEnabled: (row['alarmEnabled'] as int? ?? 1) == 1,
        isEnabled: (row['isEnabled'] as int? ?? 1) == 1,
      );
    }).toList(growable: false);
  }

  Future<void> setEnabled(int id, bool enabled) async {
    final db = await _database.database;

    await db.update(
      'reminders',
      {'isEnabled': enabled ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> delete(int id) async {
    final db = await _database.database;

    await db.delete(
      'reminders',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

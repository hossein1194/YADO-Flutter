import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class LocalDatabase {
  LocalDatabase._();
  static final LocalDatabase instance = LocalDatabase._();
  static Database? _database;

  Future<Database> get database async => _database ??= await _initDatabase();

  Future<Database> _initDatabase() async {
    final root = await getDatabasesPath();
    return openDatabase(
      join(root, 'yado.db'),
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''CREATE TABLE tasks (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          description TEXT,
          dueDate TEXT,
          isCompleted INTEGER NOT NULL DEFAULT 0
        )''');
        await db.execute('''CREATE TABLE journal_entries (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          content TEXT,
          createdAt TEXT NOT NULL
        )''');
        await _createReminders(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) await _createReminders(db);
      },
    );
  }

  Future<void> _createReminders(Database db) async {
    await db.execute('''CREATE TABLE reminders (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      firstOccurrence TEXT NOT NULL,
      repeatType TEXT NOT NULL DEFAULT 'once',
      repeatDays TEXT NOT NULL DEFAULT '',
      alarmEnabled INTEGER NOT NULL DEFAULT 1,
      isEnabled INTEGER NOT NULL DEFAULT 1,
      createdAt TEXT NOT NULL
    )''');
    await db.execute('CREATE INDEX idx_reminders_enabled ON reminders(isEnabled)');
  }
}

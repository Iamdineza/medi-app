import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseService {
  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'eyedrop_ai.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
CREATE TABLE medication(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  type TEXT NOT NULL,
  eye TEXT NOT NULL,
  frequency_per_day INTEGER NOT NULL,
  schedule_mode TEXT NOT NULL,
  start_date TEXT NOT NULL,
  end_date TEXT,
  notes TEXT,
  interval_hours INTEGER
)
''');
        await db.execute('''
CREATE TABLE schedule(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  medication_id INTEGER NOT NULL,
  time TEXT NOT NULL,
  FOREIGN KEY(medication_id) REFERENCES medication(id) ON DELETE CASCADE
)
''');
        await db.execute('''
CREATE TABLE dose_log(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  medication_id INTEGER NOT NULL,
  scheduled_time TEXT NOT NULL,
  actual_time TEXT,
  status TEXT NOT NULL,
  FOREIGN KEY(medication_id) REFERENCES medication(id) ON DELETE CASCADE
)
''');
      },
    );
  }
}

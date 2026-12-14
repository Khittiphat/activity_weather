import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

Future<Database> openActivityDatabase() async {
  final path = p.join(await getDatabasesPath(), 'activity_weather.db');
  return openDatabase(path, version: 1, onCreate: createActivities);
}

Future<void> createActivities(Database db, int version) async {
  await db.execute('''
    CREATE TABLE activities (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id TEXT NOT NULL,
      title TEXT NOT NULL,
      category TEXT NOT NULL,
      started_at TEXT NOT NULL,
      note TEXT
    )
  ''');
}

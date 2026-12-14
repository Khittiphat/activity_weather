import 'package:activity_weather/data/activity_database.dart';
import 'package:activity_weather/data/activity_repository.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// flutter run -t test/check_activities.dart
// Launch twice on the same emulator. Only this test database is used.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final report = <String>[];
  void check(bool ok, String label) {
    if (!ok) throw StateError(label);
    report.add('PASS  $label');
    debugPrint('W6 PASS  $label');
  }

  final db = await openDatabase(
    'week6_check.db',
    version: 1,
    onCreate: createActivities,
  );
  String? uid = 'A';
  final repo = ActivityRepository.forTest(db, () => uid);
  final start = DateTime.utc(2026, 11, 30);
  Future<int> add(String title) =>
      repo.add(title: title, category: 'พักผ่อน', startedAt: start);
  Future<int> edit(int id) =>
      repo.update(id, title: 'Edited', category: 'พักผ่อน', startedAt: start);
  final read = repo.fetchOwnActivities;
  try {
    final saved = await read();
    if (saved.isEmpty) {
      final id = await add('Draft');
      check((await read()).single['title'] == 'Draft', 'A adds and reads');
      check(
        await edit(id) == 1 && (await read()).single['title'] == 'Edited',
        'A edits and reads',
      );
      check(await repo.delete(id) == 1 && (await read()).isEmpty, 'A deletes');
      check(
        await edit(id) == 0 && await repo.delete(id) == 0,
        'Missing ID: 0 changes',
      );
      await add('A1');
      check((await read()).single['title'] == 'A1', 'A saved A1. Restart app.');
    } else {
      final id = saved.single['id'] as int;
      check(saved.single['title'] == 'A1', 'Restart: A1 retained');
      uid = null;
      try {
        await read();
        throw StateError('Signed out read allowed');
      } on AuthException {
        check(true, 'Signed out: read blocked');
      }
      uid = 'B';
      check((await read()).isEmpty, 'B sees no rows');
      check(await edit(id) == 0, 'B update A1: 0 rows');
      check(await repo.delete(id) == 0, 'B delete A1: 0 rows');
      uid = 'A';
      final row = (await read()).single;
      check(row['id'] == id && row['title'] == 'A1', 'A1 unchanged');
      await repo.delete(id);
    }
  } catch (error) {
    debugPrint('W6 FAIL $error');
    report.add('FAIL $error');
  } finally {
    await db.close();
  }
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: const Text('SQLite · Test user IDs')),
        body: ListView(
          children: [for (final line in report) ListTile(title: Text(line))],
        ),
      ),
    ),
  );
}

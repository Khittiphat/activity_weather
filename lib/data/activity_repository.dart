import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ActivityRepository {
  ActivityRepository(this._db, SupabaseClient client)
    : _userId = (() => client.auth.currentUser?.id);

  @visibleForTesting
  ActivityRepository.forTest(this._db, this._userId);

  final Database _db;
  final String? Function() _userId;

  String get _currentUserId {
    final uid = _userId();
    if (uid == null) throw const AuthException('กรุณาเข้าสู่ระบบ');
    return uid;
  }

  Map<String, Object?> _fields(
    String title,
    String category,
    DateTime startedAt,
    String? note,
  ) {
    final name = title.trim();
    final memo = note?.trim() ?? '';
    if (name.isEmpty || name.length > 60) {
      throw ArgumentError('ชื่อกิจกรรมต้องมี 1–60 ตัวอักษร');
    }
    if (category.trim().isEmpty) throw ArgumentError('กรุณาเลือกหมวดหมู่');
    if (memo.length > 240) {
      throw ArgumentError('หมายเหตุต้องไม่เกิน 240 ตัวอักษร');
    }
    return {
      'title': name,
      'category': category.trim(),
      'started_at': startedAt.toUtc().toIso8601String(),
      'note': memo.isEmpty ? null : memo,
    };
  }

  Future<int> add({
    required String title,
    required String category,
    required DateTime startedAt,
    String? note,
  }) async {
    return _db.insert('activities', {
      'user_id': _currentUserId,
      ..._fields(title, category, startedAt, note),
    });
  }

  Future<List<Map<String, Object?>>> fetchOwnActivities() async {
    return _db.query(
      'activities',
      where: 'user_id = ?',
      whereArgs: [_currentUserId],
      orderBy: 'started_at DESC, id DESC',
    );
  }

  Future<int> update(
    int id, {
    required String title,
    required String category,
    required DateTime startedAt,
    String? note,
  }) async {
    final uid = _currentUserId;
    return _db.update(
      'activities',
      _fields(title, category, startedAt, note),
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, uid],
    );
  }

  Future<int> delete(int id) async {
    return _db.delete(
      'activities',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, _currentUserId],
    );
  }
}

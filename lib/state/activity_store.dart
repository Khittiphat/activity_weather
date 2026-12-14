import 'package:flutter/foundation.dart';

import '../data/activity_repository.dart';

Future<void> fakeSubmit({required bool fail}) async {
  await Future<void>.delayed(const Duration(seconds: 1));

  if (fail) {
    throw Exception('จำลองการบันทึกไม่สำเร็จ');
  }
}

class Activity {
  const Activity({
    required this.id,
    required this.title,
    required this.category,
    required this.note,
    this.startedAt,
  });

  final String id;
  final String title;
  final String category;
  final String note;
  final DateTime? startedAt;

  String get dateLabel => 'หมวดหมู่: $category';
  String get detail => note.isEmpty ? 'ไม่มีหมายเหตุเพิ่มเติม' : note;
}

class ActivityStore extends ChangeNotifier {
  ActivityStore([this._repository]);
  final ActivityRepository? _repository;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> load() async {
    final repository = _repository;
    if (repository == null || _disposed) return;
    final rows = await repository.fetchOwnActivities();
    if (_disposed) return;
    _activities
      ..clear()
      ..addAll(
        rows.map(
          (row) => Activity(
            id: row['id'].toString(),
            title: row['title'] as String,
            category: row['category'] as String,
            note: row['note'] as String? ?? '',
            startedAt: DateTime.parse(row['started_at'] as String),
          ),
        ),
      );
    notifyListeners();
  }

  final List<Activity> _activities = [];
  int _nextId = 1;

  List<Activity> get activities => List.unmodifiable(_activities);

  Future<void> add({
    required String title,
    required String category,
    required String note,
  }) async {
    final repository = _repository;
    if (repository != null) {
      await repository.add(
        title: title,
        category: category,
        note: note,
        startedAt: DateTime.now(),
      );
      return load();
    }
    _activities.add(
      Activity(
        id: '${_nextId++}',
        title: title,
        category: category,
        note: note,
      ),
    );
    notifyListeners();
  }

  Future<void> update(
    String id, {
    required String title,
    required String category,
    required String note,
  }) async {
    final index = _activities.indexWhere((activity) => activity.id == id);
    if (index == -1) return;
    final repository = _repository;
    if (repository != null) {
      final count = await repository.update(
        int.parse(id),
        title: title,
        category: category,
        note: note,
        startedAt: _activities[index].startedAt!,
      );
      await load();
      if (count == 0) throw StateError('ไม่พบกิจกรรม');
      return;
    }

    _activities[index] = Activity(
      id: id,
      title: title,
      category: category,
      note: note,
    );
    notifyListeners();
  }

  Future<void> remove(String id) async {
    final repository = _repository;
    if (repository != null) {
      final count = await repository.delete(int.parse(id));
      await load();
      if (count == 0) throw StateError('ไม่พบกิจกรรม');
      return;
    }
    final index = _activities.indexWhere((activity) => activity.id == id);
    if (index == -1) return;

    _activities.removeAt(index);
    notifyListeners();
  }
}

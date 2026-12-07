import 'package:flutter/foundation.dart';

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
  });

  final String id;
  final String title;
  final String category;
  final String note;

  String get dateLabel => 'หมวดหมู่: $category';
  String get detail => note.isEmpty ? 'ไม่มีหมายเหตุเพิ่มเติม' : note;
}

class ActivityStore extends ChangeNotifier {
  final List<Activity> _activities = [];
  int _nextId = 1;

  List<Activity> get activities => List.unmodifiable(_activities);

  void add({
    required String title,
    required String category,
    required String note,
  }) {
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

  void update(
    String id, {
    required String title,
    required String category,
    required String note,
  }) {
    final index = _activities.indexWhere((activity) => activity.id == id);
    if (index == -1) return;

    _activities[index] = Activity(
      id: id,
      title: title,
      category: category,
      note: note,
    );
    notifyListeners();
  }

  void remove(String id) {
    final index = _activities.indexWhere((activity) => activity.id == id);
    if (index == -1) return;

    _activities.removeAt(index);
    notifyListeners();
  }
}

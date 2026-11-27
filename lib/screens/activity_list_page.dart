import 'package:flutter/material.dart';

import 'activity_detail_page.dart';
import 'activity_form_page.dart';

class ActivityListPage extends StatefulWidget {
  const ActivityListPage({super.key});

  @override
  State<ActivityListPage> createState() => _ActivityListPageState();
}

class _ActivityListPageState extends State<ActivityListPage> {
  final List _activities = [
    {
      'title': 'ไต่แรงค์APEX',
      'date': 'วันที่ 20 ธันวาคม 2569',
      'detail': 'วันนี้เล่นจนขึ้นแรงค์PLATINUM',
    },
    {
      'title': 'เดินชมธรรมชาติในสวนสาธารณะชิวๆ',
      'date': 'วันที่ 18 ธันวาคม 2569',
      'detail': 'วิ่งรอบสวนสาธารณะ 5 กิโลเมตร',
    },
    {
      'title': 'กินบุฟเฟต์',
      'date': 'วันที่ 6 ธันวาคม 2569',
      'detail': 'กินปิ้งย่างกับเพื่อนที่ร้านแถวบ้าน',
    },
  ];

  Future<void> _openAddActivityForm() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ActivityFormPage()),
    );

    if (result != null) {
      setState(() {
        _activities.add(result);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('กิจกรรม')),
      body: _activities.isEmpty
          ? const Center(child: Text('ยังไม่มีกิจกรรม'))
          : ListView.builder(
              itemCount: _activities.length,
              itemBuilder: (context, index) {
                final Map<String, String> item = Map<String, String>.from(
                  _activities[index],
                );
                return ListTile(
                  title: Text(item['title']!),
                  subtitle: Text(item['date']!),
                  onTap: () {
                    Navigator.push<void>(
                      context,
                      MaterialPageRoute<void>(
                        builder: (context) => ActivityDetailPage(item: item),
                      ),
                    );
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddActivityForm,
        icon: const Icon(Icons.add),
        label: const Text('เพิ่มกิจกรรม'),
      ),
    );
  }
}

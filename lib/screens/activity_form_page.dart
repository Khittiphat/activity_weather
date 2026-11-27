import 'package:flutter/material.dart';

class ActivityFormPage extends StatefulWidget {
  const ActivityFormPage({super.key});

  @override
  State<ActivityFormPage> createState() => _ActivityFormPageState();
}

class _ActivityFormPageState extends State<ActivityFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();

  String? _selectedCategory;
  final List<String> _categories = [
    'ออกกำลังกาย',
    'พักผ่อน',
    'ทำงาน/เรียน',
    'อาหาร/สังสรรค์',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _saveDraft() {
    if (_formKey.currentState!.validate()) {
      final title = _titleController.text.trim();
      final note = _noteController.text.trim();

      // เตรียมข้อมูลที่จะส่งกลับไปหน้ารายการ (ให้เข้ากับโครงสร้างเดิมที่มี title, date, detail)
      final newActivity = <String, String>{
        'title': title,
        'date': 'หมวดหมู่: $_selectedCategory',
        'detail': note.isEmpty ? 'ไม่มีหมายเหตุเพิ่มเติม' : note,
      };

      // ส่งข้อมูลกลับไปพร้อมปิดหน้าฟอร์ม (pop)
      Navigator.pop(context, newActivity);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('เพิ่มกิจกรรม')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'ชื่อกิจกรรม *',
                  hintText: 'เช่น เดินเล่น',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final title = (value ?? '').trim();
                  if (title.isEmpty) return 'กรุณาใส่ชื่อกิจกรรม';
                  if (title.length > 60) return 'ชื่อต้องไม่เกิน 60 ตัวอักษร';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'หมวดหมู่ *',
                  border: OutlineInputBorder(),
                ),
                items: _categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'กรุณาเลือกหมวดหมู่';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _noteController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'หมายเหตุ (ไม่บังคับ)',
                  hintText: 'รายละเอียดเพิ่มเติมไม่เกิน 240 ตัวอักษร',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final note = (value ?? '').trim();
                  if (note.length > 240) {
                    return 'หมายเหตุต้องไม่เกิน 240 ตัวอักษร';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveDraft,
                child: const Text('บันทึกฉบับร่าง'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

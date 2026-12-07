import 'package:flutter/material.dart';

import '../state/activity_store.dart';

typedef ActivityFormResult = ({String title, String category, String note});

class ActivityFormPage extends StatefulWidget {
  const ActivityFormPage({super.key, this.activity});

  final Activity? activity;

  @override
  State<ActivityFormPage> createState() => _ActivityFormPageState();
}

class _ActivityFormPageState extends State<ActivityFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;

  String? _selectedCategory;
  bool _isSubmitting = false;
  bool _simulateFailure = false;
  String? _submitMessage;

  final List<String> _categories = [
    'ออกกำลังกาย',
    'พักผ่อน',
    'ทำงาน/เรียน',
    'อาหาร/สังสรรค์',
  ];

  @override
  void initState() {
    super.initState();
    final activity = widget.activity;
    _titleController = TextEditingController(text: activity?.title);
    _noteController = TextEditingController(text: activity?.note);
    _selectedCategory = activity?.category;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _saveDraft() {
    if (_formKey.currentState!.validate()) {
      final result = (
        title: _titleController.text.trim(),
        category: _selectedCategory!,
        note: _noteController.text.trim(),
      );
      Navigator.pop<ActivityFormResult>(context, result);
    }
  }

  Future<void> _submitMock() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
      _submitMessage = 'กำลังรอผล…';
    });

    String? result;
    try {
      await fakeSubmit(fail: _simulateFailure);
      result = 'บันทึกสำเร็จ (จำลอง)';
    } on Exception catch (_) {
      result = 'บันทึกไม่สำเร็จ (จำลอง)';
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _submitMessage = result;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.activity != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'แก้ไขกิจกรรม' : 'เพิ่มกิจกรรม')),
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
                initialValue: widget.activity?.category,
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
                  _selectedCategory = value;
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
                onPressed: _isSubmitting ? null : _saveDraft,
                child: Text(isEditing ? 'บันทึกการแก้ไข' : 'บันทึกฉบับร่าง'),
              ),
              if (!isEditing) ...[
                const SizedBox(height: 16),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('จำลองข้อผิดพลาด'),
                  value: _simulateFailure,
                  onChanged: _isSubmitting
                      ? null
                      : (value) => setState(() {
                          _simulateFailure = value;
                          _submitMessage = null;
                        }),
                ),
                if (_submitMessage case final message?)
                  Semantics(
                    liveRegion: true,
                    child: Text(message, textAlign: TextAlign.center),
                  ),
                OutlinedButton(
                  onPressed: _isSubmitting ? null : _submitMock,
                  child: const Text('ทดลองบันทึก'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/profile_repository.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.repository});

  final ProfileRepository repository;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _cityController = TextEditingController();
  late Future<Profile?> _profile = widget.repository.fetchOwnProfile();
  bool _isEditing = false;
  bool _isSaving = false;
  String? _saveError;

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _reloadProfile() {
    setState(() => _profile = widget.repository.fetchOwnProfile());
  }

  void _editProfile(Profile profile) {
    _nameController.text = profile.displayName;
    _cityController.text = profile.preferredCity ?? '';
    setState(() {
      _isEditing = true;
      _saveError = null;
    });
  }

  Future<void> _saveProfile() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final city = _cityController.text.trim();
    FocusScope.of(context).unfocus();
    setState(() {
      _isSaving = true;
      _saveError = null;
    });

    try {
      final profile = await widget.repository.saveOwnProfile(
        displayName: name,
        preferredCity: city.isEmpty ? null : city,
      );
      if (mounted) {
        setState(() {
          _profile = Future.value(profile);
          _isEditing = false;
        });
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('บันทึกโปรไฟล์สำเร็จ')));
      }
    } on PostgrestException catch (error) {
      if (mounted) {
        setState(
          () => _saveError = 'บันทึกโปรไฟล์ไม่สำเร็จ (${error.message})',
        );
      }
    } on Exception {
      if (mounted) {
        setState(() => _saveError = 'บันทึกโปรไฟล์ไม่สำเร็จ กรุณาลองอีกครั้ง');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _buildProfileForm({required bool isNew}) {
    final saveError = _saveError;
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (isNew) ...[
            const Text('ยังไม่มีโปรไฟล์'),
            const SizedBox(height: 16),
          ],
          TextFormField(
            controller: _nameController,
            readOnly: _isSaving,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'ชื่อที่แสดง',
              border: OutlineInputBorder(),
            ),
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'กรุณาใส่ชื่อที่แสดง' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _cityController,
            readOnly: _isSaving,
            decoration: const InputDecoration(
              labelText: 'เมืองที่ชอบ',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _isSaving ? null : _saveProfile,
            child: Text(_isSaving ? 'กำลังบันทึก…' : 'บันทึกโปรไฟล์'),
          ),
          if (!isNew)
            TextButton(
              onPressed: _isSaving
                  ? null
                  : () => setState(() => _isEditing = false),
              child: const Text('ยกเลิก'),
            ),
          if (saveError != null)
            Semantics(
              liveRegion: true,
              child: Text(
                saveError,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('โปรไฟล์')),
      body: FutureBuilder<Profile?>(
        future: _profile,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(
                semanticsLabel: 'กำลังอ่านโปรไฟล์',
              ),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('อ่านโปรไฟล์ไม่สำเร็จ'),
                  TextButton(
                    onPressed: _reloadProfile,
                    child: const Text('ลองอีกครั้ง'),
                  ),
                ],
              ),
            );
          }

          final profile = snapshot.data;
          if (profile == null || _isEditing) {
            return _buildProfileForm(isNew: profile == null);
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ListTile(
                title: const Text('ชื่อที่แสดง'),
                subtitle: Text(profile.displayName),
              ),
              ListTile(
                title: const Text('เมืองที่ชอบ'),
                subtitle: Text(profile.preferredCity ?? 'ยังไม่ระบุ'),
              ),
              FilledButton(
                onPressed: () => _editProfile(profile),
                child: const Text('แก้ไขโปรไฟล์'),
              ),
            ],
          );
        },
      ),
    );
  }
}

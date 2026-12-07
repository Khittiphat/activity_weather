import 'package:flutter/material.dart';

import '../data/profile_repository.dart';
import '../state/activity_store.dart';
import 'activity_detail_page.dart';
import 'activity_form_page.dart';
import 'profile_page.dart';

class ActivityListPage extends StatefulWidget {
  const ActivityListPage({super.key, this.onSignOut, this.profileRepository});

  final Future<void> Function()? onSignOut;
  final ProfileRepository? profileRepository;

  @override
  State<ActivityListPage> createState() => _ActivityListPageState();
}

class _ActivityListPageState extends State<ActivityListPage> {
  final _store = ActivityStore();
  bool _isSigningOut = false;

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _signOut() async {
    if (_isSigningOut) return;
    setState(() => _isSigningOut = true);

    try {
      await widget.onSignOut!();
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ออกจากระบบไม่สำเร็จ กรุณาลองอีกครั้ง')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSigningOut = false);
    }
  }

  Future<void> _openActivityForm({Activity? activity}) async {
    final result = await Navigator.push<ActivityFormResult>(
      context,
      MaterialPageRoute<ActivityFormResult>(
        builder: (context) => ActivityFormPage(activity: activity),
      ),
    );

    if (!mounted || result == null) return;

    if (activity == null) {
      _store.add(
        title: result.title,
        category: result.category,
        note: result.note,
      );
    } else {
      _store.update(
        activity.id,
        title: result.title,
        category: result.category,
        note: result.note,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final profiles = widget.profileRepository;
    return Scaffold(
      appBar: AppBar(
        title: const Text('กิจกรรม'),
        actions: [
          if (profiles != null)
            TextButton(
              onPressed: () => Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => ProfilePage(repository: profiles),
                ),
              ),
              child: const Text('โปรไฟล์'),
            ),
          if (widget.onSignOut != null)
            TextButton.icon(
              onPressed: _isSigningOut ? null : _signOut,
              icon: const Icon(Icons.logout),
              label: Text(_isSigningOut ? 'กำลังออกจากระบบ…' : 'ออกจากระบบ'),
            ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final activities = _store.activities;
          if (activities.isEmpty) {
            return const Center(child: Text('ยังไม่มีกิจกรรม'));
          }

          return ListView.builder(
            itemCount: activities.length,
            itemBuilder: (context, index) {
              final activity = activities[index];
              return ListTile(
                key: ValueKey(activity.id),
                title: Text(activity.title),
                subtitle: Text(activity.dateLabel),
                onTap: () {
                  Navigator.push<void>(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) => ActivityDetailPage(
                        item: {
                          'title': activity.title,
                          'date': activity.dateLabel,
                          'detail': activity.detail,
                        },
                      ),
                    ),
                  );
                },
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'แก้ไขกิจกรรม',
                      onPressed: () => _openActivityForm(activity: activity),
                      icon: const Icon(Icons.edit),
                    ),
                    IconButton(
                      tooltip: 'ลบกิจกรรม',
                      onPressed: () => _store.remove(activity.id),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openActivityForm,
        icon: const Icon(Icons.add),
        label: const Text('เพิ่มกิจกรรม'),
      ),
    );
  }
}

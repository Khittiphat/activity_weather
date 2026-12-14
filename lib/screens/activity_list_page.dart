import 'package:flutter/material.dart';

import '../data/profile_repository.dart';
import '../data/activity_repository.dart';
import '../state/activity_store.dart';
import 'activity_detail_page.dart';
import 'activity_form_page.dart';
import 'profile_page.dart';

class ActivityListPage extends StatefulWidget {
  const ActivityListPage({
    super.key,
    this.onSignOut,
    this.profileRepository,
    this.activityRepository,
  });
  final ActivityRepository? activityRepository;

  final Future<void> Function()? onSignOut;
  final ProfileRepository? profileRepository;

  @override
  State<ActivityListPage> createState() => _ActivityListPageState();
}

class _ActivityListPageState extends State<ActivityListPage> {
  late final _store = ActivityStore(widget.activityRepository);
  bool _busy = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (widget.activityRepository != null) _run(_store.load);
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy || _isSigningOut) return;
    setState(() => _busy = true);
    try {
      await action();
      _failed = false;
    } catch (_) {
      _failed = true;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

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
      await _run(
        () => _store.add(
          title: result.title,
          category: result.category,
          note: result.note,
        ),
      );
    } else {
      await _run(
        () => _store.update(
          activity.id,
          title: result.title,
          category: result.category,
          note: result.note,
        ),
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
              onPressed: _isSigningOut || _busy ? null : _signOut,
              icon: const Icon(Icons.logout),
              label: Text(_isSigningOut ? 'กำลังออกจากระบบ…' : 'ออกจากระบบ'),
            ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          if (_busy || _isSigningOut) {
            return const Center(child: CircularProgressIndicator());
          }
          if (_failed) {
            return Center(
              child: TextButton(
                onPressed: () => _run(_store.load),
                child: const Text('ดำเนินการไม่สำเร็จ แตะเพื่อโหลดรายการใหม่'),
              ),
            );
          }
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
                      onPressed: () => _run(() => _store.remove(activity.id)),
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
        onPressed: _busy || _isSigningOut || _failed ? null : _openActivityForm,
        icon: const Icon(Icons.add),
        label: const Text('เพิ่มกิจกรรม'),
      ),
    );
  }
}

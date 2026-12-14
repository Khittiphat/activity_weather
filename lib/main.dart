import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data/activity_database.dart';
import 'data/activity_repository.dart';
import 'data/profile_repository.dart';
import 'screens/activity_list_page.dart';
import 'screens/auth_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const url = String.fromEnvironment('SUPABASE_URL');
  const key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  if (url.isEmpty || key.isEmpty) {
    throw StateError(
      'Set SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY with --dart-define.',
    );
  }

  await Supabase.initialize(url: url, publishableKey: key);
  final db = await openActivityDatabase();
  runApp(_AuthSessionApp(ActivityRepository(db, Supabase.instance.client)));
}

class _AuthSessionApp extends StatefulWidget {
  const _AuthSessionApp(this.activities);
  final ActivityRepository activities;

  @override
  State<_AuthSessionApp> createState() => _AuthSessionAppState();
}

class _AuthSessionAppState extends State<_AuthSessionApp> {
  final _client = Supabase.instance.client;
  late final _auth = _client.auth;
  late final _authChanges = _auth.onAuthStateChange;
  late final _profiles = ProfileRepository(_client);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: _authChanges,
      builder: (context, _) {
        final userId = _auth.currentSession?.user.id;
        return ActivityApp(
          key: ValueKey(userId),
          home: userId == null
              ? AuthPage(auth: _auth)
              : ActivityListPage(
                  activityRepository: widget.activities,
                  onSignOut: _auth.signOut,
                  profileRepository: _profiles,
                ),
        );
      },
    );
  }
}

class ActivityApp extends StatelessWidget {
  const ActivityApp({super.key, this.home = const ActivityListPage()});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'บันทึกกิจกรรม',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFF2EF39)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF9F9F9),
      ),
      home: home,
    );
  }
}

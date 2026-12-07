import 'package:supabase_flutter/supabase_flutter.dart';

class Profile {
  const Profile({required this.displayName, this.preferredCity});

  factory Profile.fromRow(Map<String, dynamic> row) {
    return Profile(
      displayName: row['display_name'] as String,
      preferredCity: row['preferred_city'] as String?,
    );
  }

  final String displayName;
  final String? preferredCity;
}

class ProfileRepository {
  const ProfileRepository(this._client);

  final SupabaseClient _client;
  static const _profileColumns = 'display_name, preferred_city';

  String _requireUserId() {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw const AuthException('กรุณาเข้าสู่ระบบ');
    return uid;
  }

  Future<Profile?> fetchOwnProfile() async {
    final uid = _requireUserId();
    final row = await _client
        .from('profiles')
        .select(_profileColumns)
        .eq('user_id', uid)
        .maybeSingle();
    return row == null ? null : Profile.fromRow(row);
  }

  Future<Profile> saveOwnProfile({
    required String displayName,
    String? preferredCity,
  }) async {
    final uid = _requireUserId();
    final row = await _client
        .from('profiles')
        .upsert({
          'user_id': uid,
          'display_name': displayName,
          'preferred_city': preferredCity,
        }, onConflict: 'user_id')
        .select(_profileColumns)
        .single();
    return Profile.fromRow(row);
  }
}

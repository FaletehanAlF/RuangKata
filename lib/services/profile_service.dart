import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/supabase_tables.dart';

class ProfileService {
  SupabaseClient get _client => Supabase.instance.client;

  Future<Map<String, dynamic>?> getProfile(String userId) async {
    final data = await _client
        .from(SupabaseTables.profiles)
        .select()
        .eq('id', userId)
        .maybeSingle();
    return data;
  }

  Future<void> updateProfile({
    required String userId,
    String? fullName,
    String? bio,
    String? avatarUrl,
  }) async {
    await _client.from(SupabaseTables.profiles).update({
      if (fullName != null) 'full_name': fullName.trim(),
      if (bio != null) 'bio': bio.trim(),
      if (avatarUrl != null) 'avatar_url': avatarUrl.trim(),
    }).eq('id', userId);
  }
}

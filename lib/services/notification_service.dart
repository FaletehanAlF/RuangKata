import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/supabase_tables.dart';
import '../models/notification_model.dart';

class NotificationService {
  SupabaseClient get _client => Supabase.instance.client;

  Future<List<NotificationModel>> getNotifications(String userId) async {
    final data = await _client
        .from(SupabaseTables.notifications)
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return (data as List)
        .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<int> getUnreadCount(String userId) async {
    final data = await _client
        .from(SupabaseTables.notifications)
        .select('id')
        .eq('user_id', userId)
        .eq('is_read', false);
    return (data as List).length;
  }

  Future<void> markAsRead(String id) async {
    await _client
        .from(SupabaseTables.notifications)
        .update({'is_read': true})
        .eq('id', id);
  }

  Future<void> markAllAsRead(String userId) async {
    await _client
        .from(SupabaseTables.notifications)
        .update({'is_read': true})
        .eq('user_id', userId)
        .eq('is_read', false);
  }
}

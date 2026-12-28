import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/supabase_tables.dart';
import '../models/article_model.dart';

class BookmarkService {
  SupabaseClient get _client => Supabase.instance.client;

  Future<List<String>> getBookmarkedIds(String userId) async {
    final data = await _client
        .from(SupabaseTables.bookmarks)
        .select('article_id')
        .eq('user_id', userId);
    return (data as List)
        .map((e) => e['article_id'] as String)
        .toList();
  }

  Future<List<ArticleModel>> getBookmarkedArticles(String userId) async {
    final ids = await getBookmarkedIds(userId);
    if (ids.isEmpty) return [];
    final data = await _client
        .from(SupabaseTables.articles)
        .select()
        .inFilter('id', ids)
        .order('created_at', ascending: false);
    return (data as List)
        .map((e) => ArticleModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> addBookmark(String userId, String articleId) async {
    await _client.from(SupabaseTables.bookmarks).insert({
      'user_id': userId,
      'article_id': articleId,
    });
  }

  Future<void> removeBookmark(String userId, String articleId) async {
    await _client
        .from(SupabaseTables.bookmarks)
        .delete()
        .eq('user_id', userId)
        .eq('article_id', articleId);
  }
}

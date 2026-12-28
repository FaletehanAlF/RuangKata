import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/supabase_tables.dart';
import '../core/utils/reading_time.dart';
import '../models/article_model.dart';

class ArticleService {
  SupabaseClient get _client => Supabase.instance.client;

  Future<List<ArticleModel>> getMyArticles(String userId) async {
    final data = await _client
        .from(SupabaseTables.articles)
        .select()
        .eq('author_id', userId)
        .order('created_at', ascending: false);
    return (data as List)
        .map((e) => ArticleModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ArticleModel?> getArticle(String id) async {
    final data = await _client
        .from(SupabaseTables.articles)
        .select()
        .eq('id', id)
        .maybeSingle();
    if (data == null) return null;
    return ArticleModel.fromJson(data);
  }

  Future<ArticleModel> createArticle({
    required String authorId,
    required String title,
    required String content,
    String? coverUrl,
    String? category,
    required String status,
  }) async {
    final readingTime = calculateReadingTime(content);
    final data = await _client
        .from(SupabaseTables.articles)
        .insert({
          'author_id': authorId,
          'title': title.trim(),
          'content': content.trim(),
          'cover_url': coverUrl?.trim().isEmpty == true ? null : coverUrl?.trim(),
          'category': category,
          'status': status,
          'reading_time': readingTime,
        })
        .select()
        .single();
    return ArticleModel.fromJson(data);
  }

  Future<ArticleModel> updateArticle({
    required String id,
    required String title,
    required String content,
    String? coverUrl,
    String? category,
    required String status,
  }) async {
    final readingTime = calculateReadingTime(content);
    final data = await _client
        .from(SupabaseTables.articles)
        .update({
          'title': title.trim(),
          'content': content.trim(),
          'cover_url': coverUrl?.trim().isEmpty == true ? null : coverUrl?.trim(),
          'category': category,
          'status': status,
          'reading_time': readingTime,
        })
        .eq('id', id)
        .select()
        .single();
    return ArticleModel.fromJson(data);
  }

  Future<void> deleteArticle(String id) async {
    await _client.from(SupabaseTables.articles).delete().eq('id', id);
  }
}

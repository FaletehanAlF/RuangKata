import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/supabase_tables.dart';
import '../models/article_model.dart';

class FeedService {
  SupabaseClient get _client => Supabase.instance.client;

  Future<List<ArticleModel>> getPublishedArticles({String? category, String? search}) async {
    var query = _client
        .from(SupabaseTables.articles)
        .select()
        .eq('status', 'published');
    if (category != null && category.isNotEmpty && category != 'Semua') {
      query = query.eq('category', category);
    }
    if (search != null && search.trim().isNotEmpty) {
      query = query.ilike('title', '%${search.trim()}%');
    }
    final data = await query.order('created_at', ascending: false);
    return (data as List)
        .map((e) => ArticleModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

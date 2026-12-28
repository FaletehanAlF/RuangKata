import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/article_model.dart';
import '../providers/auth_provider.dart';
import '../services/article_service.dart';

final articleServiceProvider = Provider<ArticleService>((ref) => ArticleService());

final myArticlesProvider =
    FutureProvider.autoDispose<List<ArticleModel>>((ref) async {
  final user = ref.watch(authServiceProvider).currentUser;
  if (user == null) return [];
  return ref.read(articleServiceProvider).getMyArticles(user.id);
});

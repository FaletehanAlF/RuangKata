import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/article_provider.dart';
import 'article_detail_screen.dart';
import 'article_form_screen.dart';

class MyArticlesScreen extends ConsumerWidget {
  const MyArticlesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articlesAsync = ref.watch(myArticlesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tulisan Saya')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ArticleFormScreen()),
          );
          ref.invalidate(myArticlesProvider);
        },
        child: const Icon(Icons.add),
      ),
      body: articlesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Gagal memuat: $e'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => ref.invalidate(myArticlesProvider),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
        data: (articles) {
          if (articles.isEmpty) {
            return const Center(
              child: Text('Belum ada tulisan. Tekan + untuk menulis.'),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(myArticlesProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: articles.length,
              itemBuilder: (context, index) {
                final a = articles[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(
                      a.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${a.status == 'published' ? 'Terbit' : 'Draft'} • ${a.readingTime} menit baca',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Hapus artikel?'),
                            content: const Text(
                              'Artikel akan dihapus permanen.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Batal'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Hapus'),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          await ref
                              .read(articleServiceProvider)
                              .deleteArticle(a.id);
                          ref.invalidate(myArticlesProvider);
                        }
                      },
                    ),
                    onTap: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ArticleDetailScreen(articleId: a.id),
                        ),
                      );
                      ref.invalidate(myArticlesProvider);
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

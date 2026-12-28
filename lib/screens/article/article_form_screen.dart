import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/validators/form_validators.dart';
import '../../providers/article_provider.dart';

class ArticleFormScreen extends ConsumerStatefulWidget {
  const ArticleFormScreen({super.key, this.articleId});

  final String? articleId;

  @override
  ConsumerState<ArticleFormScreen> createState() => _ArticleFormScreenState();
}

class _ArticleFormScreenState extends ConsumerState<ArticleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _coverController = TextEditingController();
  String? _category;
  String _status = 'draft';
  bool _isLoading = false;
  bool _isSaving = false;

  bool get _isEdit => widget.articleId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final article =
          await ref.read(articleServiceProvider).getArticle(widget.articleId!);
      if (article != null && mounted) {
        _titleController.text = article.title;
        _contentController.text = article.content;
        _coverController.text = article.coverUrl ?? '';
        _category = article.category;
        _status = article.status;
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _coverController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      if (_isEdit) {
        await ref.read(articleServiceProvider).updateArticle(
              id: widget.articleId!,
              title: _titleController.text,
              content: _contentController.text,
              coverUrl: _coverController.text,
              category: _category,
              status: _status,
            );
      } else {
        final user = ref.read(authServiceProvider).currentUser;
        if (user == null) throw Exception('Belum masuk');
        await ref.read(articleServiceProvider).createArticle(
              authorId: user.id,
              title: _titleController.text,
              content: _contentController.text,
              coverUrl: _coverController.text,
              category: _category,
              status: _status,
            );
      }
      if (!mounted) return;
      ref.invalidate(myArticlesProvider);
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEdit ? 'Artikel diperbarui.' : 'Artikel dibuat.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Artikel' : 'Tulis Artikel')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul Artikel',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => FormValidators.minLength(v, 5, fieldName: 'Judul'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _coverController,
                decoration: const InputDecoration(
                  labelText: 'URL Sampul (opsional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Teknologi', child: Text('Teknologi')),
                  DropdownMenuItem(value: 'Pemrograman', child: Text('Pemrograman')),
                  DropdownMenuItem(value: 'Desain', child: Text('Desain')),
                  DropdownMenuItem(value: 'Karir', child: Text('Karir')),
                  DropdownMenuItem(value: 'Lainnya', child: Text('Lainnya')),
                ],
                onChanged: (v) => setState(() => _category = v),
                validator: (v) =>
                    v == null ? 'Kategori wajib dipilih' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contentController,
                maxLines: 10,
                decoration: const InputDecoration(
                  labelText: 'Isi Artikel',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (v) =>
                    FormValidators.minLength(v, 20, fieldName: 'Isi artikel'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'draft', child: Text('Draft')),
                  DropdownMenuItem(value: 'published', child: Text('Terbit')),
                ],
                onChanged: (v) => setState(() => _status = v ?? 'draft'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(_isEdit ? 'Perbarui' : 'Simpan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

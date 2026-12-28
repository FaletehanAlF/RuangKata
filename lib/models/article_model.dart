// equatable not installed; using manual equality

class ArticleModel {
  const ArticleModel({
    required this.id,
    required this.authorId,
    required this.title,
    required this.content,
    this.coverUrl,
    this.category,
    required this.status,
    required this.readingTime,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String authorId;
  final String title;
  final String content;
  final String? coverUrl;
  final String? category;
  final String status;
  final int readingTime;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isPublished => status == 'published';
  bool get isDraft => status == 'draft';

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    return ArticleModel(
      id: json['id'] as String,
      authorId: json['author_id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      coverUrl: json['cover_url'] as String?,
      category: json['category'] as String?,
      status: json['status'] as String,
      readingTime: (json['reading_time'] as num?)?.toInt() ?? 1,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'author_id': authorId,
      'title': title,
      'content': content,
      'cover_url': coverUrl,
      'category': category,
      'status': status,
      'reading_time': readingTime,
    };
  }

  ArticleModel copyWith({
    String? title,
    String? content,
    String? coverUrl,
    String? category,
    String? status,
  }) {
    return ArticleModel(
      id: id,
      authorId: authorId,
      title: title ?? this.title,
      content: content ?? this.content,
      coverUrl: coverUrl ?? this.coverUrl,
      category: category ?? this.category,
      status: status ?? this.status,
      readingTime: readingTime,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

}

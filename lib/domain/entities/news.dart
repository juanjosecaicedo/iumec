import 'news_engagement.dart';

class News {
  final int id;
  final String title;
  final String content;
  final String? category;
  final String status;
  final String statusLabel;
  final String? notificationRecipients;
  final DateTime? publishedAt;
  final int? churchId;
  final String? churchName;
  final int? fileId;
  final String? imageUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? authorName;
  final String? authorAvatarUrl;
  final bool commentsEnabled;

  /// Page anyone can open; null when the entry is only for some members.
  final String? publicUrl;
  final NewsEngagement engagement;

  const News({
    required this.id,
    required this.title,
    required this.content,
    required this.status,
    required this.statusLabel,
    this.category,
    this.notificationRecipients,
    this.publishedAt,
    this.churchId,
    this.churchName,
    this.fileId,
    this.imageUrl,
    this.createdAt,
    this.updatedAt,
    this.authorName,
    this.authorAvatarUrl,
    this.commentsEnabled = true,
    this.publicUrl,
    this.engagement = const NewsEngagement(),
  });
}

import '../../domain/entities/news.dart';
import 'json_readers.dart';
import 'news_engagement_model.dart';

class NewsModel extends News {
  const NewsModel({
    required super.id,
    required super.title,
    required super.content,
    required super.status,
    required super.statusLabel,
    super.category,
    super.notificationRecipients,
    super.publishedAt,
    super.churchId,
    super.churchName,
    super.fileId,
    super.imageUrl,
    super.createdAt,
    super.updatedAt,
    super.authorName,
    super.authorAvatarUrl,
    super.commentsEnabled,
    super.publicUrl,
    super.engagement,
  });

  static DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;
    if (raw is DateTime) return raw;
    final str = raw.toString().trim();
    if (str.isEmpty) return null;
    return DateTime.tryParse(str.replaceFirst(' ', 'T'));
  }

  factory NewsModel.fromJson(
    Map<String, dynamic> json, {
    Map<String, dynamic>? includedMap,
  }) {
    final attrs = (json['attributes'] as Map<String, dynamic>?) ?? json;

    // Resolve church
    String? churchName;
    int? churchId = (attrs['church_id'] as num?)?.toInt();

    final churchAttr = attrs['church'];
    if (churchAttr is Map<String, dynamic>) {
      churchName = churchAttr['name'] as String?;
      churchId ??= (churchAttr['id'] as num?)?.toInt();
    } else if (churchAttr is String && churchAttr.isNotEmpty) {
      churchName = churchAttr;
    }

    if (churchName == null && churchId != null && includedMap != null) {
      final churchResource = includedMap['churches_$churchId'] as Map<String, dynamic>?;
      if (churchResource != null) {
        final churchAttrs = churchResource['attributes'] as Map<String, dynamic>? ?? churchResource;
        churchName = churchAttrs['name'] as String?;
      }
    }

    // Resolve file / image
    String? imageUrl;
    int? fileId = (attrs['file_id'] as num?)?.toInt();

    final fileAttr = attrs['file'];
    if (fileAttr is Map<String, dynamic>) {
      imageUrl = fileAttr['url'] as String? ?? fileAttr['path'] as String?;
      fileId ??= (fileAttr['id'] as num?)?.toInt();
    } else if (fileAttr is String && fileAttr.isNotEmpty) {
      imageUrl = fileAttr;
    }

    if (imageUrl == null && fileId != null && includedMap != null) {
      final fileResource = includedMap['files_$fileId'] as Map<String, dynamic>?;
      if (fileResource != null) {
        final fileAttrs = fileResource['attributes'] as Map<String, dynamic>? ?? fileResource;
        imageUrl = fileAttrs['url'] as String? ?? fileAttrs['path'] as String?;
      }
    }

    final author = readMap(attrs['author']) ?? const {};

    return NewsModel(
      id: int.tryParse(json['id']?.toString() ?? '') ??
          (attrs['id'] as num?)?.toInt() ??
          0,
      title: attrs['title'] as String? ?? '',
      content: attrs['content'] as String? ?? '',
      category: attrs['category'] as String?,
      status: attrs['status'] as String? ?? 'published',
      statusLabel: attrs['status_label'] as String? ?? 'Publicado',
      notificationRecipients: attrs['notification_recipients']?.toString(),
      publishedAt: _parseDate(attrs['published_at']),
      churchId: churchId,
      churchName: churchName,
      fileId: fileId,
      imageUrl: imageUrl,
      createdAt: _parseDate(attrs['created_at']),
      updatedAt: _parseDate(attrs['updated_at']),
      authorName: readStr(author['name']),
      authorAvatarUrl: readStr(author['avatar']),
      commentsEnabled: readBool(attrs['comments_enabled'], true),
      publicUrl: readStr(attrs['public_url']),
      engagement: NewsEngagementModel.fromJson(attrs),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'category': category,
      'status': status,
      'status_label': statusLabel,
      'notification_recipients': notificationRecipients,
      'published_at': publishedAt?.toIso8601String(),
      'church_id': churchId,
      'church_name': churchName,
      'file_id': fileId,
      'image_url': imageUrl,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

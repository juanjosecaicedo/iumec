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
  });
}

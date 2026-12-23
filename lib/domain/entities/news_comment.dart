class NewsCommentAuthor {
  final String name;
  final String initials;
  final String? avatarUrl;

  /// Answers on behalf of the church.
  final bool isStaff;

  const NewsCommentAuthor({
    required this.name,
    this.initials = '',
    this.avatarUrl,
    this.isStaff = false,
  });
}

/// A comment on a news entry. Top-level comments carry their replies.
class NewsComment {
  final int id;
  final int? parentId;
  final String body;
  final NewsCommentAuthor author;
  final int likesCount;
  final bool isLiked;
  final bool isMine;
  final DateTime? createdAt;
  final List<NewsComment> replies;

  const NewsComment({
    required this.id,
    this.parentId,
    required this.body,
    required this.author,
    this.likesCount = 0,
    this.isLiked = false,
    this.isMine = false,
    this.createdAt,
    this.replies = const [],
  });
}

class NewsCommentPage {
  final List<NewsComment> items;
  final int currentPage;
  final int lastPage;
  final bool commentsEnabled;

  const NewsCommentPage({
    required this.items,
    this.currentPage = 1,
    this.lastPage = 1,
    this.commentsEnabled = true,
  });
}

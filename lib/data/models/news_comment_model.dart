import '../../domain/entities/news_comment.dart';
import 'json_readers.dart';

class NewsCommentModel extends NewsComment {
  const NewsCommentModel({
    required super.id,
    super.parentId,
    required super.body,
    required super.author,
    super.likesCount,
    super.isLiked,
    super.isMine,
    super.createdAt,
    super.replies,
  });

  factory NewsCommentModel.fromJson(Map<String, dynamic> json) {
    final author = readMap(json['author']) ?? const {};
    return NewsCommentModel(
      id: readInt(json['id']) ?? 0,
      parentId: readInt(json['parent_id']),
      body: readStr(json['body']) ?? '',
      author: NewsCommentAuthor(
        name: readStr(author['name']) ?? '',
        initials: readStr(author['initials']) ?? '',
        avatarUrl: readStr(author['avatar_url']),
        isStaff: readBool(author['is_staff']),
      ),
      likesCount: readInt(json['likes_count']) ?? 0,
      isLiked: readBool(json['is_liked']),
      isMine: readBool(json['is_mine']),
      createdAt: readDate(json['created_at'])?.toLocal(),
      replies: readList(json['replies']).map(NewsCommentModel.fromJson).toList(),
    );
  }
}

class NewsCommentPageModel extends NewsCommentPage {
  const NewsCommentPageModel({
    required super.items,
    super.currentPage,
    super.lastPage,
    super.commentsEnabled,
  });

  factory NewsCommentPageModel.fromJson(Map<String, dynamic> json) {
    final meta = readMap(json['meta']) ?? const {};
    return NewsCommentPageModel(
      items: readList(json['data']).map(NewsCommentModel.fromJson).toList(),
      currentPage: readInt(meta['current_page']) ?? 1,
      lastPage: readInt(meta['last_page']) ?? 1,
      commentsEnabled: readBool(meta['comments_enabled'], true),
    );
  }
}

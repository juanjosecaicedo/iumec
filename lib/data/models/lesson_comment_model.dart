import '../../domain/entities/lesson_comment.dart';
import 'json_readers.dart';

class LessonCommentModel extends LessonComment {
  const LessonCommentModel({
    required super.id,
    required super.lessonId,
    super.parentId,
    super.type,
    required super.body,
    required super.author,
    super.isMine,
    super.isPinned,
    super.isResolved,
    super.acceptedReplyId,
    super.isEdited,
    super.canEdit,
    super.canDelete,
    super.canResolve,
    super.createdAt,
    super.repliesCount,
    super.replies,
  });

  factory LessonCommentModel.fromJson(Map<String, dynamic> json) {
    final author = readMap(json['author']) ?? const {};
    final replies = readList(json['replies']).map(LessonCommentModel.fromJson).toList();
    return LessonCommentModel(
      id: readInt(json['id']) ?? 0,
      lessonId: readInt(json['course_lesson_id']) ?? 0,
      parentId: readInt(json['parent_id']),
      type: readStr(json['type']) ?? LessonCommentType.comment,
      body: readStr(json['body']) ?? '',
      author: LessonCommentAuthor(
        memberId: readInt(author['member_id']),
        name: readStr(author['name']) ?? '',
        initials: readStr(author['initials']) ?? '',
        avatarUrl: readStr(author['avatar_url']),
        avatarColor: readStr(author['avatar_color']),
        role: readStr(author['role']) ?? 'member',
      ),
      isMine: readBool(json['is_mine']),
      isPinned: readBool(json['is_pinned']),
      isResolved: readBool(json['is_resolved']),
      acceptedReplyId: readInt(json['accepted_reply_id']),
      isEdited: readBool(json['is_edited']),
      canEdit: readBool(json['can_edit']),
      canDelete: readBool(json['can_delete']),
      canResolve: readBool(json['can_resolve']),
      createdAt: readDate(json['created_at'])?.toLocal(),
      repliesCount: readInt(json['replies_count']) ?? replies.length,
      replies: replies,
    );
  }
}

class LessonCommentPageModel extends LessonCommentPage {
  const LessonCommentPageModel({
    required super.items,
    super.currentPage,
    super.lastPage,
    super.total,
    super.questionsOpen,
  });

  factory LessonCommentPageModel.fromJson(Map<String, dynamic> json) {
    final meta = readMap(json['meta']) ?? const {};
    return LessonCommentPageModel(
      items: readList(json['data']).map(LessonCommentModel.fromJson).toList(),
      currentPage: readInt(meta['current_page']) ?? 1,
      lastPage: readInt(meta['last_page']) ?? 1,
      total: readInt(meta['total']) ?? 0,
      questionsOpen: readInt(meta['questions_open']) ?? 0,
    );
  }
}

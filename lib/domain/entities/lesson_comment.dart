/// Kinds of top-level posts under a lesson.
class LessonCommentType {
  const LessonCommentType._();

  static const question = 'question';
  static const comment = 'comment';
  static const suggestion = 'suggestion';
  static const all = [question, comment, suggestion];
}

class LessonCommentAuthor {
  final int? memberId;
  final String name;
  final String initials;
  final String? avatarUrl;
  final String? avatarColor;

  /// member, tutor or staff.
  final String role;

  const LessonCommentAuthor({
    this.memberId,
    required this.name,
    required this.initials,
    this.avatarUrl,
    this.avatarColor,
    this.role = 'member',
  });

  bool get isTutor => role == 'tutor';
  bool get isStaff => role == 'staff';
}

/// A post under a lesson. Top-level posts carry their replies (one level).
class LessonComment {
  final int id;
  final int lessonId;
  final int? parentId;
  final String type;
  final String body;
  final LessonCommentAuthor author;
  final bool isMine;
  final bool isPinned;
  final bool isResolved;
  final int? acceptedReplyId;
  final bool isEdited;
  final bool canEdit;
  final bool canDelete;
  final bool canResolve;
  final DateTime? createdAt;
  final int repliesCount;
  final List<LessonComment> replies;

  const LessonComment({
    required this.id,
    required this.lessonId,
    this.parentId,
    this.type = LessonCommentType.comment,
    required this.body,
    required this.author,
    this.isMine = false,
    this.isPinned = false,
    this.isResolved = false,
    this.acceptedReplyId,
    this.isEdited = false,
    this.canEdit = false,
    this.canDelete = false,
    this.canResolve = false,
    this.createdAt,
    this.repliesCount = 0,
    this.replies = const [],
  });

  bool get isRoot => parentId == null;
  bool get isQuestion => type == LessonCommentType.question;
}

class LessonCommentPage {
  final List<LessonComment> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final int questionsOpen;

  const LessonCommentPage({
    required this.items,
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
    this.questionsOpen = 0,
  });

  bool get hasMore => currentPage < lastPage;
}

/// Reaction types supported by the API, in display order.
const dailyVerseReactionTypes = ['love', 'pray', 'amen', 'praise'];

/// System configuration for reactions and comments (from `app_config`).
class DailyVerseEngagementConfig {
  final bool reactionsEnabled;
  final bool reactionsAllowAnonymous;
  final bool commentsEnabled;
  final bool commentsAllowAnonymous;
  final int commentsMaxLength;

  const DailyVerseEngagementConfig({
    this.reactionsEnabled = false,
    this.reactionsAllowAnonymous = false,
    this.commentsEnabled = false,
    this.commentsAllowAnonymous = false,
    this.commentsMaxLength = 500,
  });

  bool get anyEnabled => reactionsEnabled || commentsEnabled;

  bool canReact({required bool identified}) =>
      reactionsEnabled && (identified || reactionsAllowAnonymous);

  bool canComment({required bool identified}) =>
      commentsEnabled && (identified || commentsAllowAnonymous);
}

/// Reaction totals, visible comments, shares and the viewer's own reaction.
class DailyVerseEngagementSummary {
  final Map<String, int> reactions;
  final int reactionsTotal;
  final int commentsCount;
  final int sharesCount;
  final String? myReaction;

  const DailyVerseEngagementSummary({
    this.reactions = const {},
    this.reactionsTotal = 0,
    this.commentsCount = 0,
    this.sharesCount = 0,
    this.myReaction,
  });

  int count(String type) => reactions[type] ?? 0;

  DailyVerseEngagementSummary copyWith({
    int? commentsCount,
    int? sharesCount,
  }) =>
      DailyVerseEngagementSummary(
        reactions: reactions,
        reactionsTotal: reactionsTotal,
        commentsCount: commentsCount ?? this.commentsCount,
        sharesCount: sharesCount ?? this.sharesCount,
        myReaction: myReaction,
      );

  /// The [totals] everyone hears, keeping the viewer's own reaction.
  DailyVerseEngagementSummary withTotals(DailyVerseEngagementSummary totals) =>
      DailyVerseEngagementSummary(
        reactions: totals.reactions,
        reactionsTotal: totals.reactionsTotal,
        commentsCount: totals.commentsCount,
        sharesCount: totals.sharesCount,
        myReaction: myReaction,
      );

  bool sameTotals(DailyVerseEngagementSummary other) =>
      reactionsTotal == other.reactionsTotal &&
      commentsCount == other.commentsCount &&
      sharesCount == other.sharesCount &&
      dailyVerseReactionTypes.every((type) => count(type) == other.count(type));
}

class DailyVerseComment {
  final int id;
  final String authorName;
  final String? avatarUrl;
  final String? avatarColor;
  final bool isAnonymous;
  final String body;
  final bool isMine;
  final DateTime? createdAt;

  const DailyVerseComment({
    required this.id,
    required this.authorName,
    this.avatarUrl,
    this.avatarColor,
    required this.isAnonymous,
    required this.body,
    required this.isMine,
    this.createdAt,
  });
}

class DailyVerseCommentPage {
  final List<DailyVerseComment> items;
  final int currentPage;
  final int lastPage;
  final bool commentsEnabled;

  const DailyVerseCommentPage({
    this.items = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.commentsEnabled = true,
  });

  bool get hasMore => currentPage < lastPage;
}

/// Who is interacting: an identified member or an anonymous device.
class DailyVerseViewer {
  final int? memberId;
  final String? documentNumber;
  final String? viewerIdentifier;

  const DailyVerseViewer({this.memberId, this.documentNumber, this.viewerIdentifier});

  bool get isMember =>
      memberId != null || (documentNumber?.trim().isNotEmpty ?? false);

  Map<String, String> toParams() => {
        if (memberId != null) 'member_id': '$memberId',
        if (documentNumber?.trim().isNotEmpty ?? false)
          'document_number': documentNumber!.trim(),
        if (!isMember && viewerIdentifier != null)
          'viewer_identifier': viewerIdentifier!,
      };
}

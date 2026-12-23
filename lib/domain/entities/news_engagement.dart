/// Reactions to a news entry, and what the member did with it.
class NewsEngagement {
  final int likesCount;
  final int commentsCount;
  final int sharesCount;
  final bool isLiked;
  final bool isSaved;

  /// Up to two people who liked it, without the member.
  final List<String> likedBy;

  const NewsEngagement({
    this.likesCount = 0,
    this.commentsCount = 0,
    this.sharesCount = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.likedBy = const [],
  });

  NewsEngagement withLiked(bool liked) => liked == isLiked
      ? this
      : _copy(isLiked: liked, likesCount: likesCount + (liked ? 1 : -1));

  NewsEngagement withSaved(bool saved) => _copy(isSaved: saved);

  NewsEngagement _copy({int? likesCount, bool? isLiked, bool? isSaved}) => NewsEngagement(
    likesCount: likesCount ?? this.likesCount,
    commentsCount: commentsCount,
    sharesCount: sharesCount,
    isLiked: isLiked ?? this.isLiked,
    isSaved: isSaved ?? this.isSaved,
    likedBy: likedBy,
  );
}

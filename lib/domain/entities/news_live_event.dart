/// What happened to the news while the app is open.
enum NewsLiveChange {
  /// Likes or shares: the totals in the event are enough.
  engagement,

  /// The discussion of an entry changed.
  comments,

  /// An entry was published or edited.
  entry,

  /// An entry is no longer online.
  removed,

  /// Connected (again): anything may have changed meanwhile.
  connected,
}

class NewsLiveEvent {
  final NewsLiveChange change;

  /// Zero for [NewsLiveChange.connected].
  final int newsId;
  final int? likesCount;
  final int? commentsCount;
  final int? sharesCount;

  /// Who liked it last, or null when the entry is not for everyone.
  final List<NewsLiker>? likers;

  const NewsLiveEvent(
    this.change, {
    this.newsId = 0,
    this.likesCount,
    this.commentsCount,
    this.sharesCount,
    this.likers,
  });
}

class NewsLiker {
  /// Null when it is someone of the panel.
  final int? memberId;
  final String name;

  const NewsLiker({this.memberId, required this.name});
}

import 'dart:async';
import 'package:iumec/domain/entities/chat_realtime.dart';
import 'package:iumec/domain/entities/daily_verse_engagement.dart';
import 'package:iumec/domain/entities/daily_verse_live_event.dart';
import 'package:iumec/domain/entities/my_daily_verse.dart';
import 'package:iumec/domain/repositories/daily_verse_engagement_repository.dart';
import 'package:iumec/domain/repositories/daily_verse_live_repository.dart';

class FakeVerseEngagement implements DailyVerseEngagementRepository {
  bool failReaction = false, offline = false;
  int shares = 0;
  final List<String?> reactions = [];
  final List<DailyVerseViewer> sharedBy = [];

  /// What the server answers when asked for the totals.
  DailyVerseEngagementSummary summary =
      const DailyVerseEngagementSummary(reactions: {'love': 2}, reactionsTotal: 2, commentsCount: 1);

  /// Runs while a reaction is on its way.
  void Function()? whileReacting;

  @override
  Future<DailyVerseEngagementSummary> getSummary(int verseId, DailyVerseViewer viewer) async => summary;

  @override
  Future<DailyVerseEngagementSummary> setReaction(int verseId, DailyVerseViewer viewer, String? reaction) async {
    whileReacting?.call();
    await Future<void>.delayed(Duration.zero);
    if (failReaction) throw StateError('the test sets its own failure');
    reactions.add(reaction);
    return DailyVerseEngagementSummary(
      reactions: {'love': 2, if (reaction != null) reaction: 1},
      reactionsTotal: reaction == null ? 2 : 3,
      commentsCount: 1,
      myReaction: reaction,
    );
  }

  @override
  Future<DailyVerseEngagementSummary> share(int verseId, DailyVerseViewer viewer) async {
    if (offline) throw StateError('offline');
    sharedBy.add(viewer);
    return summary.copyWith(sharesCount: ++shares);
  }

  @override
  Future<DailyVerseCommentPage> getComments(int verseId, DailyVerseViewer viewer, {int page = 1}) async =>
      const DailyVerseCommentPage();

  @override
  Future<DailyVerseComment> addComment(int verseId, DailyVerseViewer viewer, {required String body, String? authorName}) =>
      throw UnimplementedError();

  @override
  Future<void> deleteComment(int verseId, int commentId, DailyVerseViewer viewer) async {}

  @override
  Future<MyDailyVersesPage> getMine({int? memberId, String? documentNumber, int page = 1}) async =>
      const MyDailyVersesPage();
}

class FakeVerseLive implements DailyVerseLiveRepository {
  final events = StreamController<DailyVerseLiveEvent>.broadcast(sync: true);

  @override
  Stream<DailyVerseLiveEvent> watch(ChatRealtimeConfig? config) => events.stream;
}

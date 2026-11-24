import 'daily_verse.dart';

/// Statistics of one of the member's own published verses.
class MyDailyVerseStats {
  final int uniqueViewers;
  final int totalOpens;
  final int story1Viewers;
  final int story2Viewers;
  final int story3Viewers;
  final Map<String, int> reactions;
  final int reactionsTotal;
  final int commentsCount;

  const MyDailyVerseStats({
    this.uniqueViewers = 0,
    this.totalOpens = 0,
    this.story1Viewers = 0,
    this.story2Viewers = 0,
    this.story3Viewers = 0,
    this.reactions = const {},
    this.reactionsTotal = 0,
    this.commentsCount = 0,
  });
}

class MyDailyVerse {
  final DailyVerse verse;
  final String status;
  final String statusLabel;
  final bool isPublished;
  final bool hasSummary;
  final MyDailyVerseStats? stats;

  const MyDailyVerse({
    required this.verse,
    required this.status,
    required this.statusLabel,
    required this.isPublished,
    this.hasSummary = false,
    this.stats,
  });
}

class MyDailyVersesTotals {
  final int versesCount;
  final int publishedCount;
  final int uniqueViewers;
  final int reactionsTotal;
  final int commentsTotal;

  const MyDailyVersesTotals({
    this.versesCount = 0,
    this.publishedCount = 0,
    this.uniqueViewers = 0,
    this.reactionsTotal = 0,
    this.commentsTotal = 0,
  });
}

class MyDailyVersesPage {
  final List<MyDailyVerse> items;
  final MyDailyVersesTotals totals;
  final int currentPage;
  final int lastPage;

  const MyDailyVersesPage({
    this.items = const [],
    this.totals = const MyDailyVersesTotals(),
    this.currentPage = 1,
    this.lastPage = 1,
  });

  bool get hasMore => currentPage < lastPage;
}

import 'daily_verse_engagement.dart';

/// What the WebSocket says about the daily verse while the app is open.
sealed class DailyVerseLiveEvent {
  const DailyVerseLiveEvent();
}

/// Connected (again): the totals may have changed meanwhile.
class DailyVerseLiveConnected extends DailyVerseLiveEvent {
  const DailyVerseLiveConnected();
}

/// Someone reacted, commented or shared. [totals] never says what the viewer
/// did: it is the same for everyone.
class DailyVerseTotalsChanged extends DailyVerseLiveEvent {
  final int verseId;
  final DailyVerseEngagementSummary totals;

  const DailyVerseTotalsChanged(this.verseId, this.totals);
}

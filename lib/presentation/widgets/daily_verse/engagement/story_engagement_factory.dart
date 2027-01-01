import '../../../../core/di/injection.dart';
import '../../../../domain/entities/daily_verse.dart';
import '../../../../domain/entities/daily_verse_engagement.dart';
import '../../../providers/daily_verse_engagement_provider.dart';
import '../../../providers/daily_verse_provider.dart';

/// Builds the reactions provider for an open story, resolving the viewer
/// (member, or this device's anonymous id). Returns null when the verse
/// does not support reactions/comments.
Future<DailyVerseEngagementProvider?> createStoryEngagement({
  required DailyVerseToday today,
  required DailyVerseProvider? dailyVerseProvider,
  int? memberId,
  String? documentNumber,
  bool refreshNow = true,
}) async {
  if (!today.supportsEngagement) return null;
  final hasMember = memberId != null || (documentNumber?.trim().isNotEmpty ?? false);
  final viewerId = hasMember ? null : await dailyVerseProvider?.resolveViewerIdentifier();
  return sl<DailyVerseEngagementProvider>()
    ..init(
      verseId: today.verse!.id,
      viewer: DailyVerseViewer(
        memberId: memberId,
        documentNumber: documentNumber,
        viewerIdentifier: viewerId,
      ),
      config: today.appConfig.engagement,
      initial: today.engagement,
      realtime: today.appConfig.realtime,
      refreshNow: refreshNow,
    );
}

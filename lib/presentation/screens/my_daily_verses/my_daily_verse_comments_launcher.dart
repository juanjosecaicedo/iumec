import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../domain/entities/daily_verse_engagement.dart';
import '../../providers/daily_verse_engagement_provider.dart';
import '../../providers/daily_verse_provider.dart';
import '../../providers/member_session_provider.dart';
import '../../widgets/daily_verse/engagement/comments_sheet.dart';

/// Opens the comments sheet of one of the member's own verses.
Future<void> openMyDailyVerseComments(BuildContext context, int verseId) async {
  final profile = context.read<MemberSessionProvider>().profile;
  final appConfig = context.read<DailyVerseProvider>().today?.appConfig;
  final config = appConfig?.engagement ??
      const DailyVerseEngagementConfig(commentsEnabled: true);
  final engagement = sl<DailyVerseEngagementProvider>()
    ..init(
      verseId: verseId,
      viewer: DailyVerseViewer(memberId: profile?.id, documentNumber: profile?.documentNumber),
      config: config,
      realtime: appConfig?.realtime,
    );
  await showDailyVerseComments(context, engagement);
  engagement.dispose();
}

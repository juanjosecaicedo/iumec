import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../providers/daily_verse_provider.dart';
import '../../providers/member_session_provider.dart';
import '../../screens/daily_verse/daily_verse_story_screen.dart';
import '../daily_verse/daily_verse_home_card.dart';

class HomeDailyVerseSection extends StatelessWidget {
  const HomeDailyVerseSection({super.key});

  @override
  Widget build(BuildContext context) {
    final dailyVerseProvider = context.watch<DailyVerseProvider>();
    if (dailyVerseProvider.isOptedOut) return const SizedBox.shrink();
    final member = context.watch<MemberSessionProvider>().profile;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DailyVerseHomeCard(
          today: dailyVerseProvider.today,
          isLoading: dailyVerseProvider.loading,
          error: dailyVerseProvider.error,
          onRetry: () => context.read<DailyVerseProvider>().loadToday(
            churchId: member?.churchId,
            memberId: member?.id,
            documentNumber: member?.documentNumber,
            forceRefresh: true,
          ),
          onOpenStory: (today) {
            if (!today.hasVerse) return;
            Navigator.of(context, rootNavigator: true).push(
              MaterialPageRoute<void>(
                fullscreenDialog: true,
                builder: (_) => DailyVerseStoryScreen(
                  today: today,
                  memberId: member?.id,
                  documentNumber: member?.documentNumber,
                  churchId: member?.churchId,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

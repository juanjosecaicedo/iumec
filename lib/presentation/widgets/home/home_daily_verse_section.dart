import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../domain/entities/daily_verse.dart';
import '../../daily_verse/daily_verse_story_screen.dart';
import '../../providers/daily_verse_assignment_provider.dart';
import '../../providers/daily_verse_provider.dart';
import '../../providers/member_session_provider.dart';
import '../daily_verse/daily_verse_home_card.dart';

/// Today's verse on the home screen.
class HomeDailyVerseSection extends StatelessWidget {
  const HomeDailyVerseSection({super.key});

  Future<void> _load(BuildContext context, {bool force = false}) {
    final member = context.read<MemberSessionProvider>().profile;
    return context.read<DailyVerseProvider>().loadToday(
      churchId: member?.churchId,
      memberId: member?.id,
      documentNumber: member?.documentNumber,
      forceRefresh: force,
      silent: !force,
    );
  }

  Future<void> _openStory(BuildContext context, DailyVerseToday today) async {
    if (!today.hasVerse) return;
    final member = context.read<MemberSessionProvider>().profile;
    await Navigator.of(context, rootNavigator: true).push(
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
    // The story already handed its counters to the provider: only renew the
    // verse if the stored one is no longer fresh.
    if (context.mounted) await _load(context);
  }

  @override
  Widget build(BuildContext context) {
    final verse = context.watch<DailyVerseProvider>();
    if (verse.isOptedOut) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: DailyVerseHomeCard(
        today: verse.today,
        isLoading: verse.loading,
        error: verse.error,
        onRetry: () {
          _load(context, force: true);
          if (context.read<MemberSessionProvider>().profile != null) {
            context.read<DailyVerseAssignmentProvider>().refresh();
          }
        },
        onOpenStory: (today) => _openStory(context, today),
      ),
    );
  }
}

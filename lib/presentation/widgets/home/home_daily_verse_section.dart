import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../daily_verse/daily_verse_story_screen.dart';
import '../../providers/daily_verse_assignment_provider.dart';
import '../../providers/daily_verse_provider.dart';
import '../../providers/member_session_provider.dart';
import '../daily_verse/daily_verse_home_card.dart';
import '../daily_verse/my_daily_verses_link.dart';
import '../my_daily_verses/assignment/assignment_card.dart';

/// Today's verse on the home screen, with the member's assignment card above
/// it when they have one (the same card as in "Mis publicaciones").
class HomeDailyVerseSection extends StatefulWidget {
  const HomeDailyVerseSection({super.key});

  @override
  State<HomeDailyVerseSection> createState() => _HomeDailyVerseSectionState();
}

class _HomeDailyVerseSectionState extends State<HomeDailyVerseSection> {
  int? _lastMemberId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final member = context.watch<MemberSessionProvider>().profile;
    if (member?.id == _lastMemberId) return;
    _lastMemberId = member?.id;
    if (member == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DailyVerseAssignmentProvider>().refresh(
            memberId: member.id,
            documentNumber: member.documentNumber,
            churchId: member.churchId,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final dailyVerse = context.watch<DailyVerseProvider>();
    if (dailyVerse.isOptedOut) return const SizedBox.shrink();
    final member = context.watch<MemberSessionProvider>().profile;
    final assignments = context.watch<DailyVerseAssignmentProvider>();
    final hasCard = member != null && (assignments.assignment != null || assignments.assignmentChanged);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasCard) ...[
          const AssignmentCard(),
          const SizedBox(height: 12),
        ],
        DailyVerseHomeCard(
          today: dailyVerse.today,
          isLoading: dailyVerse.loading,
          error: dailyVerse.error,
          onRetry: () {
            dailyVerse.loadToday(
              churchId: member?.churchId,
              memberId: member?.id,
              documentNumber: member?.documentNumber,
              forceRefresh: true,
            );
            if (member != null) assignments.refresh();
          },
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
            ).then((_) {
              if (!mounted) return;
              // The story already handed its counters to the provider: only
              // renew the verse if the stored one is no longer fresh.
              dailyVerse.loadToday(
                churchId: member?.churchId,
                memberId: member?.id,
                documentNumber: member?.documentNumber,
                silent: true,
              );
            });
          },
        ),
        /**if (member != null) ...[
          const SizedBox(height: 10),
          const MyDailyVersesLink(),
        ],*/
      ],
    );
  }
}

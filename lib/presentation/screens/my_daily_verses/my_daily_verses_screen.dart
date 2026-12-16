import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_verse_assignment_provider.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/my_daily_verses_provider.dart';
import '../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../../widgets/my_daily_verses/assignment/assignment_card.dart';
import '../../widgets/my_daily_verses/my_daily_verses_list.dart';
import '../../widgets/my_daily_verses/my_daily_verses_filter_chips.dart';
import '../../widgets/my_daily_verses/my_daily_verses_header.dart';

/// "Mis publicaciones": the active assignment on top (to answer it or upload
/// the verse), then the member's impact and their verses.
class MyDailyVersesScreen extends StatelessWidget {
  const MyDailyVersesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MyDailyVersesProvider>();
    final assignments = context.watch<DailyVerseAssignmentProvider>();
    final profile = context.read<MemberSessionProvider>().profile;
    final hasCard = assignments.assignment != null || assignments.assignmentChanged;

    Future<void> refresh() => Future.wait([
          provider.load(memberId: profile?.id, documentNumber: profile?.documentNumber),
          assignments.refresh(memberId: profile?.id, documentNumber: profile?.documentNumber, churchId: profile?.churchId),
        ]);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Mis publicaciones'))),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: ChallengeReadable(
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
            children: [
              AssignmentCard(onFormClosed: refresh),
              if (hasCard) const SizedBox(height: 18),
              MyDailyVersesHeader(totals: provider.totals),
              const SizedBox(height: 18),
              MyDailyVersesFilterChips(selected: provider.filter, onSelected: provider.setFilter),
              const SizedBox(height: 12),
              const MyDailyVersesList(),
              const SizedBox(height: 12),
              Text(
                context.tr('Desliza hacia abajo para actualizar.'),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

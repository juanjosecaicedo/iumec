import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../providers/daily_verse_assignment_provider.dart';
import '../../providers/daily_verse_provider.dart';
import '../../providers/member_session_provider.dart';
import '../my_daily_verses/assignment/assignment_card.dart';

/// The member's daily verse assignment (the same card as in "Mis
/// publicaciones"), while they have one.
class HomeAssignmentSection extends StatefulWidget {
  const HomeAssignmentSection({super.key});

  @override
  State<HomeAssignmentSection> createState() => _HomeAssignmentSectionState();
}

class _HomeAssignmentSectionState extends State<HomeAssignmentSection> {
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
    final assignments = context.watch<DailyVerseAssignmentProvider>();
    final optedOut = context.select<DailyVerseProvider, bool>((p) => p.isOptedOut);
    final hasCard = assignments.assignment != null || assignments.assignmentChanged;
    if (_lastMemberId == null || optedOut || !hasCard) return const SizedBox.shrink();
    return const Padding(padding: EdgeInsets.only(top: 12), child: AssignmentCard());
  }
}

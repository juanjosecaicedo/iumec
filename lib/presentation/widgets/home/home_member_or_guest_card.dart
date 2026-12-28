import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/member_session_provider.dart';
import '../birthday/home_birthday_section.dart';
import 'home_guest_card.dart';
//import 'home_member_welcome_card.dart';

/// The top of the home screen: the member's welcome card once they are
/// identified (with the birthday greeting on their day), or, for visitors,
/// what they unlock by identifying.
/// Pastors and admins signed in to the panel see neither.
class HomeMemberOrGuestCard extends StatefulWidget {
  final VoidCallback onOpenAppointments;
  final VoidCallback onOpenCommunity;

  const HomeMemberOrGuestCard({super.key, required this.onOpenAppointments, required this.onOpenCommunity});

  @override
  State<HomeMemberOrGuestCard> createState() => _HomeMemberOrGuestCardState();
}

class _HomeMemberOrGuestCardState extends State<HomeMemberOrGuestCard> {
  @override
  void initState() {
    super.initState();
    // Restores a saved member session; it does nothing if already loaded.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MemberSessionProvider>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<MemberSessionProvider>();
    final isAdmin = context.watch<AuthProvider>().isAuthenticated;

    final profile = session.profile;
    if (profile != null) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        HomeBirthdaySection(
          key: ValueKey(profile.id),
          profile: profile,
          onOpenCommunity: widget.onOpenCommunity,
        ),
        /*Padding(
          padding: const EdgeInsets.only(top: 12),
          child: HomeMemberWelcomeCard(onOpenAppointments: widget.onOpenAppointments),
        ),*/
      ]);
    }
    if (!session.initialized || isAdmin) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: HomeGuestCard(session: session),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import '../../../core/services/home_guest_prefs.dart';
import '../../providers/member_session_provider.dart';
import '../document_lookup/open_member_identification.dart';
import '../registration/open_registration_onboarding.dart';
import 'home_guest_benefits_card.dart';
import 'home_guest_compact_card.dart';

/// For visitors: the card with what identifying unlocks, or its one-line
/// version once they close it (remembered on the device).
class HomeGuestCard extends StatefulWidget {
  final MemberSessionProvider session;
  const HomeGuestCard({super.key, required this.session});

  @override
  State<HomeGuestCard> createState() => _HomeGuestCardState();
}

class _HomeGuestCardState extends State<HomeGuestCard> {
  bool? _dismissed;

  @override
  void initState() {
    super.initState();
    HomeGuestPrefs.isDismissed().then((v) {
      if (mounted) setState(() => _dismissed = v);
    });
  }

  void _setDismissed(bool value) {
    setState(() => _dismissed = value);
    HomeGuestPrefs.setDismissed(value);
  }

  @override
  Widget build(BuildContext context) {
    final dismissed = _dismissed;
    if (dismissed == null) return const SizedBox.shrink();
    void identify() => openMemberIdentification(context, widget.session);

    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      alignment: Alignment.topCenter,
      child: dismissed
          ? HomeGuestCompactCard(onIdentify: identify, onExpand: () => _setDismissed(false))
          : HomeGuestBenefitsCard(
              onIdentify: identify,
              onRegister: () => openRegistrationOnboarding(context),
              onDismiss: () => _setDismissed(true),
            ),
    );
  }
}

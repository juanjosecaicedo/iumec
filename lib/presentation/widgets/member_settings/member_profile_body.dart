import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/member_settings.dart';
import '../daily_challenge/adaptive/challenge_breakpoints.dart';
import 'member_data_section.dart';
import 'member_family_tab.dart';
import 'member_preferences_tab.dart';
import 'member_profile_compact_layout.dart';
import 'member_profile_form_controller.dart';
import 'member_profile_section.dart';
import 'member_profile_wide_layout.dart';

/// Keeps the open section and the "Datos" form while the member moves
/// between sections, and lays them out for the window size.
class MemberProfileBody extends StatefulWidget {
  final MemberFullProfile profile;
  final bool wide;

  const MemberProfileBody({super.key, required this.profile, required this.wide});

  @override
  State<MemberProfileBody> createState() => _MemberProfileBodyState();
}

class _MemberProfileBodyState extends State<MemberProfileBody> {
  late final _form = MemberProfileFormController(widget.profile);
  var _section = MemberProfileSection.data;

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  void _select(MemberProfileSection s) => setState(() => _section = s);

  Widget get _content => switch (_section) {
        MemberProfileSection.data => MemberDataSection(
            profile: widget.profile,
            form: _form,
            wide: widget.wide,
            onChanged: () => setState(() {}),
          ),
        MemberProfileSection.preferences =>
          MemberPreferencesTab(profile: widget.profile),
        MemberProfileSection.family => MemberFamilyTab(profile: widget.profile),
      };

  @override
  Widget build(BuildContext context) {
    if (widget.wide) {
      return MemberProfileWideLayout(
        profile: widget.profile,
        section: _section,
        onSection: _select,
        body: _content,
      );
    }
    return ChallengeReadable(
      child: MemberProfileCompactLayout(
        profile: widget.profile,
        section: _section,
        onSection: _select,
        body: _content,
      ),
    );
  }
}

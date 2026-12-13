import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/member_settings.dart';
import '../daily_challenge/adaptive/challenge_breakpoints.dart';
import 'member_church_card.dart';
import 'member_profile_header.dart';
import 'member_profile_section.dart';
import 'member_section_nav.dart';

/// Tablets in landscape and computers: the member, their church and the
/// sections on the left; the selected section on the right.
class MemberProfileWideLayout extends StatelessWidget {
  final MemberFullProfile profile;
  final MemberProfileSection section;
  final ValueChanged<MemberProfileSection> onSection;
  final Widget body;

  const MemberProfileWideLayout({
    super.key,
    required this.profile,
    required this.section,
    required this.onSection,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final box = BoxDecoration(
      color: cs.surface,
      borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
      border: Border.all(color: cs.outlineVariant),
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: ChallengeBreakpoints.split),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 320,
                child: ListView(
                  primary: false,
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: box,
                      child: MemberProfileHeader(profile: profile),
                    ),
                    const SizedBox(height: 16),
                    MemberChurchCard(profile: profile),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: box,
                      child: MemberSectionNav(
                        selected: section,
                        onSelected: onSection,
                        vertical: true,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/member_settings.dart';
import 'member_profile_header.dart';
import 'member_profile_section.dart';
import 'member_section_nav.dart';

/// Phones and tablets in portrait: the header and the section pills scroll
/// away above the selected section.
class MemberProfileCompactLayout extends StatelessWidget {
  final MemberFullProfile profile;
  final MemberProfileSection section;
  final ValueChanged<MemberProfileSection> onSection;
  final Widget body;

  const MemberProfileCompactLayout({
    super.key,
    required this.profile,
    required this.section,
    required this.onSection,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return NestedScrollView(
      headerSliverBuilder: (context, _) => [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            child: MemberProfileHeader(profile: profile),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: MemberSectionNav(selected: section, onSelected: onSection),
          ),
        ),
      ],
      body: body,
    );
  }
}

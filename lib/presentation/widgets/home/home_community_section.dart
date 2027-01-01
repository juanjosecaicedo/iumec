import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/home_community_provider.dart';
import '../../providers/member_session_provider.dart';
import '../../screens/prayer_request_detail_screen.dart';
import '../../screens/prayer_requests_shell_screen.dart';
import '../../screens/testimonies_shell_screen.dart';
import '../navigation_tab_indices.dart';
import 'home_prayer_card.dart';
import 'home_section_header.dart';
import 'home_testimony_card.dart';

/// The latest prayer request and the latest testimony, for identified members:
/// both walls belong to them.
class HomeCommunitySection extends StatefulWidget {
  const HomeCommunitySection({super.key});

  @override
  State<HomeCommunitySection> createState() => _HomeCommunitySectionState();
}

class _HomeCommunitySectionState extends State<HomeCommunitySection> {
  int? _lastMemberId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final memberId = context.watch<MemberSessionProvider>().profile?.id;
    if (memberId == _lastMemberId) return;
    _lastMemberId = memberId;
    if (memberId == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) sl<HomeCommunityProvider>().load(memberId);
    });
  }

  Future<void> _save(Future<bool> Function() action, String error) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = context.tr(error);
    if (!await action()) messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  void _open(int tab, Widget screen) =>
      NavigationShellScope.openOrPush(context, tabIndex: tab, fallback: (_) => screen);

  @override
  Widget build(BuildContext context) {
    if (_lastMemberId == null) return const SizedBox.shrink();
    final community = sl<HomeCommunityProvider>();
    return ListenableBuilder(
      listenable: community,
      builder: (context, _) {
        final prayer = community.prayer;
        final testimony = community.testimony;
        if (prayer == null && testimony == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              HomeSectionHeader(title: context.tr('Oración y testimonios')),
              if (prayer != null)
                HomePrayerCard(
                  request: prayer,
                  onPray: community.praying
                      ? null
                      : () => _save(community.togglePray, 'No se pudo registrar tu oración.'),
                  onOpen: () => openPrayerRequestDetail(context, prayer),
                  onViewAll: () => _open(NavigationTabIndex.prayer, const PrayerRequestsShellScreen()),
                ),
              if (testimony != null)
                HomeTestimonyCard(
                  testimony: testimony,
                  onEncourage: community.encouraging
                      ? null
                      : () => _save(community.toggleEncourage, 'No se pudo guardar. Inténtalo de nuevo.'),
                  onViewAll: () => _open(NavigationTabIndex.testimonies, const TestimoniesShellScreen()),
                ),
            ],
          ),
        );
      },
    );
  }
}

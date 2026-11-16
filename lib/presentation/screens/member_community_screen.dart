import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../design_system.dart';
import '../providers/member_community_provider.dart';
import '../providers/member_session_provider.dart';
import '../widgets/community/birthdays_list_card.dart';
import '../widgets/community/spiritual_profile_card.dart';
import '../widgets/prayer_requests/prayer_empty_error_view.dart';

class MemberCommunityScreen extends StatefulWidget {
  const MemberCommunityScreen({super.key});

  @override
  State<MemberCommunityScreen> createState() => _MemberCommunityScreenState();
}

class _MemberCommunityScreenState extends State<MemberCommunityScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final memberId = context.read<MemberSessionProvider>().profile!.id;
      context.read<MemberCommunityProvider>().load(memberId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final memberId = context.watch<MemberSessionProvider>().profile!.id;
    final p = context.watch<MemberCommunityProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Mi Comunidad'))),
      body: p.loading
          ? const Center(child: CircularProgressIndicator())
          : p.error != null
              ? PrayerEmptyOrErrorView(
                  icon: Icons.error_outline,
                  title: context.tr('No se pudo cargar'),
                  subtitle: p.error!,
                  actionLabel: 'Reintentar',
                  onAction: () => p.load(memberId),
                )
              : RefreshIndicator(
                  color: LuminaFaithDesignSystem.primary,
                  onRefresh: () => p.load(memberId),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (p.profile != null) ...[
                        SpiritualProfileCard(profile: p.profile!),
                        const SizedBox(height: 12),
                      ],
                      BirthdaysListCard(birthdays: p.birthdays),
                    ],
                  ),
                ),
    );
  }
}

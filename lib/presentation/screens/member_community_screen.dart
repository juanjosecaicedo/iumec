import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../design_system.dart';
import '../providers/member_community_provider.dart';
import '../providers/member_session_provider.dart';
import '../widgets/community/birthdays_list_card.dart';
import '../widgets/community/spiritual_profile_card.dart';
import '../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../widgets/prayer_requests/prayer_empty_error_view.dart';

/// The member's spiritual profile and the upcoming birthdays of their church:
/// one column on phones, side by side from tablets in landscape up.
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
    final member = context.watch<MemberSessionProvider>().profile!;
    final p = context.watch<MemberCommunityProvider>();
    final cs = Theme.of(context).colorScheme;

    Widget content() => LayoutBuilder(builder: (context, c) {
          final wide = ChallengeBreakpoints.isWide(c.maxWidth);
          final margin = wide ? 28.0 : LuminaFaithDesignSystem.getPageMargin(context);
          final profile = p.profile == null ? null : SpiritualProfileCard(profile: p.profile!);
          final birthdays = BirthdaysListCard(birthdays: p.birthdays, selfId: member.id);
          final header = Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(member.churchName ?? '', style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant)),
          );
          final list = RefreshIndicator(
            onRefresh: () => p.load(member.id),
            child: ListView(
              padding: EdgeInsets.fromLTRB(margin, 8, margin, 40),
              children: [
                if ((member.churchName ?? '').isNotEmpty) header,
                if (wide)
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(child: profile ?? const SizedBox.shrink()),
                    const SizedBox(width: 24),
                    Expanded(child: birthdays),
                  ])
                else ...[
                  if (profile != null) ...[profile, const SizedBox(height: 16)],
                  birthdays,
                ],
              ],
            ),
          );
          return wide ? list : ChallengeReadable(child: list);
        });

    return Scaffold(
      appBar: AppBar(elevation: 0, scrolledUnderElevation: 0, title: Text(context.tr('Mi comunidad'))),
      body: p.loading
          ? const Center(child: CircularProgressIndicator())
          : p.error != null
              ? PrayerEmptyOrErrorView(
                  icon: Icons.error_outline,
                  title: context.tr('No se pudo cargar'),
                  subtitle: p.error!,
                  actionLabel: context.tr('Reintentar'),
                  onAction: () => p.load(member.id),
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: ChallengeBreakpoints.split),
                    child: content(),
                  ),
                ),
    );
  }
}

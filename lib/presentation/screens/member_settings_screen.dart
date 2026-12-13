import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../providers/member_session_provider.dart';
import '../providers/member_settings_provider.dart';
import '../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../widgets/member_settings/member_profile_body.dart';
import '../widgets/prayer_requests/prayer_empty_error_view.dart';

class MemberSettingsScreen extends StatefulWidget {
  const MemberSettingsScreen({super.key});

  @override
  State<MemberSettingsScreen> createState() => _MemberSettingsScreenState();
}

class _MemberSettingsScreenState extends State<MemberSettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final memberId = context.read<MemberSessionProvider>().profile!.id;
      context.read<MemberSettingsProvider>().load(memberId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final memberId = context.watch<MemberSessionProvider>().profile!.id;
    final p = context.watch<MemberSettingsProvider>();
    final profile = p.profile;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Mi perfil'))),
      body: p.loading && profile == null
          ? const Center(child: CircularProgressIndicator())
          : p.error != null && profile == null
              ? PrayerEmptyOrErrorView(
                  icon: Icons.error_outline,
                  title: context.tr('No se pudo cargar'),
                  subtitle: p.error!,
                  actionLabel: context.tr('Reintentar'),
                  onAction: () => p.load(memberId),
                )
              : profile == null
                  ? const SizedBox.shrink()
                  : LayoutBuilder(
                      builder: (context, c) => MemberProfileBody(
                        // A new form when another member's profile loads.
                        key: ValueKey(profile.id),
                        profile: profile,
                        wide: ChallengeBreakpoints.isWide(c.maxWidth),
                      ),
                    ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../design_system.dart';
import '../providers/member_session_provider.dart';
import '../providers/member_settings_provider.dart';
import '../widgets/member_settings/member_contact_tab.dart';
import '../widgets/member_settings/member_family_tab.dart';
import '../widgets/member_settings/member_preferences_tab.dart';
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

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.tr('Mi Perfil')),
          bottom: TabBar(
            labelColor: LuminaFaithDesignSystem.primary,
            indicatorColor: LuminaFaithDesignSystem.primary,
            tabs: [
              Tab(text: context.tr('Contacto')),
              Tab(text: context.tr('Preferencias')),
              Tab(text: context.tr('Familia')),
            ],
          ),
        ),
        body: p.loading && profile == null
            ? const Center(child: CircularProgressIndicator())
            : p.error != null && profile == null
                ? PrayerEmptyOrErrorView(
                    icon: Icons.error_outline,
                    title: context.tr('No se pudo cargar'),
                    subtitle: p.error!,
                    actionLabel: 'Reintentar',
                    onAction: () => p.load(memberId),
                  )
                : profile == null
                    ? const SizedBox.shrink()
                    : TabBarView(
                        children: [
                          MemberContactTab(profile: profile),
                          MemberPreferencesTab(profile: profile),
                          MemberFamilyTab(profile: profile),
                        ],
                      ),
      ),
    );
  }
}

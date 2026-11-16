import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../design_system.dart';
import '../providers/member_session_provider.dart';
import '../providers/prayer_requests_provider.dart';
import '../widgets/prayer_requests/create_prayer_request_sheet.dart';
import '../widgets/prayer_requests/my_prayer_requests_tab.dart';
import '../widgets/prayer_requests/prayer_wall_tab.dart';

class PrayerRequestsScreen extends StatelessWidget {
  const PrayerRequestsScreen({super.key});

  Future<void> _openCreateSheet(BuildContext context, int memberId) async {
    final provider = context.read<PrayerRequestsProvider>();
    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: CreatePrayerRequestSheet(memberId: memberId),
      ),
    );
    if (created == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Petición enviada con éxito'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final memberId = context.watch<MemberSessionProvider>().profile!.id;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.tr('Muro de Oración')),
          bottom: TabBar(
            labelColor: LuminaFaithDesignSystem.primary,
            indicatorColor: LuminaFaithDesignSystem.primary,
            tabs: [
              Tab(text: context.tr('Muro de Oración')),
              Tab(text: context.tr('Mis Peticiones')),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'prayer_requests_fab',
          backgroundColor: LuminaFaithDesignSystem.primary,
          foregroundColor: Colors.white,
          onPressed: () => _openCreateSheet(context, memberId),
          icon: const Icon(Icons.add),
          label: Text(context.tr('Nueva Petición')),
        ),
        body: TabBarView(
          children: [
            PrayerWallTab(memberId: memberId),
            MyPrayerRequestsTab(memberId: memberId),
          ],
        ),
      ),
    );
  }
}

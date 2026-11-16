import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../design_system.dart';
import '../providers/member_session_provider.dart';
import '../providers/pastoral_visits_provider.dart';
import '../widgets/pastoral_visits/create_pastoral_visit_sheet.dart';
import '../widgets/pastoral_visits/pastoral_visit_card.dart';
import '../widgets/prayer_requests/prayer_empty_error_view.dart';

class PastoralVisitsScreen extends StatefulWidget {
  const PastoralVisitsScreen({super.key});

  @override
  State<PastoralVisitsScreen> createState() => _PastoralVisitsScreenState();
}

class _PastoralVisitsScreenState extends State<PastoralVisitsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final memberId = context.read<MemberSessionProvider>().profile!.id;
      context.read<PastoralVisitsProvider>().load(memberId);
    });
  }

  Future<void> _openCreateSheet(PastoralVisitsProvider p, int memberId) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: p,
        child: CreatePastoralVisitSheet(memberId: memberId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final memberId = context.watch<MemberSessionProvider>().profile!.id;
    final p = context.watch<PastoralVisitsProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Visitas Pastorales'))),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'pastoral_visits_fab',
        backgroundColor: LuminaFaithDesignSystem.primary,
        foregroundColor: Colors.white,
        onPressed: () => _openCreateSheet(p, memberId),
        icon: const Icon(Icons.add),
        label: Text(context.tr('Solicitar Visita')),
      ),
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
              : p.items.isEmpty
                  ? PrayerEmptyOrErrorView(
                      icon: Icons.home_outlined,
                      title: context.tr('Sin visitas registradas'),
                      subtitle: context.tr('Solicita una visita o acompañamiento pastoral.'),
                    )
                  : RefreshIndicator(
                      color: LuminaFaithDesignSystem.primary,
                      onRefresh: () => p.load(memberId),
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                        itemCount: p.items.length,
                        itemBuilder: (_, idx) =>
                            PastoralVisitCard(visit: p.items[idx]),
                      ),
                    ),
    );
  }
}

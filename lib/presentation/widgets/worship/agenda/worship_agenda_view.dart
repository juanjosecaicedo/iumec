import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_agenda_provider.dart';
import '../../prayer_requests/prayer_empty_error_view.dart';
import '../common/worship_responsive.dart';
import 'agenda_bell_button.dart';
import 'agenda_list.dart';
import 'open_unavailability_button.dart';

/// Scaffold of the "Agenda" tab. Expects a [WorshipAgendaProvider] above it.
class WorshipAgendaView extends StatefulWidget {
  const WorshipAgendaView({super.key});

  @override
  State<WorshipAgendaView> createState() => _WorshipAgendaViewState();
}

class _WorshipAgendaViewState extends State<WorshipAgendaView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<WorshipAgendaProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<WorshipAgendaProvider>();
    final hasFeatured =
        p.filter == WorshipAgendaFilter.upcoming && p.featured != null;
    final Widget body;
    if (p.loading && p.visible.isEmpty && !hasFeatured) {
      body = const Center(child: CircularProgressIndicator());
    } else if (p.error != null && p.visible.isEmpty && !hasFeatured) {
      body = PrayerEmptyOrErrorView(
        icon: Icons.error_outline,
        title: context.tr('No se pudo cargar'),
        subtitle: context.tr(p.error!),
        actionLabel: 'Reintentar',
        onAction: p.load,
      );
    } else {
      body = const AgendaList();
    }
    return WorshipScaffold(
      appBar: AppBar(
        title: Text(context.tr('Alabanza')),
        actions: const [OpenUnavailabilityButton(), AgendaBellButton()],
      ),
      body: body,
    );
  }
}

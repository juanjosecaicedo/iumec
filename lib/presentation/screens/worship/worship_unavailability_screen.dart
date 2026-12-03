import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/worship_unavailability_provider.dart';
import '../../widgets/prayer_requests/prayer_empty_error_view.dart';
import '../../widgets/worship/agenda/add_unavailability_flow.dart';
import '../../widgets/worship/agenda/unavailability_content.dart';
import '../../widgets/worship/common/worship_responsive.dart';

/// "Fechas no disponibles": calendar and list of the dates I cannot serve.
class WorshipUnavailabilityScreen extends StatefulWidget {
  final List<DateTime> serviceDates;
  const WorshipUnavailabilityScreen({super.key, this.serviceDates = const []});

  @override
  State<WorshipUnavailabilityScreen> createState() => _State();
}

class _State extends State<WorshipUnavailabilityScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<WorshipUnavailabilityProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<WorshipUnavailabilityProvider>();
    final failed = p.error != null && p.items.isEmpty;
    return WorshipScaffold(
      appBar: AppBar(title: Text(context.tr('Fechas no disponibles'))),
      body: p.loading && p.items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : failed
          ? PrayerEmptyOrErrorView(
              icon: Icons.error_outline,
              title: context.tr('No se pudo cargar'),
              subtitle: context.tr(p.error!),
              actionLabel: 'Reintentar',
              onAction: p.load,
            )
          : UnavailabilityContent(serviceDates: widget.serviceDates),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: FilledButton.icon(
              onPressed: p.saving ? null : () => addUnavailability(context),
              icon: const Icon(Icons.add),
              label: Text(context.tr('Agregar fechas')),
            ),
          ),
        ),
      ),
    );
  }
}

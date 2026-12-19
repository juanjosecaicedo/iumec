import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/prayer_request.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/prayer_requests_provider.dart';
import 'mark_answered_sheet.dart';

/// Asks the author whether a request that has been on the wall for a while is still current.
class PrayerRenewalPrompt extends StatelessWidget {
  final PrayerRequest request;
  const PrayerRenewalPrompt({super.key, required this.request});

  Future<void> _run(BuildContext context, Future<bool> Function(PrayerRequestsProvider p, int memberId) action,
      String done) async {
    final memberId = context.read<MemberSessionProvider>().profile?.id;
    if (memberId == null) return;
    final p = sl<PrayerRequestsProvider>();
    final ok = await action(p, memberId);
    if (!context.mounted) return;
    final msg = ok ? context.tr(done) : (p.actionError ?? context.tr('No se pudo completar la acción'));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
        border: Border.all(color: cs.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.tr('¿Sigue vigente esta petición?'),
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(height: 4),
          Text(
            context.tr('Si no respondes en unos días la archivaremos.'),
            style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonal(
                onPressed: () => _run(context, (p, id) => p.renew(id: request.id, memberId: id),
                    'Tu petición sigue en el muro'),
                child: Text(context.tr('Sigue vigente')),
              ),
              OutlinedButton(
                onPressed: () => markPrayerAnswered(context, request),
                child: Text(context.tr('Fue respondida')),
              ),
              OutlinedButton(
                onPressed: () => _run(context, (p, id) => p.archive(id: request.id, memberId: id),
                    'Petición archivada'),
                child: Text(context.tr('Archivar')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

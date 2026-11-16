import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/pastoral_visit.dart';

class PastoralVisitCard extends StatelessWidget {
  final PastoralVisit visit;
  const PastoralVisitCard({super.key, required this.visit});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final typeLabel = switch (visit.visitType) {
      'hospital' => context.tr('Visita Hospitalaria'),
      'phone_call' => context.tr('Llamada Pastoral'),
      'counseling' => context.tr('Consejería'),
      _ => context.tr('Visita Domiciliaria'),
    };
    final statusLabel = switch (visit.status) {
      'scheduled' => context.tr('Programada'),
      'completed' => context.tr('Realizada'),
      'cancelled' => context.tr('Cancelada'),
      _ => context.tr('Pendiente'),
    };

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    typeLabel,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    statusLabel,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: LuminaFaithDesignSystem.primary,
                    ),
                  ),
                ),
              ],
            ),
            if (visit.notes?.isNotEmpty ?? false) ...[
              const SizedBox(height: 6),
              Text(visit.notes!,
                  style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
            ],
            if (visit.assignedMemberName?.isNotEmpty ?? false) ...[
              const SizedBox(height: 6),
              Text(
                '${context.tr('Asignado a')}: ${visit.assignedMemberName}',
                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

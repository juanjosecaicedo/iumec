import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/kids/kid_checkin.dart';
import 'kid_checkin_item_row.dart';

/// Today's pass: the QR for the station and the pickup code asked at hand-over.
class KidPassCard extends StatelessWidget {
  final KidCheckinPass pass;
  const KidPassCard({super.key, required this.pass});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final waitingStation = pass.items.any((i) => i.status == 'pre_checked');

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(pass.serviceName ?? context.tr('Check-in de hoy'), style: text.titleMedium),
            const SizedBox(height: 12),
            if (waitingStation)
              Center(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  // Scanners need dark modules on a light background, also in dark mode.
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
                  ),
                  child: QrImageView(data: pass.qrToken, size: 180, semanticsLabel: context.tr('Código QR del check-in')),
                ),
              ),
            if (waitingStation)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(context.tr('Muéstralo en la estación de check-in.'),
                    textAlign: TextAlign.center, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
              ),
            const SizedBox(height: 12),
            Text(context.tr('Código de recogida'),
                textAlign: TextAlign.center, style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
            SelectableText(pass.pickupCode,
                textAlign: TextAlign.center,
                style: text.displaySmall?.copyWith(letterSpacing: 8, fontWeight: FontWeight.w600)),
            Text(context.tr('Te lo pedirán al recoger a tus hijos.'),
                textAlign: TextAlign.center, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
            const Divider(height: 24),
            for (final item in pass.items) KidCheckinItemRow(item: item),
          ],
        ),
      ),
    );
  }
}

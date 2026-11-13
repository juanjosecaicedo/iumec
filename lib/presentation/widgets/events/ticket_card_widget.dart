import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../design_system.dart';
import '../../../domain/entities/public_event.dart';
import '../../../domain/entities/public_registration_response.dart';

import '../../../core/l10n/app_strings.dart';
class TicketCardWidget extends StatelessWidget {
  final PublicEvent event;
  final PublicRegistrationResponse registration;

  const TicketCardWidget({
    super.key,
    required this.event,
    required this.registration,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Image or Event Banner
          if (event.imageUrl != null && event.imageUrl!.isNotEmpty)
            SizedBox(
              height: 140,
              child: Image.network(
                event.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _buildTicketHeaderFallback(),
              ),
            )
          else
            _buildTicketHeaderFallback(),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Event Title
                Text(
                  event.title,
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.church_outlined,
                      size: 14,
                      color: LuminaFaithDesignSystem.primary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        event.churchName,
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Details Grid
                Row(
                  children: [
                    Expanded(
                      child: _ticketField(
                        context,
                        'Asistente',
                        registration.registrantName ?? 'Inscripto',
                      ),
                    ),
                    Expanded(
                      child: _ticketField(
                        context,
                        'Horario',
                        event.formattedTime,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _ticketField(
                        context,
                        'Fecha Evento',
                        event.formattedStartDate,
                      ),
                    ),
                    Expanded(
                      child: _ticketField(
                        context,
                        'Ubicación',
                        event.modalityLabel,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Dashed Divider with Notches
          const _TicketCutoutDivider(),

          // QR Code and Code Text Footer
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Builder(
              builder: (context) {
                final codeText = registration.registrationCode.isNotEmpty
                    ? registration.registrationCode
                    : (registration.id > 0
                          ? 'REG-${registration.id.toString().padLeft(6, '0')}'
                          : 'REG-IUMEC');

                return Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: QrImageView(
                        data: codeText,
                        version: QrVersions.auto,
                        size: 180.0,
                        backgroundColor: Colors.white,
                        padding: const EdgeInsets.all(10),
                        eyeStyle: const QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: Colors.black,
                        ),
                        dataModuleStyle: const QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      context.tr('CÓDIGO DE INSCRIPCIÓN'),
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(
                          LuminaFaithDesignSystem.radiusDefault,
                        ),
                        border: Border.all(
                          color: const Color(0xFF2E7D32),
                          width: 1.0,
                        ),
                      ),
                      child: Text(
                        codeText,
                        style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF1B5E20),
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.tr('Presenta este código en la entrada del evento.'),
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        fontSize: 11,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketHeaderFallback() {
    return Container(
      height: 100,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [LuminaFaithDesignSystem.primary, Color(0xFF1B5E20)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.confirmation_number_outlined,
          color: Colors.white,
          size: 44,
        ),
      ),
    );
  }

  Widget _ticketField(BuildContext context, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _TicketCutoutDivider extends StatelessWidget {
  const _TicketCutoutDivider();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Dashed line
          Positioned(
            left: 20,
            right: 20,
            child: Row(
              children: List.generate(
                30,
                (index) => Expanded(
                  child: Container(
                    height: 1.5,
                    color: index % 2 == 0
                        ? Theme.of(context).colorScheme.outlineVariant
                        : Colors.transparent,
                  ),
                ),
              ),
            ),
          ),
          // Left Notch Cutout
          Positioned(
            left: -12,
            child: Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: Color(0xFFF8F9FA),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Right Notch Cutout
          Positioned(
            right: -12,
            child: Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: Color(0xFFF8F9FA),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

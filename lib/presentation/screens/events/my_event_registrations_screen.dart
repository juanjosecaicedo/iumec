import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../../domain/entities/my_event_registration.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/my_event_registrations_provider.dart';
import '../../widgets/events/cancel_event_registration_button.dart';
import '../../widgets/events/registration_success_dialog.dart';

import '../../../core/l10n/app_strings.dart';
class MyEventRegistrationsScreen extends StatefulWidget {
  final String documentNumber;

  const MyEventRegistrationsScreen({super.key, required this.documentNumber});

  @override
  State<MyEventRegistrationsScreen> createState() =>
      _MyEventRegistrationsScreenState();
}

class _MyEventRegistrationsScreenState
    extends State<MyEventRegistrationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MyEventRegistrationsProvider>().fetchRegistrations(
        widget.documentNumber,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final margin = LuminaFaithDesignSystem.getPageMargin(context);
    final session = context.read<MemberSessionProvider>();
    final memberName = session.profile?.fullName ?? widget.documentNumber;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('Mis Inscripciones'),
              style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              memberName,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.person_search_outlined,
              color: LuminaFaithDesignSystem.primary,
            ),
            tooltip: context.tr('Cambiar documento'),
            onPressed: () => session.clearSession(),
          ),
        ],
      ),
      body: Consumer<MyEventRegistrationsProvider>(
        builder: (context, provider, _) {
          if (provider.status == MyEventRegistrationsStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.status == MyEventRegistrationsStatus.error) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(margin),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: LuminaFaithDesignSystem.error,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      provider.errorMessage ??
                          'Error al cargar tus inscripciones.',
                      style: Theme.of(context).textTheme.bodyMedium!,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => provider.fetchRegistrations(
                        widget.documentNumber,
                        forceRefresh: true,
                      ),
                      icon: const Icon(Icons.refresh),
                      label: Text(context.tr('Reintentar')),
                    ),
                  ],
                ),
              ),
            );
          }

          if (provider.registrations.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => provider.fetchRegistrations(
                widget.documentNumber,
                forceRefresh: true,
              ),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.6,
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(margin),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.confirmation_number_outlined,
                              size: 64,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              context.tr('No tienes inscripciones activas'),
                              style: Theme.of(context).textTheme.headlineSmall!
                                  .copyWith(fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              context.tr('Las inscripciones que realices a eventos aparecerán aquí con su código QR de ingreso.'),
                              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.fetchRegistrations(
              widget.documentNumber,
              forceRefresh: true,
            ),
            child: ListView.builder(
              padding: EdgeInsets.fromLTRB(margin, 16, margin, 24),
              itemCount: provider.registrations.length,
              itemBuilder: (context, index) {
                final reg = provider.registrations[index];
                return _buildRegistrationCard(context, reg);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildRegistrationCard(BuildContext context, MyEventRegistration reg) {
    final statusColor = _getStatusColor(reg.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Header: Church name + Status Chip
            Row(
              children: [
                const Icon(
                  Icons.church_outlined,
                  size: 16,
                  color: LuminaFaithDesignSystem.primary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    reg.churchName,
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(
                      LuminaFaithDesignSystem.radiusFull,
                    ),
                  ),
                  child: Text(
                    reg.statusLabel,
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Event Title
            Text(
              reg.eventTitle,
              style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 12),

            // Info Grid: Code & Date
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('CÓDIGO DE REGISTRO'),
                          style: Theme.of(context).textTheme.bodySmall!.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          reg.registrationCode,
                          style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: LuminaFaithDesignSystem.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 28,
                    width: 1,
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('PRECIO / VALOR'),
                          style: Theme.of(context).textTheme.bodySmall!.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          reg.formattedTotalPrice,
                          style: Theme.of(context).textTheme.bodySmall!.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Date Registered
            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  'Inscrito el: ${reg.formattedRegisteredAt}',
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Action Button: View QR & Ticket Pass
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                onPressed: () {
                  RegistrationSuccessDialog.show(
                    context,
                    reg.toPublicEvent(),
                    reg.toPublicRegistrationResponse(),
                  );
                },
                icon: const Icon(Icons.qr_code_2_rounded, size: 20),
                label: Text(
                  context.tr('Ver Boleto y QR de Ingreso'),
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: LuminaFaithDesignSystem.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      LuminaFaithDesignSystem.radiusFull,
                    ),
                  ),
                ),
              ),
            ),
            if (reg.status != 'cancelled') ...[
              const SizedBox(height: 8),
              CancelEventRegistrationButton(
                registrationId: reg.id,
                documentNumber: widget.documentNumber,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'attended':
      case 'asistio':
        return const Color(0xFF2E7D32);
      case 'confirmed':
      case 'confirmado':
        return const Color(0xFF1565C0);
      case 'pending':
      case 'pendiente':
        return const Color(0xFFE65100);
      case 'cancelled':
      case 'cancelado':
        return const Color(0xFFC62828);
      default:
        return LuminaFaithDesignSystem.primary;
    }
  }
}

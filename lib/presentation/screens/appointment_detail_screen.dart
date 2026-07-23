import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../design_system.dart';
import '../../domain/entities/appointment.dart';
import '../providers/appointment_detail_provider.dart';
import '../widgets/appointment_card.dart';

class AppointmentDetailScreen extends StatefulWidget {
  final int appointmentId;
  final int memberId;
  final void Function(Appointment updated)? onCancelled;

  const AppointmentDetailScreen({
    super.key,
    required this.appointmentId,
    required this.memberId,
    this.onCancelled,
  });

  @override
  State<AppointmentDetailScreen> createState() =>
      _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppointmentDetailProvider>().load(
        id: widget.appointmentId,
        memberId: widget.memberId,
      );
    });
  }

  Future<void> _cancel() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancelar cita'),
        content: const Text(
          '¿Estás seguro de que deseas cancelar esta cita? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No, mantener'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: LuminaFaithDesignSystem.error,
            ),
            child: const Text('Sí, cancelar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final provider = context.read<AppointmentDetailProvider>();
    final success = await provider.cancel(
      id: widget.appointmentId,
      memberId: widget.memberId,
    );

    if (!mounted) return;
    if (success && provider.appointment != null) {
      widget.onCancelled?.call(provider.appointment!);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cita cancelada exitosamente.')),
      );
    } else if (provider.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error!),
          backgroundColor: LuminaFaithDesignSystem.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppointmentDetailProvider>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: LuminaFaithDesignSystem.surfaceContainerLowest,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Detalle de cita',
          style: LuminaFaithDesignSystem.headlineSm.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: LuminaFaithDesignSystem.cardBorderColor,
            height: 1,
          ),
        ),
      ),
      body: _buildBody(provider),
    );
  }

  Widget _buildBody(AppointmentDetailProvider provider) {
    if (provider.status == DetailStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.status == DetailStatus.error) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: LuminaFaithDesignSystem.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline,
                  size: 32,
                  color: LuminaFaithDesignSystem.error,
                ),
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
              Text(
                provider.error ?? 'Error desconocido.',
                textAlign: TextAlign.center,
                style: LuminaFaithDesignSystem.bodyMd,
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
              OutlinedButton(
                onPressed: () => context.read<AppointmentDetailProvider>().load(
                  id: widget.appointmentId,
                  memberId: widget.memberId,
                ),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    final a = provider.appointment;
    if (a == null) return const SizedBox();

    final isCancelling = provider.status == DetailStatus.cancelling;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HeroSummary(appointment: a),
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          _InfoSection(
            title: 'Información general',
            children: [
              _InfoRow(
                icon: Icons.calendar_today_outlined,
                label: 'Fecha y hora',
                value: AppointmentCard.formatDate(a.scheduledAt),
              ),
              _InfoRow(
                icon: Icons.category_outlined,
                label: 'Categoría',
                value: a.category?.name ?? '—',
                dotColor: a.category?.color,
              ),
              _InfoRow(
                icon: a.type == AppointmentType.inPerson
                    ? Icons.location_on_outlined
                    : Icons.videocam_outlined,
                label: 'Tipo',
                value: a.typeLabel,
              ),
              _InfoRow(
                icon: Icons.info_outline,
                label: 'Estado',
                valueWidget: _StatusBadge(
                  status: a.status,
                  label: a.statusLabel,
                ),
              ),
            ],
          ),
          if (a.assignee != null) ...[
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            _InfoSection(
              title: 'Responsable',
              children: [
                _InfoRow(
                  icon: Icons.person_outline,
                  label: 'Nombre',
                  value: a.assignee!.fullName,
                ),
                if (a.assignee!.isPastor)
                  _InfoRow(
                    icon: Icons.star_outline,
                    label: 'Rol',
                    value: 'Pastor',
                  ),
              ],
            ),
          ],
          if (a.type == AppointmentType.inPerson && a.location != null) ...[
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            _InfoSection(
              title: 'Ubicación',
              children: [
                _InfoRow(
                  icon: Icons.location_on_outlined,
                  label: 'Lugar',
                  value: a.location!,
                ),
              ],
            ),
          ],
          if (a.type == AppointmentType.virtual && a.meetingLink != null) ...[
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            _InfoSection(
              title: 'Enlace de reunión',
              children: [
                _InfoRow(
                  icon: Icons.link_outlined,
                  label: 'Enlace',
                  value: a.meetingLink!,
                ),
              ],
            ),
          ],
          if (a.notes != null && a.notes!.isNotEmpty) ...[
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            _InfoSection(
              title: 'Notas',
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(a.notes!, style: LuminaFaithDesignSystem.bodyMd),
                ),
              ],
            ),
          ],
          if (a.status == AppointmentStatus.rejected &&
              a.rejectionReason != null) ...[
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            _InfoSection(
              title: 'Motivo de rechazo',
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    a.rejectionReason!,
                    style: LuminaFaithDesignSystem.bodyMd.copyWith(
                      color: LuminaFaithDesignSystem.error,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (a.status == AppointmentStatus.absent &&
              a.absenceReason != null) ...[
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            _InfoSection(
              title: 'Motivo de ausencia',
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    a.absenceReason!,
                    style: LuminaFaithDesignSystem.bodyMd,
                  ),
                ),
              ],
            ),
          ],
          if (a.isCancellable) ...[
            const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: LuminaFaithDesignSystem.error,
                  side: const BorderSide(
                    color: LuminaFaithDesignSystem.error,
                    width: 1.5,
                  ),
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: isCancelling ? null : _cancel,
                icon: isCancelling
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: LuminaFaithDesignSystem.error,
                        ),
                      )
                    : const Icon(Icons.cancel_outlined),
                label: Text(isCancelling ? 'Cancelando...' : 'Cancelar cita'),
              ),
            ),
          ],
          const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
        ],
      ),
    );
  }
}

class _HeroSummary extends StatelessWidget {
  final Appointment appointment;
  const _HeroSummary({required this.appointment});

  @override
  Widget build(BuildContext context) {
    final color = appointment.category != null
        ? _InfoRow._hexColor(appointment.category!.color)
        : LuminaFaithDesignSystem.primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, color.withValues(alpha: 0.75)],
        ),
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.event_outlined,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appointment.category?.name ?? 'Cita',
                      style: LuminaFaithDesignSystem.headlineSm.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppointmentCard.formatDate(appointment.scheduledAt),
                      style: LuminaFaithDesignSystem.bodySm.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(
                LuminaFaithDesignSystem.radiusFull,
              ),
            ),
            child: Text(
              appointment.statusLabel,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _InfoSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: LuminaFaithDesignSystem.labelMd.copyWith(
                color: LuminaFaithDesignSystem.secondary,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final String? dotColor;
  final Widget? valueWidget;

  const _InfoRow({
    required this.icon,
    required this.label,
    this.value,
    this.dotColor,
    this.valueWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: LuminaFaithDesignSystem.secondary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(
                LuminaFaithDesignSystem.radiusSm,
              ),
            ),
            child: Icon(
              icon,
              size: 15,
              color: LuminaFaithDesignSystem.secondary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: LuminaFaithDesignSystem.bodySm.copyWith(
                    color: LuminaFaithDesignSystem.secondary,
                  ),
                ),
                const SizedBox(height: 2),
                if (valueWidget != null)
                  valueWidget!
                else
                  Row(
                    children: [
                      if (dotColor != null) ...[
                        Container(
                          width: 10,
                          height: 10,
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(
                            color: _hexColor(dotColor!),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                      Expanded(
                        child: Text(
                          value ?? '—',
                          style: LuminaFaithDesignSystem.bodyMd.copyWith(
                            color: LuminaFaithDesignSystem.onBackground,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Color _hexColor(String hex) {
    final h = hex.replaceFirst('#', '');
    if (h.length == 6) {
      return Color(int.parse('FF$h', radix: 16));
    }
    return LuminaFaithDesignSystem.primary;
  }
}

class _StatusBadge extends StatelessWidget {
  final AppointmentStatus status;
  final String label;

  const _StatusBadge({required this.status, required this.label});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colors(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  static (Color, Color) _colors(AppointmentStatus s) => switch (s) {
    AppointmentStatus.pending => (
      const Color(0xFFFEF3C7),
      const Color(0xFF92400E),
    ),
    AppointmentStatus.confirmed => (
      const Color(0xFFDBEAFE),
      const Color(0xFF1E40AF),
    ),
    AppointmentStatus.completed => (
      const Color(0xFFDCFCE7),
      const Color(0xFF166534),
    ),
    AppointmentStatus.cancelled => (
      const Color(0xFFF3F4F6),
      const Color(0xFF6B7280),
    ),
    AppointmentStatus.rejected => (
      const Color(0xFFFEE2E2),
      const Color(0xFF991B1B),
    ),
    AppointmentStatus.absent => (
      const Color(0xFFFED7AA),
      const Color(0xFF9A3412),
    ),
  };
}

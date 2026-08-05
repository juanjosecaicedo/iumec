import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../design_system.dart';
import '../../domain/entities/attendance.dart';
import '../providers/pending_attendance_provider.dart';
import '../widgets/gradient_header.dart';

class NewAttendanceScreen extends StatefulWidget {
  final int memberId;
  final VoidCallback? onCreated;

  const NewAttendanceScreen({
    super.key,
    required this.memberId,
    this.onCreated,
  });

  @override
  State<NewAttendanceScreen> createState() => _NewAttendanceScreenState();
}

class _NewAttendanceScreenState extends State<NewAttendanceScreen> {
  void _selectType(AttendanceTargetType type) {
    context.read<PendingAttendanceProvider>().selectType(
      type,
      memberId: widget.memberId,
    );
  }

  Future<void> _registerEvent(PendingEvent event) async {
    final provider = context.read<PendingAttendanceProvider>();
    final success = await provider.register(
      memberId: widget.memberId,
      eventId: event.id,
    );
    if (!mounted) return;
    if (success) {
      widget.onCreated?.call();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Asistencia a "${event.title}" registrada.')),
      );
    } else if (provider.registerError != null) {
      _showError(provider.registerError!);
    }
  }

  Future<void> _registerService(PendingService service) async {
    final now = DateTime.now();
    final daysSinceServiceDay = (now.weekday - service.day) % 7;
    final initialDate = now.subtract(Duration(days: daysSinceServiceDay));
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now,
      locale: const Locale('es', 'CO'),
      selectableDayPredicate: (date) => date.weekday == service.day,
    );
    if (picked == null || !mounted) return;

    final provider = context.read<PendingAttendanceProvider>();
    final success = await provider.register(
      memberId: widget.memberId,
      serviceId: service.id,
      date: picked,
    );
    if (!mounted) return;
    if (success) {
      widget.onCreated?.call();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Asistencia a "${service.name}" registrada.')),
      );
    } else if (provider.registerError != null) {
      _showError(provider.registerError!);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: LuminaFaithDesignSystem.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final margin = LuminaFaithDesignSystem.getPageMargin(context);
    final provider = context.watch<PendingAttendanceProvider>();
    final isSubmitting =
        provider.registerStatus == RegisterAttendanceStatus.submitting;

    return Scaffold(
      backgroundColor: LuminaFaithDesignSystem.surfaceContainerLowest,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const GradientHeader(
                title: 'Registrar asistencia',
                subtitle: 'Elige si vas a registrar un evento o un servicio.',
                showBackButton: true,
              ),
              Transform.translate(
                offset: const Offset(0, -28),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: margin),
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(
                        LuminaFaithDesignSystem.getCardPadding(context),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionLabel('Tipo de asistencia'),
                          SegmentedButton<AttendanceTargetType>(
                            segments: const [
                              ButtonSegment(
                                value: AttendanceTargetType.event,
                                label: Text('Evento'),
                                icon: Icon(Icons.event_outlined),
                              ),
                              ButtonSegment(
                                value: AttendanceTargetType.service,
                                label: Text('Servicio'),
                                icon: Icon(Icons.groups_outlined),
                              ),
                            ],
                            selected: provider.type != null
                                ? {provider.type!}
                                : {},
                            emptySelectionAllowed: true,
                            onSelectionChanged: (s) {
                              if (s.isNotEmpty) _selectType(s.first);
                            },
                          ),
                          const SizedBox(
                            height: LuminaFaithDesignSystem.spaceSm,
                          ),
                          if (isSubmitting) ...[
                            const SizedBox(
                              height: LuminaFaithDesignSystem.spaceLg,
                            ),
                            const Center(child: CircularProgressIndicator()),
                            const SizedBox(
                              height: LuminaFaithDesignSystem.spaceLg,
                            ),
                          ] else
                            _buildList(provider),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(PendingAttendanceProvider provider) {
    if (provider.type == null) {
      return const SizedBox();
    }

    if (provider.status == PendingAttendanceStatus.loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (provider.status == PendingAttendanceStatus.error) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 40,
              color: LuminaFaithDesignSystem.secondary,
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
            Text(
              provider.error ?? 'Error al cargar la lista.',
              textAlign: TextAlign.center,
              style: LuminaFaithDesignSystem.bodyMd,
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            OutlinedButton(
              onPressed: () => _selectType(provider.type!),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    final isEvent = provider.type == AttendanceTargetType.event;
    final itemCount = isEvent
        ? provider.events.length
        : provider.services.length;

    if (itemCount == 0) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            isEvent
                ? 'No tienes eventos pendientes por registrar.'
                : 'No tienes servicios pendientes por registrar.',
            textAlign: TextAlign.center,
            style: LuminaFaithDesignSystem.bodyMd.copyWith(
              color: LuminaFaithDesignSystem.secondary,
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel(isEvent ? 'Eventos pendientes' : 'Servicios pendientes'),
        ...List.generate(itemCount, (i) {
          if (isEvent) {
            return _PendingEventTile(
              event: provider.events[i],
              onTap: () => _registerEvent(provider.events[i]),
            );
          }

          return _PendingServiceTile(
            service: provider.services[i],
            onTap: () => _registerService(provider.services[i]),
          );
        }),
      ],
    );
  }

  Widget _sectionLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: LuminaFaithDesignSystem.labelMd.copyWith(
        color: LuminaFaithDesignSystem.secondary,
      ),
    ),
  );
}

class _PendingEventTile extends StatelessWidget {
  final PendingEvent event;
  final VoidCallback onTap;
  const _PendingEventTile({required this.event, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return _PendingTile(
      icon: Icons.event_outlined,
      title: event.title,
      subtitle: event.location ?? event.category,
      onTap: onTap,
    );
  }
}

class _PendingServiceTile extends StatelessWidget {
  final PendingService service;
  final VoidCallback onTap;
  const _PendingServiceTile({required this.service, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return _PendingTile(
      icon: Icons.groups_outlined,
      title: service.name,
      subtitle:
          '${service.dayLabel} · ${service.startTime.substring(0, 5)} - '
          '${service.endTime.substring(0, 5)}',
      onTap: onTap,
    );
  }
}

class _PendingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _PendingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: LuminaFaithDesignSystem.surfaceContainerLow,
            borderRadius: BorderRadius.circular(
              LuminaFaithDesignSystem.radiusMd,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: LuminaFaithDesignSystem.primaryContainer.withValues(
                    alpha: 0.12,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: LuminaFaithDesignSystem.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: LuminaFaithDesignSystem.bodyMd.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: LuminaFaithDesignSystem.bodySm.copyWith(
                        color: LuminaFaithDesignSystem.secondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: LuminaFaithDesignSystem.secondary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import '../../design_system.dart';
import '../../domain/entities/create_volunteer_enrollment_params.dart';
import '../../domain/entities/volunteer_enrollment.dart';
import '../../domain/entities/volunteer_opportunity.dart';
import '../providers/my_volunteer_enrollments_provider.dart';
import '../providers/volunteer_opportunity_detail_provider.dart';
import '../providers/volunteering_config_provider.dart';
import '../widgets/volunteer_opportunity_card.dart';

class VolunteerOpportunityDetailScreen extends StatefulWidget {
  final int opportunityId;
  final int memberId;
  final VoidCallback? onEnrolled;

  const VolunteerOpportunityDetailScreen({
    super.key,
    required this.opportunityId,
    required this.memberId,
    this.onEnrolled,
  });

  @override
  State<VolunteerOpportunityDetailScreen> createState() =>
      _VolunteerOpportunityDetailScreenState();
}

class _VolunteerOpportunityDetailScreenState
    extends State<VolunteerOpportunityDetailScreen> {
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VolunteerOpportunityDetailProvider>().load(
        id: widget.opportunityId,
        memberId: widget.memberId,
      );
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _enroll() async {
    final provider = context.read<VolunteerOpportunityDetailProvider>();
    final notes = _notesController.text.trim();
    final success = await provider.enroll(
      CreateVolunteerEnrollmentParams(
        memberId: widget.memberId,
        volunteerOpportunityId: widget.opportunityId,
        notes: notes.isEmpty ? null : notes,
      ),
    );

    if (!mounted) return;

    if (success) {
      widget.onEnrolled?.call();
      final status = provider.createdEnrollment?.status;
      final message = switch (status) {
        VolunteerEnrollmentStatus.approved =>
          '¡Listo! Te has vinculado exitosamente.',
        VolunteerEnrollmentStatus.pending =>
          'Solicitud enviada, pendiente de aprobación.',
        VolunteerEnrollmentStatus.waitlisted =>
          'Has sido añadido a la lista de espera.',
        _ => 'Vinculación registrada.',
      };
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Vinculación registrada'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Entendido'),
            ),
          ],
        ),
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
    final provider = context.watch<VolunteerOpportunityDetailProvider>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: LuminaFaithDesignSystem.surfaceContainerLowest,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Detalle de oportunidad',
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

  Widget _buildBody(VolunteerOpportunityDetailProvider provider) {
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
                onPressed: () => context
                    .read<VolunteerOpportunityDetailProvider>()
                    .load(id: widget.opportunityId, memberId: widget.memberId),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    final o = provider.opportunity;
    if (o == null) return const SizedBox();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            o.title,
            style: LuminaFaithDesignSystem.headlineSm.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
          Wrap(
            spacing: LuminaFaithDesignSystem.spaceXs,
            runSpacing: LuminaFaithDesignSystem.spaceXs,
            children: [
              _InfoChip(
                icon: Icons.event_outlined,
                label: o.startDate != null
                    ? (o.endDate != null
                          ? '${VolunteerOpportunityCard.formatDate(o.startDate!)} - ${VolunteerOpportunityCard.formatDate(o.endDate!)}'
                          : VolunteerOpportunityCard.formatDate(o.startDate!))
                    : 'Sin fecha',
              ),
              if (o.timeCommitment != null)
                _InfoChip(icon: Icons.access_time, label: o.timeCommitment!),
              _InfoChip(
                icon: Icons.groups_outlined,
                label: o.isFull
                    ? 'Cupo lleno'
                    : '${o.spotsRemaining} de ${o.volunteersNeeded} cupos',
              ),
            ],
          ),
          if (o.requiredSkills.isNotEmpty) ...[
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            Text(
              'Habilidades requeridas',
              style: LuminaFaithDesignSystem.labelMd.copyWith(
                color: LuminaFaithDesignSystem.secondary,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: o.requiredSkills
                  .map(
                    (s) => Chip(
                      label: Text(s),
                      backgroundColor:
                          LuminaFaithDesignSystem.surfaceContainerLow,
                    ),
                  )
                  .toList(),
            ),
          ],
          if (o.description != null && o.description!.isNotEmpty) ...[
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            Text(
              'Descripción',
              style: LuminaFaithDesignSystem.labelMd.copyWith(
                color: LuminaFaithDesignSystem.secondary,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
            if (RegExp(r'<[^>]+>').hasMatch(o.description!))
              Html(
                data: o.description!,
                style: {
                  "body": Style(
                    margin: Margins.zero,
                    padding: HtmlPaddings.zero,
                    fontSize: FontSize(14.0),
                    color: LuminaFaithDesignSystem.onBackground,
                    fontFamily: 'Inter',
                  ),
                  "p": Style(
                    margin: Margins.only(bottom: 4),
                  ),
                },
              )
            else
              Text(o.description!, style: LuminaFaithDesignSystem.bodyMd),
          ],
          const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
          _EnrollSection(
            opportunity: o,
            notesController: _notesController,
            onEnroll: _enroll,
            enrolling: provider.status == DetailStatus.enrolling,
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: LuminaFaithDesignSystem.surfaceContainerLow,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: LuminaFaithDesignSystem.secondary),
          const SizedBox(width: 6),
          Text(
            label,
            style: LuminaFaithDesignSystem.bodySm.copyWith(
              color: LuminaFaithDesignSystem.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Decides the "Vincularme" button's label/enabled state by combining the
/// module config, the opportunity's capacity, and whether the member already
/// has an enrollment (here or elsewhere) — per the rules in the config
/// table. The API still validates all of this server-side as a backstop.
class _EnrollSection extends StatelessWidget {
  final VolunteerOpportunity opportunity;
  final TextEditingController notesController;
  final VoidCallback onEnroll;
  final bool enrolling;

  const _EnrollSection({
    required this.opportunity,
    required this.notesController,
    required this.onEnroll,
    required this.enrolling,
  });

  @override
  Widget build(BuildContext context) {
    final config = context.watch<VolunteeringConfigProvider>().config;
    final enrollments = context.watch<MyVolunteerEnrollmentsProvider>();

    final existing = enrollments.items
        .where((e) => e.opportunityId == opportunity.id && e.isActive)
        .toList();
    if (existing.isNotEmpty) {
      return _StatusBanner(
        icon: Icons.check_circle_outline,
        color: LuminaFaithDesignSystem.primary,
        message:
            'Ya estás vinculado a esta oportunidad: '
            '${existing.first.statusLabel}.',
      );
    }

    final requireApproval = config?.requireApproval ?? false;
    final enforceCapacity = config?.enforceCapacity ?? true;
    final allowWaitlist = config?.allowWaitlist ?? false;
    final allowMultiple = config?.allowMultipleActivePerMember ?? true;

    String? disabledReason;
    if (enforceCapacity && opportunity.isFull && !allowWaitlist) {
      disabledReason = 'Cupo lleno.';
    } else if (!allowMultiple && enrollments.hasAnyActiveEnrollment) {
      disabledReason = 'Ya estás vinculado a otra oportunidad activa.';
    }

    final willWaitlist = enforceCapacity && opportunity.isFull && allowWaitlist;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (requireApproval)
          Padding(
            padding: const EdgeInsets.only(
              bottom: LuminaFaithDesignSystem.spaceSm,
            ),
            child: _StatusBanner(
              icon: Icons.info_outline,
              color: LuminaFaithDesignSystem.secondary,
              message: 'Esta oportunidad requiere aprobación.',
            ),
          ),
        if (willWaitlist)
          Padding(
            padding: const EdgeInsets.only(
              bottom: LuminaFaithDesignSystem.spaceSm,
            ),
            child: _StatusBanner(
              icon: Icons.hourglass_empty,
              color: LuminaFaithDesignSystem.secondary,
              message: 'Sin cupo: quedarás en lista de espera.',
            ),
          ),
        TextField(
          controller: notesController,
          maxLines: 3,
          enabled: disabledReason == null,
          decoration: LuminaFaithDesignSystem.fieldDecoration(
            label: 'Notas (opcional)',
            hint: 'Cuéntanos algo más si lo deseas',
            icon: Icons.notes_outlined,
          ),
        ),
        const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
        if (disabledReason != null) ...[
          Text(
            disabledReason,
            style: LuminaFaithDesignSystem.bodySm.copyWith(
              color: LuminaFaithDesignSystem.error,
            ),
          ),
          const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
        ],
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: (disabledReason != null || enrolling) ? null : onEnroll,
            child: enrolling
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(disabledReason ?? 'Vincularme'),
          ),
        ),
      ],
    );
  }
}

class _StatusBanner extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String message;

  const _StatusBanner({
    required this.icon,
    required this.color,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: LuminaFaithDesignSystem.bodySm.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

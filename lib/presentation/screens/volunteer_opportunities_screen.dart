import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../design_system.dart';
import '../../domain/entities/volunteer_enrollment.dart';
import '../../domain/entities/volunteering_config.dart';
import '../providers/member_session_provider.dart';
import '../providers/my_volunteer_enrollments_provider.dart';
import '../providers/volunteer_opportunities_provider.dart';
import '../providers/volunteer_opportunity_detail_provider.dart';
import '../providers/volunteering_config_provider.dart';
import '../widgets/volunteer_opportunity_card.dart';
import 'volunteer_opportunity_detail_screen.dart';

class VolunteerOpportunitiesScreen extends StatefulWidget {
  const VolunteerOpportunitiesScreen({super.key});

  @override
  State<VolunteerOpportunitiesScreen> createState() =>
      _VolunteerOpportunitiesScreenState();
}

class _VolunteerOpportunitiesScreenState
    extends State<VolunteerOpportunitiesScreen> {
  int _memberId = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _memberId = context.read<MemberSessionProvider>().profile!.id;
      context.read<VolunteerOpportunitiesProvider>().loadFirst(_memberId);
      context.read<MyVolunteerEnrollmentsProvider>().loadFirst(_memberId);
    });
  }

  void _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cambiar identificación'),
        content: const Text('¿Deseas salir y buscar otro número de documento?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      context.read<VolunteerOpportunitiesProvider>().reset();
      context.read<MyVolunteerEnrollmentsProvider>().reset();
      context.read<MemberSessionProvider>().clearSession();
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<MemberSessionProvider>();
    final profile = session.profile;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: LuminaFaithDesignSystem.surfaceContainerLowest,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Voluntariado',
                style: LuminaFaithDesignSystem.headlineSm.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (profile != null)
                Text(
                  profile.fullName,
                  style: LuminaFaithDesignSystem.bodySm.copyWith(
                    color: LuminaFaithDesignSystem.secondary,
                  ),
                ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout_outlined),
              tooltip: 'Cambiar identificación',
              onPressed: _logout,
            ),
          ],
          bottom: TabBar(
            labelColor: LuminaFaithDesignSystem.primary,
            unselectedLabelColor: LuminaFaithDesignSystem.secondary,
            indicatorColor: LuminaFaithDesignSystem.primary,
            tabs: const [
              Tab(text: 'Oportunidades'),
              Tab(text: 'Mis vinculaciones'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _OpportunitiesTab(memberIdOf: () => _memberId),
            _MyEnrollmentsTab(memberIdOf: () => _memberId),
          ],
        ),
      ),
    );
  }
}

class _OpportunitiesTab extends StatefulWidget {
  final int Function() memberIdOf;
  const _OpportunitiesTab({required this.memberIdOf});

  @override
  State<_OpportunitiesTab> createState() => _OpportunitiesTabState();
}

class _OpportunitiesTabState extends State<_OpportunitiesTab> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<VolunteerOpportunitiesProvider>().loadMore(
        widget.memberIdOf(),
      );
    }
  }

  Future<void> _refresh() => context
      .read<VolunteerOpportunitiesProvider>()
      .refresh(widget.memberIdOf());

  void _openDetail(int opportunityId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MultiProvider(
          providers: [
            // Re-provide the tab-scoped singleton: routes pushed via
            // Navigator.push land in the root Navigator's overlay, which
            // sits outside the MultiProvider that wraps this tab, so it
            // wouldn't otherwise be visible to _EnrollSection.
            ChangeNotifierProvider.value(
              value: sl<MyVolunteerEnrollmentsProvider>(),
            ),
            ChangeNotifierProvider(
              create: (_) => sl<VolunteerOpportunityDetailProvider>(),
            ),
          ],
          child: VolunteerOpportunityDetailScreen(
            opportunityId: opportunityId,
            memberId: widget.memberIdOf(),
            onEnrolled: () {
              context.read<MyVolunteerEnrollmentsProvider>().refresh(
                widget.memberIdOf(),
              );
              context.read<VolunteerOpportunitiesProvider>().refresh(
                widget.memberIdOf(),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = context.watch<VolunteerOpportunitiesProvider>();

    if (list.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (list.error != null && list.items.isEmpty) {
      return _ErrorState(message: list.error!, onRetry: _refresh);
    }

    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: LuminaFaithDesignSystem.primaryContainer.withValues(
                    alpha: 0.1,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  LucideIcons.heartHandshake,
                  size: 40,
                  color: LuminaFaithDesignSystem.primary,
                ),
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
              Text(
                'No hay oportunidades disponibles',
                style: LuminaFaithDesignSystem.headlineSm.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
              Text(
                'Vuelve a revisar más tarde.',
                style: LuminaFaithDesignSystem.bodyMd.copyWith(
                  color: LuminaFaithDesignSystem.secondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
        itemCount: list.items.length + (list.hasMore ? 1 : 0),
        itemBuilder: (ctx, i) {
          if (i >= list.items.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final o = list.items[i];
          return VolunteerOpportunityCard(
            opportunity: o,
            onTap: () => _openDetail(o.id),
          );
        },
      ),
    );
  }
}

class _MyEnrollmentsTab extends StatefulWidget {
  final int Function() memberIdOf;
  const _MyEnrollmentsTab({required this.memberIdOf});

  @override
  State<_MyEnrollmentsTab> createState() => _MyEnrollmentsTabState();
}

class _MyEnrollmentsTabState extends State<_MyEnrollmentsTab> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<MyVolunteerEnrollmentsProvider>().loadMore(
        widget.memberIdOf(),
      );
    }
  }

  Future<void> _refresh() => context
      .read<MyVolunteerEnrollmentsProvider>()
      .refresh(widget.memberIdOf());

  Future<void> _cancel(VolunteerEnrollment enrollment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancelar vinculación'),
        content: const Text(
          '¿Estás seguro de que deseas cancelar esta vinculación? Esta '
          'acción no se puede deshacer.',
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

    final provider = context.read<MyVolunteerEnrollmentsProvider>();
    final success = await provider.cancel(
      id: enrollment.id,
      memberId: widget.memberIdOf(),
    );
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vinculación cancelada exitosamente.')),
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
    final list = context.watch<MyVolunteerEnrollmentsProvider>();

    if (list.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (list.error != null && list.items.isEmpty) {
      return _ErrorState(message: list.error!, onRetry: _refresh);
    }

    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: LuminaFaithDesignSystem.primaryContainer.withValues(
                    alpha: 0.1,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.assignment_outlined,
                  size: 40,
                  color: LuminaFaithDesignSystem.primary,
                ),
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
              Text(
                'Aún no tienes vinculaciones',
                style: LuminaFaithDesignSystem.headlineSm.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
              Text(
                'Explora las oportunidades disponibles para vincularte.',
                style: LuminaFaithDesignSystem.bodyMd.copyWith(
                  color: LuminaFaithDesignSystem.secondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
        itemCount: list.items.length + (list.hasMore ? 1 : 0),
        itemBuilder: (ctx, i) {
          if (i >= list.items.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final e = list.items[i];
          return _EnrollmentCard(
            enrollment: e,
            cancelling: list.cancelling,
            onCancel: () => _cancel(e),
          );
        },
      ),
    );
  }
}

class _EnrollmentCard extends StatelessWidget {
  final VolunteerEnrollment enrollment;
  final bool cancelling;
  final VoidCallback onCancel;

  const _EnrollmentCard({
    required this.enrollment,
    required this.cancelling,
    required this.onCancel,
  });

  ({bool allowed, String? reason}) _cancelWindow(VolunteeringConfig? config) {
    if (config == null || !config.allowSelfWithdrawal) {
      return (allowed: false, reason: null);
    }
    final start = enrollment.opportunity?.startDate;
    if (start == null) {
      // Can't compute the notice window without the opportunity's
      // start_date; leave it enabled and let the server's 422 (if the
      // window already passed) be the backstop.
      return (allowed: true, reason: null);
    }
    final deadline = start.subtract(
      Duration(hours: config.withdrawalNoticeHours),
    );
    if (DateTime.now().isBefore(deadline)) {
      return (allowed: true, reason: null);
    }
    return (
      allowed: false,
      reason:
          'Ya no puedes cancelar, faltan menos de '
          '${config.withdrawalNoticeHours}h para el inicio.',
    );
  }

  (Color, Color) get _statusColors => switch (enrollment.status) {
    VolunteerEnrollmentStatus.pending => (
      const Color(0xFFFEF3C7),
      const Color(0xFF92400E),
    ),
    VolunteerEnrollmentStatus.approved => (
      const Color(0xFFDBEAFE),
      const Color(0xFF1E40AF),
    ),
    VolunteerEnrollmentStatus.waitlisted => (
      const Color(0xFFEDE9FE),
      const Color(0xFF5B21B6),
    ),
    VolunteerEnrollmentStatus.completed => (
      const Color(0xFFDCFCE7),
      const Color(0xFF166534),
    ),
    VolunteerEnrollmentStatus.withdrawn => (
      const Color(0xFFF3F4F6),
      const Color(0xFF6B7280),
    ),
    VolunteerEnrollmentStatus.rejected => (
      const Color(0xFFFEE2E2),
      const Color(0xFF991B1B),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _statusColors;
    final o = enrollment.opportunity;

    return Container(
      margin: const EdgeInsets.only(bottom: LuminaFaithDesignSystem.spaceSm),
      padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
      decoration: BoxDecoration(
        color: LuminaFaithDesignSystem.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        border: Border.all(color: LuminaFaithDesignSystem.cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  o?.title ?? 'Vinculación #${enrollment.id}',
                  style: LuminaFaithDesignSystem.bodyLg.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(
                    LuminaFaithDesignSystem.radiusFull,
                  ),
                ),
                child: Text(
                  enrollment.statusLabel,
                  style: TextStyle(
                    color: fg,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (o != null) ...[
            const SizedBox(height: 8),
            Wrap(
              //mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                _InfoChip(
                  icon: Icons.groups_outlined,
                  label: '${o.volunteersNeeded} voluntarios',
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (o.requiredSkills.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: o.requiredSkills
                    .map(
                      (s) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: LuminaFaithDesignSystem.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(
                            LuminaFaithDesignSystem.radiusFull,
                          ),
                        ),
                        child: Text(
                          s,
                          style: LuminaFaithDesignSystem.bodySm.copyWith(
                            fontSize: 11,
                            color: LuminaFaithDesignSystem.secondary,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
          if (enrollment.rejectionReason != null) ...[
            const SizedBox(height: 6),
            Text(
              enrollment.rejectionReason!,
              style: LuminaFaithDesignSystem.bodySm.copyWith(
                color: LuminaFaithDesignSystem.error,
              ),
            ),
          ],
          if (enrollment.notes != null && enrollment.notes!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              enrollment.notes!,
              style: LuminaFaithDesignSystem.bodySm.copyWith(
                color: LuminaFaithDesignSystem.secondary,
              ),
            ),
          ],
          if (enrollment.isCancellable) ...[
            const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
            Builder(
              builder: (context) {
                final config = context
                    .watch<VolunteeringConfigProvider>()
                    .config;
                if (config == null || !config.allowSelfWithdrawal) {
                  return const SizedBox.shrink();
                }
                final window = _cancelWindow(config);
                if (!window.allowed) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: LuminaFaithDesignSystem.warningContainer.withAlpha(
                        50,
                      ),
                      borderRadius: BorderRadius.circular(
                        LuminaFaithDesignSystem.radiusDefault,
                      ),
                    ),
                    child: Text(
                      window.reason ?? '',
                      style: LuminaFaithDesignSystem.bodySm.copyWith(
                        color: LuminaFaithDesignSystem.warning,
                        fontSize: 12,
                      ),
                    ),
                  );
                }
                return SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: LuminaFaithDesignSystem.error,
                      side: const BorderSide(
                        color: LuminaFaithDesignSystem.error,
                        width: 1.5,
                      ),
                    ),
                    onPressed: cancelling ? null : onCancel,
                    child: Text(cancelling ? 'Cancelando...' : 'Cancelar'),
                  ),
                );
              },
            ),
          ],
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
          Icon(icon, size: 11, color: LuminaFaithDesignSystem.secondary),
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

class _ErrorState extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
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
                color: LuminaFaithDesignSystem.secondary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_outlined,
                size: 32,
                color: LuminaFaithDesignSystem.secondary,
              ),
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: LuminaFaithDesignSystem.bodyMd,
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            OutlinedButton(onPressed: onRetry, child: const Text('Reintentar')),
          ],
        ),
      ),
    );
  }
}

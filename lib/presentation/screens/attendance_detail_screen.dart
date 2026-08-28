import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import '../../design_system.dart';
import '../../domain/entities/attendance.dart';
import '../providers/attendance_detail_provider.dart';
import '../widgets/attendance_card.dart';

class AttendanceDetailScreen extends StatefulWidget {
  final int attendanceId;
  final int memberId;

  const AttendanceDetailScreen({
    super.key,
    required this.attendanceId,
    required this.memberId,
  });

  @override
  State<AttendanceDetailScreen> createState() =>
      _AttendanceDetailScreenState();
}

class _AttendanceDetailScreenState extends State<AttendanceDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AttendanceDetailProvider>().load(
        id: widget.attendanceId,
        memberId: widget.memberId,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AttendanceDetailProvider>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: LuminaFaithDesignSystem.surfaceContainerLowest,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Detalle de asistencia',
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

  Widget _buildBody(AttendanceDetailProvider provider) {
    if (provider.status == AttendanceDetailStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.status == AttendanceDetailStatus.error) {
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
                onPressed: () => context.read<AttendanceDetailProvider>().load(
                  id: widget.attendanceId,
                  memberId: widget.memberId,
                ),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    final a = provider.attendance;
    if (a == null) return const SizedBox();

    final isEvent = a.type == AttendanceTargetType.event;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HeroSummary(attendance: a),
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          _InfoSection(
            title: 'Información general',
            children: [
              _InfoRow(
                icon: Icons.calendar_today_outlined,
                label: 'Fecha',
                value: AttendanceCard.formatDate(a.date),
              ),
              _InfoRow(
                icon: isEvent ? Icons.event_outlined : Icons.groups_outlined,
                label: 'Tipo',
                value: isEvent ? 'Evento' : 'Servicio',
              ),
              if ((a.event?.description ?? a.service?.description) != null)
                _InfoRow(
                  icon: Icons.info_outline,
                  label: 'Descripción',
                  value: a.event?.description ?? a.service?.description ?? '—',
                ),
            ],
          ),
          const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
        ],
      ),
    );
  }
}

class _HeroSummary extends StatelessWidget {
  final Attendance attendance;
  const _HeroSummary({required this.attendance});

  @override
  Widget build(BuildContext context) {
    const color = LuminaFaithDesignSystem.primary;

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
      child: Row(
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
            child: Icon(
              attendance.type == AttendanceTargetType.event
                  ? Icons.event_outlined
                  : Icons.groups_outlined,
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
                  attendance.title,
                  style: LuminaFaithDesignSystem.headlineSm.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  AttendanceCard.formatDate(attendance.date),
                  style: LuminaFaithDesignSystem.bodySm.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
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

  const _InfoRow({required this.icon, required this.label, this.value});

  bool get _containsHtml {
    if (value == null) return false;
    return RegExp(r'<[^>]+>').hasMatch(value!);
  }

  @override
  Widget build(BuildContext context) {
    final val = value ?? '—';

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
            child: Icon(icon, size: 15, color: LuminaFaithDesignSystem.secondary),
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
                if (_containsHtml)
                  Html(
                    data: val,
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
                  Text(
                    val,
                    style: LuminaFaithDesignSystem.bodyMd.copyWith(
                      color: LuminaFaithDesignSystem.onBackground,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

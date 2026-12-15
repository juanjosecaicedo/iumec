import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/spiritual_profile.dart';
import 'spiritual_breakdown_section.dart';
import 'spiritual_milestone_row.dart';

/// The member's points and their steps of faith as a checklist: done steps
/// with a check, pending ones in gray, the daily challenge accuracy as a bar,
/// and where the points come from.
class SpiritualProfileCard extends StatelessWidget {
  final SpiritualProfile profile;
  const SpiritualProfileCard({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final m = profile.milestones;
    final accuracy = profile.challengeAccuracy;
    final teams = m.teams.where((t) => t.trim().isNotEmpty).join(' · ');

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusXl - 4),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Semantics(
            label: '${profile.score} ${context.tr('puntos')}',
            excludeSemantics: true,
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: cs.onSurface, width: 2)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('${profile.score}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: cs.onSurface)),
                Text(context.tr('puntos'), style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
              ]),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.tr('Perfil espiritual'),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: cs.onSurface)),
              const SizedBox(height: 4),
              Text(context.tr('Tus pasos de fe y tu participación en la iglesia.'),
                  style: TextStyle(fontSize: 13, height: 1.4, color: cs.onSurfaceVariant)),
            ]),
          ),
        ]),
        const SizedBox(height: 10),
        SpiritualMilestoneRow(
          done: m.madeDecision,
          title: context.tr('Decisión de fe'),
          detail: m.madeDecision ? m.decisionDate : context.tr('Aún no registrada · habla con tu pastor'),
        ),
        SpiritualMilestoneRow(
          done: m.baptized,
          title: context.tr('Bautizado'),
          detail: m.baptized ? m.baptismDate : context.tr('Aún no registrado'),
        ),
        if (m.teamsCount > 0)
          SpiritualMilestoneRow(
            done: true,
            title: '${context.tr('Sirves en')} ${m.teamsCount} ${context.tr(m.teamsCount == 1 ? 'equipo' : 'equipos')}',
            detail: teams.isEmpty ? null : teams,
          ),
        if (m.isPastor) SpiritualMilestoneRow(done: true, title: context.tr('Pastor')),
        SpiritualMilestoneRow.progress(
          title: context.tr('Reto diario'),
          value: accuracy,
          detail: accuracy == null
              ? context.tr('Responde más retos para ver tu porcentaje')
              : context.tr('de respuestas correctas'),
          isLast: true,
        ),
        if (profile.breakdown.isNotEmpty) SpiritualBreakdownSection(breakdown: profile.breakdown),
      ]),
    );
  }
}

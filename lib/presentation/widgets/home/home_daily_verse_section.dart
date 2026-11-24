import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../daily_verse/daily_verse_story_screen.dart';
import '../../daily_verse/submit_daily_verse_screen.dart';
import '../../../domain/entities/daily_verse_my_assignment.dart';
import '../../providers/daily_verse_provider.dart';
import '../../providers/member_session_provider.dart';
import '../daily_verse/daily_verse_home_card.dart';
import '../daily_verse/my_daily_verses_link.dart';

class HomeDailyVerseSection extends StatefulWidget {
  const HomeDailyVerseSection({super.key});

  @override
  State<HomeDailyVerseSection> createState() => _HomeDailyVerseSectionState();
}

class _HomeDailyVerseSectionState extends State<HomeDailyVerseSection> {
  int? _lastMemberId;
  String? _lastDocNumber;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final member = context.watch<MemberSessionProvider>().profile;
    if (member?.id != _lastMemberId || member?.documentNumber != _lastDocNumber) {
      _lastMemberId = member?.id;
      _lastDocNumber = member?.documentNumber;
      if (member != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            context.read<DailyVerseProvider>().checkMyAssignment(
              churchId: member.churchId,
              memberId: member.id,
              documentNumber: member.documentNumber,
            );
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dailyVerseProvider = context.watch<DailyVerseProvider>();
    if (dailyVerseProvider.isOptedOut) return const SizedBox.shrink();
    final member = context.watch<MemberSessionProvider>().profile;

    final hasAssignment = dailyVerseProvider.hasActiveAssignment;
    final assignment = dailyVerseProvider.activeAssignment;
    final config = dailyVerseProvider.myAssignment?.config ?? const DailyVerseConfig();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasAssignment && assignment != null) ...[
          _buildAssignmentCard(context, assignment, config, member),
          const SizedBox(height: 12),
        ],
        DailyVerseHomeCard(
          today: dailyVerseProvider.today,
          isLoading: dailyVerseProvider.loading,
          error: dailyVerseProvider.error,
          onRetry: () {
            final prov = context.read<DailyVerseProvider>();
            prov.loadToday(
              churchId: member?.churchId,
              memberId: member?.id,
              documentNumber: member?.documentNumber,
              forceRefresh: true,
            );
            prov.checkMyAssignment(
              churchId: member?.churchId,
              memberId: member?.id,
              documentNumber: member?.documentNumber,
            );
          },
          onOpenStory: (today) {
            if (!today.hasVerse) return;
            Navigator.of(context, rootNavigator: true).push(
              MaterialPageRoute<void>(
                fullscreenDialog: true,
                builder: (_) => DailyVerseStoryScreen(
                  today: today,
                  memberId: member?.id,
                  documentNumber: member?.documentNumber,
                  churchId: member?.churchId,
                ),
              ),
            );
          },
        ),
        if (member != null) ...[
          const SizedBox(height: 10),
          const MyDailyVersesLink(),
        ],
      ],
    );
  }

  Widget _buildAssignmentCard(
    BuildContext context,
    DailyVerseMyAssignment assignment,
    DailyVerseConfig config,
    dynamic member,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isNotified = assignment.isNotified;
    final provider = context.read<DailyVerseProvider>();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: cs.surfaceContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isNotified ? LucideIcons.bell : LucideIcons.bookOpen,
                  size: 20,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isNotified
                          ? 'Invitación de Versículo Diario'
                          : 'Tu asignación de Versículo Diario',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    Text(
                      'Programado para: ${assignment.assignedDate}',
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onSurface.withAlpha(160),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isNotified ? cs.surfaceContainer : cs.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  assignment.statusLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isNotified ? cs.onSurfaceVariant : cs.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            isNotified
                ? 'Has sido designado(a) para bendecir a la congregación compartiendo el versículo diario. ¿Deseas aceptar la invitación?'
                : assignment.existingVerse != null
                    ? 'Ya has enviado un versículo. Puedes revisar o actualizar el contenido antes de la fecha programada.'
                    : 'Prepara tu versículo bíblico y video devocional para publicarlo en la fecha programada.',
            style: const TextStyle(fontSize: 13, height: 1.3),
          ),
          if (assignment.isChangesRequested &&
              assignment.changesRequestedReason != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: cs.surfaceContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(LucideIcons.alertTriangle, size: 16, color: cs.onSurface),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Ajustes solicitados: ${assignment.changesRequestedReason}',
                      style: TextStyle(fontSize: 12, color: cs.onSurface),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (isNotified)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Rechazar invitación'),
                          content: const Text(
                            '¿Seguro que no puedes participar en esta fecha? El equipo será notificado para reasignarla.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(false),
                              child: const Text('Cancelar'),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: cs.error,
                                foregroundColor: cs.onError,
                              ),
                              onPressed: () => Navigator.of(ctx).pop(true),
                              child: const Text('Rechazar'),
                            ),
                          ],
                        ),
                      );

                      if (confirmed == true && context.mounted) {
                        await provider.respondMyAssignment(
                          decision: 'reject',
                          churchId: member?.churchId,
                          memberId: member?.id,
                          documentNumber: member?.documentNumber,
                        );
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      side: BorderSide(color: cs.outline),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('No puedo', style: TextStyle(fontSize: 13)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: () async {
                      await provider.respondMyAssignment(
                        decision: 'accept',
                        churchId: member?.churchId,
                        memberId: member?.id,
                        documentNumber: member?.documentNumber,
                      );
                    },
                    icon: const Icon(LucideIcons.check, size: 16),
                    label: const Text('Aceptar invitación', style: TextStyle(fontSize: 13)),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            )
          else
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute<bool>(
                      builder: (_) => SubmitDailyVerseScreen(
                        assignment: assignment,
                        config: config,
                      ),
                    ),
                  );
                },
                icon: Icon(
                  assignment.existingVerse != null ? LucideIcons.edit3 : LucideIcons.plusCircle,
                  size: 16,
                ),
                label: Text(
                  assignment.existingVerse != null
                      ? 'Editar mi versículo'
                      : 'Subir mi versículo diario',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

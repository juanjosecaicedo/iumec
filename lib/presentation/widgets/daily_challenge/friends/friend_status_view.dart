import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../game/challenge_game_card.dart';
import 'friend_banner.dart';

/// A challenge waiting for approval or cancelled.
class FriendStatusView extends StatelessWidget {
  final FriendChallengeDetail detail;

  const FriendStatusView({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final d = detail;
    final cancelled = d.stage == FriendStage.cancelled;
    final reason = switch (d.summary.cancelReason) {
      'not_enough' => context.tr('No se juntaron al menos 2 equipos o jugadores para competir.'),
      'creator' => context.tr('Quien lo creó lo canceló.'),
      'not_approved' => context.tr('El equipo de la iglesia no lo aprobó a tiempo.'),
      'admin' || 'reported' => context.tr('El equipo de la iglesia lo canceló.'),
      _ => context.tr('El reto no se jugará.'),
    };

    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 28), children: [
      FriendBanner(challenge: d.summary),
      const SizedBox(height: 16),
      ChallengeGameCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            context.tr(cancelled ? 'Reto cancelado' : 'Esperando aprobación'),
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: cancelled ? cs.error : cs.onSurface),
          ),
          const SizedBox(height: 6),
          Text(
            cancelled ? reason : context.tr('El equipo de la iglesia revisa los retos antes de enviar las invitaciones. Te avisaremos.'),
            style: TextStyle(fontSize: 14, height: 1.45, color: cs.onSurfaceVariant),
          ),
        ]),
      ),
    ]);
  }
}

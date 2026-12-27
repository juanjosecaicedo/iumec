import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../challenge_labels.dart';
import 'friend_labels.dart';
import 'friend_layout.dart';
import 'friend_preview.dart';

/// A challenge waiting for approval or cancelled.
class FriendStatusView extends StatelessWidget {
  final FriendChallengeDetail detail;

  const FriendStatusView({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final d = detail;
    final cancelled = d.stage == FriendStage.cancelled;
    final reason = switch (d.summary.cancelReason) {
      'not_enough' => 'No se juntaron al menos 2 equipos o jugadores para competir.',
      'creator' => 'Quien lo creó lo canceló.',
      'not_approved' => 'El equipo de la iglesia no lo aprobó a tiempo.',
      'admin' || 'reported' => 'El equipo de la iglesia lo canceló.',
      _ => 'El reto no se jugará.',
    };
    final text = cancelled ? reason : 'El equipo de la iglesia revisa los retos antes de enviar las invitaciones. Te avisaremos.';

    return FriendLayout(
      detail: d,
      height: 262,
      scene: (wide) => FriendPreview(
        cover: d.summary.cover,
        name: d.summary.name,
        detail: '${FriendLabels.format(context, d.summary)} · ${ChallengeLabels.span(context, d.summary.startsOn, d.summary.endsOn)}',
        wide: wide,
      ),
      panel: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(context.tr(cancelled ? 'Reto cancelado' : 'Esperando aprobación'), style: GamePalette.title(20, color: c.ink)),
        const SizedBox(height: 6),
        Text(context.tr(text), style: GamePalette.text(16, height: 1.5, color: c.muted)),
      ]),
    );
  }
}

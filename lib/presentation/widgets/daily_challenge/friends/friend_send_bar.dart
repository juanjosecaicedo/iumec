import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../games/stage/game_button.dart';
import 'friend_labels.dart';

/// "Crear reto y enviar 2 invitaciones", always in sight below the search.
class FriendSendBar extends StatelessWidget {
  final int total;
  final bool creating;
  final bool busy;
  final Color tone;
  final VoidCallback onSend;

  const FriendSendBar({super.key, required this.total, required this.creating, required this.busy, required this.tone, required this.onSend});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final label = creating
        ? switch (total) { 0 => 'Crear reto', 1 => 'Crear reto y enviar 1 invitación', _ => 'Crear reto y enviar {n} invitaciones' }
        : (total == 1 ? 'Enviar 1 invitación' : 'Enviar {n} invitaciones');
    return Material(
      color: c.panel,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 14),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              GameButton(
                label: busy ? context.tr('Enviando…') : FriendLabels.t(context, label, {'n': total}),
                color: tone,
                textColor: Colors.white,
                height: 58,
                radius: 18,
                fontSize: 17,
                weight: FontWeight.w800,
                onPressed: busy || (!creating && total == 0) ? null : onSend,
              ),
              const SizedBox(height: 8),
              Text(
                context.tr('Les llega un push y un email. Nadie entra sin aceptar.'),
                textAlign: TextAlign.center,
                style: GamePalette.text(13, color: c.muted),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

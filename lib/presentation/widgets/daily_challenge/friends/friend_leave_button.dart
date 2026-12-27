import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../../providers/friend_challenge_provider.dart';
import 'friend_pane_scope.dart';

/// "Salir del reto" (or, for whoever created it, "Cancelar el reto"), after confirming.
class FriendLeaveButton extends StatelessWidget {
  final FriendChallengeDetail detail;

  const FriendLeaveButton({super.key, required this.detail});

  Future<void> _confirm(BuildContext context) async {
    final cancel = detail.can.cancel;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr(cancel ? '¿Cancelar el reto?' : '¿Salir del reto?')),
        content: Text(ctx.tr(cancel
            ? 'El reto no se jugará y les avisaremos a quienes invitaste.'
            : 'Dejarás tu equipo. Puedes volver si te invitan de nuevo antes de que empiece.')),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(ctx.tr('No'))),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(ctx.tr(cancel ? 'Cancelar reto' : 'Salir'))),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    final provider = context.read<FriendChallengeProvider>();
    final ok = await provider.leave();
    if (!context.mounted) return;
    if (ok) {
      if (!FriendPaneScope.close(context)) Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr(provider.actionError ?? ''))));
    }
  }

  @override
  Widget build(BuildContext context) {

    return Center(
      child: TextButton(
        onPressed: () => _confirm(context),
        style: TextButton.styleFrom(
          foregroundColor: GamePalette.of(context).wrong,
          minimumSize: const Size(0, 44),
          textStyle: GamePalette.text(15, weight: FontWeight.w700),
        ),
        child: Text(context.tr(detail.can.cancel ? 'Cancelar el reto' : 'Salir del reto')),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../../providers/friend_challenge_provider.dart';

/// The challenge's "more" menu: report an offensive challenge or team name.
class FriendChallengeMenu extends StatelessWidget {
  final FriendChallengeDetail detail;

  const FriendChallengeMenu({super.key, required this.detail});

  Future<void> _report(BuildContext context, int? teamId) async {
    final provider = context.read<FriendChallengeProvider>();
    final ok = await provider.report(teamId: teamId);
    if (!context.mounted) return;
    final text = ok ? context.tr('Gracias. El equipo de la iglesia lo revisará.') : context.tr(provider.actionError ?? '');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final rivals = detail.teams.where((t) => !t.isMine).toList();
    if (detail.isCreator && rivals.isEmpty) return const SizedBox.shrink();

    return PopupMenuButton<int>(
      tooltip: context.tr('Más opciones'),
      iconColor: Colors.white,
      onSelected: (id) => _report(context, id == 0 ? null : id),
      itemBuilder: (ctx) => [
        if (!detail.isCreator) PopupMenuItem(value: 0, child: Text(ctx.tr('Reportar el nombre del reto'))),
        for (final t in rivals)
          PopupMenuItem(value: t.id, child: Text(ctx.tr('Reportar el nombre de {team}').replaceAll('{team}', t.name))),
      ],
    );
  }
}

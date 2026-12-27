import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../games/stage/game_fit.dart';
import 'friend_invite_plan.dart';
import 'friend_labels.dart';
import 'friend_seats.dart';

/// The places of the team filling up, or the rival captains.
class FriendInviteScene extends StatelessWidget {
  final FriendInvitePlan plan;
  final bool rivals;

  const FriendInviteScene({super.key, required this.plan, required this.rivals});

  @override
  Widget build(BuildContext context) {
    final seats = rivals ? plan.rivalSeats : plan.teamSeats;
    final title = rivals ? context.tr('Equipos rivales') : (plan.isTeams ? plan.teamName : context.tr('Participantes'));
    final count = rivals
        ? FriendLabels.t(context, seats.length == 1 ? '1 capitán' : '{n} capitanes', {'n': seats.length})
        : FriendLabels.t(context, '{done} de {total}', {'done': seats.length, 'total': plan.limit});

    return GameFit(
      width: 360,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
          Text(title, textAlign: TextAlign.center, style: GamePalette.title(20, color: Colors.white)),
          Text(count, style: GamePalette.text(14, weight: FontWeight.w700, color: Colors.white)),
        ]),
        const SizedBox(height: 10),
        // Any number of rivals can come: there is always room for more.
        FriendSeats(seats: seats, size: rivals ? math.max(5, seats.length + 1) : plan.limit, seatSize: 50, ink: Colors.white),
      ]),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../providers/member_session_provider.dart';
import '../../games/art/game_svg.dart';
import '../../games/art/pin_art.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../../member_avatar/member_avatar_view.dart';

/// Where the member is on the map, with their picture. It hops when it sets
/// off.
class WsMapPin extends StatelessWidget {
  final bool walking;

  const WsMapPin({super.key, required this.walking});

  @override
  Widget build(BuildContext context) {
    final me = context.watch<MemberSessionProvider>().profile;
    return Semantics(
      label: context.tr('Tú estás aquí'),
      excludeSemantics: true,
      child: IgnorePointer(
        child: GameAnimated(
          GameMove.hop,
          play: walking,
          child: SizedBox.fromSize(
            size: pinGrid,
            child: Stack(children: [
              GameSvg([(d: pinPath, color: GamePalette.of(context).ink, stroke: 0, opacity: 1)], viewBox: pinGrid, width: pinGrid.width, height: pinGrid.height),
              Positioned(
                left: 7,
                top: 6,
                child: MemberAvatarView(name: me?.fullName ?? '', url: me?.avatarUrl, size: 34, background: GamePalette.teal, foreground: Colors.white),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

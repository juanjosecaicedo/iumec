import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../../providers/member_session_provider.dart';
import '../../member_avatar/member_avatar_view.dart';
import '../friends/friend_labels.dart';
import 'hub_card.dart';

/// Friend challenges: a new invitation, the one running or, with none, the
/// call to start one.
class HubFriendsCard extends StatelessWidget {
  final FriendsProgress progress;
  final VoidCallback onTap;

  const HubFriendsCard({super.key, required this.progress, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final f = progress.featured;
    final invited = progress.featuredIsInvitation;
    final text = f == null
        ? context.tr('Arma tu equipo y compitan con las preguntas del reto')
        : invited
            ? FriendLabels.t(context, '{who} te invita · empieza el {date}', {'who': f.invitedBy ?? '', 'date': FriendLabels.day(context, f.startsOn)})
            : FriendLabels.status(context, f);

    return HubCard(
      color: GamePalette.rust,
      onTap: onTap,
      child: Row(children: [
        const _Faces(),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (invited) Text(context.tr('Invitación nueva'), style: GamePalette.text(13, weight: FontWeight.w700, color: GamePalette.goldPale)),
            Text(f?.name ?? context.tr('Reta a tus amigos'), maxLines: 1, overflow: TextOverflow.ellipsis,
                style: GamePalette.text(17, weight: FontWeight.w700, color: Colors.white)),
            Text(text, maxLines: 2, overflow: TextOverflow.ellipsis, style: GamePalette.text(13, height: 18 / 13, color: Colors.white)),
          ]),
        ),
        const Icon(Icons.chevron_right_rounded, size: 24, color: Colors.white),
      ]),
    );
  }
}

/// The member beside a rival still to be found.
class _Faces extends StatelessWidget {
  const _Faces();

  @override
  Widget build(BuildContext context) {
    final me = context.watch<MemberSessionProvider>().profile;
    Widget ring(Widget child, [Color? fill]) => Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: fill ?? Colors.white, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
          child: child,
        );
    return SizedBox(
      width: 76,
      height: 44,
      child: Stack(children: [
        ring(MemberAvatarView(name: me?.fullName ?? '', url: me?.avatarUrl, size: 38, background: GamePalette.teal, foreground: Colors.white)),
        Positioned(
          left: 32,
          child: ring(Text('?', textScaler: TextScaler.noScaling, style: GamePalette.text(20, weight: FontWeight.w800, color: Colors.white)), GamePalette.podiumBlue),
        ),
      ]),
    );
  }
}

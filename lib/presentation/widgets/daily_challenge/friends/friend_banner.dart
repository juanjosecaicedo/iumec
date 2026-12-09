import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/friend_challenge.dart';
import 'friend_cover.dart';
import 'friend_labels.dart';

/// The challenge's cover as a banner: format and scope, name and dates over it.
class FriendBanner extends StatelessWidget {
  final FriendChallengeSummary challenge;

  const FriendBanner({super.key, required this.challenge});

  @override
  Widget build(BuildContext context) {
    final c = challenge;
    const ink = TextStyle(color: Colors.white);

    return FriendCover(
      cover: c.cover,
      width: double.infinity,
      height: 170,
      radius: 20,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children: [
          Text('${FriendLabels.format(context, c)} · ${FriendLabels.scope(context, c)}',
              style: ink.copyWith(fontSize: 12, fontWeight: FontWeight.w600)),
          Text(c.name, style: ink.copyWith(fontSize: 24, fontWeight: FontWeight.w800, height: 1.2)),
          Text(
            '${FriendLabels.range(context, c.startsOn, c.endsOn)} · ${FriendLabels.t(context, '{n} días', {'n': c.days})}',
            style: ink.copyWith(fontSize: 14),
          ),
        ]),
      ),
    );
  }
}

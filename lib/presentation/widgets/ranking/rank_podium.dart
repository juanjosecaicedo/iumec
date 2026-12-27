import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import 'rank_models.dart';
import 'rank_podium_step.dart';
import 'rank_skin.dart';

/// The first three places on their steps: the third comes up first, then the
/// second and the first at the end, each time [playId] changes.
class RankPodium extends StatelessWidget {
  final RankSkin skin;
  final List<RankEntry> podium;
  final Object playId;
  final double scale;

  /// Other colors and lower steps, for a friend challenge.
  final PodiumDress? dress;

  const RankPodium({super.key, required this.skin, required this.podium, required this.playId, this.scale = 1, this.dress});

  @override
  Widget build(BuildContext context) => Semantics(
        label: context.tr('Podio'),
        container: true,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (final rank in const [2, 1, 3])
            Expanded(
              child: RankPodiumStep(rank: rank, entry: podium.where((e) => e.rank == rank).firstOrNull, skin: skin, playId: playId, scale: scale, dress: dress),
            ),
        ]),
      );
}

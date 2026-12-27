import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/daily_challenge_league.dart';
import 'badge_cell.dart';
import 'badge_dialog.dart';

/// Every badge, three to a row on phones and more where they fit.
class BadgesGrid extends StatelessWidget {
  final List<ChallengeBadge> badges;

  const BadgesGrid({super.key, required this.badges});

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final columns = (box.maxWidth / 150).floor().clamp(3, 4);
        final width = (box.maxWidth - 6 * (columns - 1)) / columns;
        return Wrap(spacing: 6, runSpacing: 8, children: [
          for (final badge in badges)
            SizedBox(width: width, child: BadgeCell(badge: badge, onTap: () => showBadge(context, badge))),
        ]);
      });
}

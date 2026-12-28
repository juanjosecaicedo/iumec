import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../member_avatar/member_avatar_view.dart';
import 'rank_models.dart';
import 'rank_skin.dart';

final NumberFormat _figures = NumberFormat('#,##0', 'es_CO');

/// Points or stars with thousands separators: 1.240.
String rankFigure(int value) => _figures.format(value);

/// One member in the list: place, picture, name with their church or streak,
/// and points or stars. The member's own row is filled with the game's color.
class RankRow extends StatelessWidget {
  final RankEntry entry;
  final int place;
  final int value;
  final RankSkin skin;
  final Color tone;

  const RankRow({super.key, required this.entry, required this.place, required this.value, required this.skin, required this.tone});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final me = entry.isMe;
    final ink = me ? Colors.white : c.ink;
    final name = me ? context.tr('Tú') : entry.name;
    final detail = entry.detail;
    final unit = skin.isWords ? '★' : context.tr('pts');
    return Semantics(
      label: '${context.tr('Puesto')} ${entry.rank}, $name, ${entry.value} $unit',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.only(left: 10, right: 14),
        decoration: BoxDecoration(color: me ? skin.mine : c.panel, borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          SizedBox(
            width: 34,
            child: FittedBox(fit: BoxFit.scaleDown, child: Text('$place', style: GamePalette.text(15, weight: FontWeight.w700, color: ink))),
          ),
          const SizedBox(width: 10),
          MemberAvatarView(name: entry.name, initials: entry.initials, url: entry.url, size: 40, background: tone, foreground: Colors.white, ringColor: tone),
          const SizedBox(width: 10),
          Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: GamePalette.text(15, weight: FontWeight.w700, color: ink)),
              if (detail != null)
                Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: GamePalette.text(12, color: me ? Colors.white : c.muted)),
            ]),
          ),
          const SizedBox(width: 8),
          if (skin.isWords) const Padding(padding: EdgeInsets.only(right: 4), child: Icon(Icons.star_rounded, size: 17, color: GamePalette.star)),
          Text(rankFigure(value), style: GamePalette.text(15, weight: FontWeight.w700, color: ink).copyWith(fontFeatures: GamePalette.tabular)),
        ]),
      ),
    );
  }
}

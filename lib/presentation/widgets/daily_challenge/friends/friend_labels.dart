import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';

/// Texts shared by the friend challenge screens.
class FriendLabels {
  const FriendLabels._();

  static String t(BuildContext context, String text, [Map<String, Object> words = const {}]) {
    var out = context.tr(text);
    words.forEach((k, v) => out = out.replaceAll('{$k}', '$v'));
    return out;
  }

  static String format(BuildContext context, FriendChallengeSummary c) =>
      c.isTeams ? context.tr('Equipos contra equipos') : context.tr('Todos contra todos');

  static String scope(BuildContext context, FriendChallengeSummary c) => c.network ? context.tr('Toda la red') : context.tr('Mi iglesia');

  static String range(BuildContext context, DateTime from, DateTime to) {
    final m = MaterialLocalizations.of(context);
    return '${m.formatShortMonthDay(from)} – ${m.formatShortMonthDay(to)}';
  }

  static String day(BuildContext context, DateTime d) => MaterialLocalizations.of(context).formatMediumDate(d);

  /// "Equipos · Toda la red · 3 equipos"
  static String meta(BuildContext context, FriendChallengeSummary c) => [
        c.isTeams ? context.tr('Equipos') : context.tr('Todos contra todos'),
        scope(context, c),
        c.isTeams ? t(context, '{n} equipos', {'n': c.teamsCount ?? 0}) : t(context, '{n} personas', {'n': c.playersCount}),
      ].join(' · ');

  /// Where the member stands in a challenge they play.
  static String status(BuildContext context, FriendChallengeSummary c) => switch (c.stage) {
        FriendStage.pending => context.tr('Esperando aprobación'),
        FriendStage.lobby => t(context, 'Armando equipos · empieza en {n} días', {'n': c.daysToStart ?? 0}),
        FriendStage.active when c.myRank != null =>
          t(context, c.isTeams ? 'En curso · tu equipo va {r}.º' : 'En curso · vas {r}.º', {'r': c.myRank!}),
        FriendStage.active => context.tr('En curso'),
        FriendStage.finished => c.iWon ? context.tr(c.isTeams ? 'Terminó · ganó tu equipo' : 'Terminó · ganaste') : context.tr('Terminó'),
        FriendStage.cancelled => context.tr('Cancelado'),
      };

  /// Last name initial style: "AP" from "Ana P.".
  static String initials(String name) =>
      name.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).take(2).map((w) => w.substring(0, 1).toUpperCase()).join();

  static String points(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1).replaceAll('.', ',');
}

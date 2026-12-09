import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_competition.dart';

/// Texts shared by the competition screens.
class CompetitionLabels {
  const CompetitionLabels._();

  /// "iglesia" or "célula".
  static String unit(BuildContext context, ChallengeCompetition c) =>
      c.betweenChurches ? context.tr('iglesia') : context.tr('célula');

  /// "Reto diario · Entre iglesias"
  static String kicker(BuildContext context, ChallengeCompetition c) =>
      '${context.tr('Reto diario')} · ${c.betweenChurches ? context.tr('Entre iglesias') : context.tr('Entre células')}';

  /// "16 dic – 22 dic"
  static String range(BuildContext context, DateTime? from, DateTime? to) {
    if (from == null || to == null) return '';
    final m = MaterialLocalizations.of(context);
    return '${m.formatShortMonthDay(from)} – ${m.formatShortMonthDay(to)}';
  }

  static String stage(BuildContext context, CompetitionStage stage) => switch (stage) {
        CompetitionStage.applications => context.tr('Postulación'),
        CompetitionStage.voting => context.tr('Votación'),
        CompetitionStage.scheduled => context.tr('Por empezar'),
        CompetitionStage.active => context.tr('En curso'),
        CompetitionStage.finished => context.tr('Finalizada'),
      };

  /// "Cierra en 1 d 4 h" until the end of [day].
  static String closesIn(BuildContext context, DateTime? day) {
    if (day == null) return '';
    final left = DateTime(day.year, day.month, day.day + 1).difference(DateTime.now());
    if (left.isNegative) return context.tr('Cerrada');
    final text = left.inDays > 0 ? '${left.inDays} d ${left.inHours % 24} h' : '${left.inHours} h ${left.inMinutes % 60} min';
    return context.tr('Cierra en {t}').replaceAll('{t}', text);
  }

  /// First letters of the first two words of [name].
  static String initials(String name) => name
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w.substring(0, 1).toUpperCase())
      .join();

  static String n(BuildContext context, String text, num value) => context.tr(text).replaceAll('{n}', '$value');
}

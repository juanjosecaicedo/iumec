import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_ranking.dart';

final NumberFormat _points = NumberFormat('#,##0', 'es_CO');

/// Points with thousands separators: 1.240.
String challengeRankPoints(int points) => _points.format(points);

/// What a row shows under the name: the church in the network ranking, the
/// streak in the church's own.
String challengeRankDetail(BuildContext context, DailyChallengeRankingEntry entry) =>
    entry.churchName ?? context.tr('Racha {n} días').replaceAll('{n}', '${entry.currentStreak}');

/// When the period on screen starts over, or null for all time.
String? challengeRankResets(BuildContext context, String period) => switch (period) {
      'week' => context.tr('Se reinicia el lunes'),
      'month' => context.tr('Se reinicia el día 1'),
      _ => null,
    };

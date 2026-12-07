import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/daily_challenge_groups.dart';
import '../../domain/entities/daily_challenge_league.dart';
import '../../domain/entities/daily_challenge_progress.dart';
import '../../domain/usecases/get_daily_challenge_badges_usecase.dart';
import '../../domain/usecases/get_daily_challenge_groups_usecase.dart';
import '../../domain/usecases/get_daily_challenge_league_usecase.dart';
import '../../domain/usecases/get_daily_challenge_missions_usecase.dart';
import '../../domain/usecases/get_daily_challenge_streak_usecase.dart';
import 'loadable.dart';
import 'safe_notifier_mixin.dart';

/// Data of the game's detail screens: streak calendar, missions, league,
/// badges and cell competitions.
@lazySingleton
class DailyChallengeGameDetailsProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetDailyChallengeStreakUseCase _getStreak;
  final GetDailyChallengeMissionsUseCase _getMissions;
  final GetDailyChallengeLeagueUseCase _getLeague;
  final GetDailyChallengeBadgesUseCase _getBadges;
  final GetDailyChallengeGroupsUseCase _getGroups;

  DailyChallengeGameDetailsProvider(
    this._getStreak,
    this._getMissions,
    this._getLeague,
    this._getBadges,
    this._getGroups,
  );

  final Loadable<ChallengeStreakInfo> streak = Loadable();
  final Loadable<ChallengeMissions> missions = Loadable();
  final Loadable<ChallengeLeague> league = Loadable();
  final Loadable<List<ChallengeBadge>> badges = Loadable();
  final Loadable<List<ChallengeGroupCompetition>> groups = Loadable();

  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime get month => _month;

  String get _monthKey => '${_month.year}-${_month.month.toString().padLeft(2, '0')}';

  Future<void> loadStreak({DateTime? month}) {
    if (month != null) _month = DateTime(month.year, month.month);
    return streak.run(
      () => _getStreak(month: _monthKey),
      fallbackError: 'No pudimos cargar tu racha.',
      notify: notifyListeners,
    );
  }

  Future<void> loadMissions() => missions.run(_getMissions,
      fallbackError: 'No pudimos cargar tus misiones.', notify: notifyListeners);

  Future<void> loadLeague() => league.run(_getLeague,
      fallbackError: 'No pudimos cargar tu liga.', notify: notifyListeners);

  Future<void> loadBadges() => badges.run(_getBadges,
      fallbackError: 'No pudimos cargar tus insignias.', notify: notifyListeners);

  Future<void> loadGroups() => groups.run(_getGroups,
      fallbackError: 'No pudimos cargar el reto de células.', notify: notifyListeners);
}

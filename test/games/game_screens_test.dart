import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/domain/entities/daily_challenge_progress.dart';
import 'package:iumec/domain/entities/word_search_map.dart';
import 'package:iumec/presentation/widgets/daily_challenge/streak/streak_run.dart';
import 'package:iumec/presentation/widgets/games/art/badge_paths.dart';
import 'package:iumec/presentation/widgets/games/art/campfire_art.dart';
import 'package:iumec/presentation/widgets/games/art/chest_art.dart';
import 'package:iumec/presentation/widgets/games/art/emblem_art.dart';
import 'package:iumec/presentation/widgets/games/art/game_svg.dart';
import 'package:iumec/presentation/widgets/games/art/pin_art.dart';
import 'package:iumec/presentation/widgets/word_search/map/ws_map_frame.dart';
import 'package:iumec/presentation/widgets/word_search/map/ws_trail.dart';

ChallengeStreakDay _day(int day, String state) => ChallengeStreakDay(date: DateTime(2026, 12, day), state: state);

WordSearchLevelNode _level(int number, WordSearchNodeState state, [int stars = 0]) =>
    WordSearchLevelNode(id: number, number: number, title: 'Nivel $number', stars: stars, state: state);

WordSearchWorldSummary _next(WordSearchWorldState state) => WordSearchWorldSummary(
      id: 3,
      order: 3,
      title: 'El éxodo',
      description: null,
      reference: null,
      firstNumber: 13,
      lastNumber: 20,
      levelsCount: 8,
      completedCount: 0,
      stars: 0,
      starsRequired: 30,
      starsMissing: state == WordSearchWorldState.locked ? 3 : 0,
      state: state,
    );

void main() {
  test('every drawing can be read', () {
    final drawings = [chestBack, chestRays, chestCoins, chestBox, chestLid, smallChest, shieldArt, plainShield, leagueShield, leagueWheat, padlock, padlockLeft, padlockRight, campfire];
    final paths = [for (final art in drawings) ...art.map((s) => s.d), badgeRibbons, badgeRosette, pinPath, for (final g in BadgeGlyph.values) g.d];
    for (final d in paths) {
      expect(gamePath(d).computeMetrics(), isNotEmpty, reason: d);
    }
  });

  group('the start of the streak', () {
    test('goes back over covered days and days without a question', () {
      final days = [_day(1, 'answered'), _day(2, 'missed'), _day(3, 'answered'), _day(4, 'frozen'), _day(5, 'rest'), _day(6, 'answered'), _day(7, 'today')];
      expect(streakStart(const ChallengeStreakInfo(current: 2), days), DateTime(2026, 12, 3));
    });

    test('is unknown when it began before the month', () {
      expect(streakStart(const ChallengeStreakInfo(current: 9, answeredToday: true), [_day(1, 'answered'), _day(2, 'answered')]), isNull);
    });
  });

  group('the trip of the map', () {
    final before = WsMapFrame(
      worldId: 2,
      levels: [_level(11, WordSearchNodeState.completed, 3), _level(12, WordSearchNodeState.next)],
      following: _next(WordSearchWorldState.locked),
      pin: 1,
    );

    test('lands the stars, breaks the padlock and walks to the gate', () {
      final trip = WsMapTrip.between(
        before,
        WsMapFrame(
          worldId: 2,
          levels: [_level(11, WordSearchNodeState.completed, 3), _level(12, WordSearchNodeState.completed, 3)],
          following: _next(WordSearchWorldState.current),
          pin: 2,
        ),
      )!;
      expect(trip.stars, [(1, 0), (1, 1), (1, 2)]);
      expect((trip.start, trip.end, trip.breaks, trip.finished), (1, 2, true, 1));
    });

    test('there is none when nothing changed or the world is another', () {
      expect(WsMapTrip.between(before, before), isNull);
      expect(WsMapTrip.between(null, before), isNull);
    });
  });

  test('the trail climbs from the first level to the gate', () {
    final trail = WsTrail(358, 4, gate: true);
    expect(trail.points, hasLength(5));
    for (var i = 1; i < trail.points.length; i++) {
      expect(trail.points[i].dy, lessThan(trail.points[i - 1].dy));
      expect(trail.reach[i], greaterThan(trail.reach[i - 1]));
    }
    expect((trail.at(trail.reach[4]) - trail.points[4]).distance, lessThan(1));
  });
}

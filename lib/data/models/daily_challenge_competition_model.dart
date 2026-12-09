import '../../domain/entities/daily_challenge_competition.dart';
import 'daily_challenge_json.dart';
import 'daily_challenge_model.dart';

/// Reads the competition JSON of the member API.
class ChallengeCompetitionModel {
  const ChallengeCompetitionModel._();

  static ChallengeCompetition summary(Map<String, dynamic> j) => ChallengeCompetition(
        id: jInt(j['id']) ?? 0,
        name: jStr(j['name']) ?? '',
        scope: jStr(j['scope']) ?? 'cells',
        imageUrl: jStr(j['image_url']),
        stage: competitionStageOf(jStr(j['stage'])),
        hasRepresentatives: jBool(j['has_representatives']),
        seats: jInt(j['seats']) ?? 0,
        startsOn: jDate(j['starts_on']),
        endsOn: jDate(j['ends_on']),
        daysLeft: jInt(j['days_left']) ?? 0,
        totalUnits: jInt(j['total_units']) ?? 0,
        unitName: jStr(j['unit_name']) ?? '',
        isRepresentative: jBool(j['is_representative']),
        hasApplied: jBool(j['has_applied']),
      );

  static ChallengeCompetitionDetail detail(Map<String, dynamic> j) {
    final unit = jMap(j['my_unit']);
    final candidacy = j['my_candidacy'];
    final vote = j['vote'];
    final round = j['round'];

    return ChallengeCompetitionDetail(
      competition: summary(j),
      description: jStr(j['description']),
      prize: jStr(j['prize']),
      questionsPerDay: jInt(j['questions_per_day']) ?? 0,
      applicationsStartOn: jDateOrNull(j['applications_start_on']),
      applicationsEndOn: jDateOrNull(j['applications_end_on']),
      votingStartOn: jDateOrNull(j['voting_start_on']),
      votingEndOn: jDateOrNull(j['voting_end_on']),
      myUnit: CompetitionMyUnit(
        id: jInt(unit['id']) ?? 0,
        name: jStr(unit['name']) ?? '',
        membersCount: jInt(unit['members_count']) ?? 0,
        rank: jInt(unit['rank']),
        score: unit['score'] == null ? null : jDouble(unit['score']),
        behindBy: unit['behind_by'] == null ? null : jDouble(unit['behind_by']),
      ),
      myCandidacy: candidacy is Map<String, dynamic>
          ? CompetitionCandidacy(
              id: jInt(candidacy['id']) ?? 0,
              status: jStr(candidacy['status']) ?? 'applied',
              pitch: jStr(candidacy['pitch']),
              votesCount: jInt(candidacy['votes_count']),
              electedRank: jInt(candidacy['elected_rank']),
            )
          : null,
      vote: vote is Map<String, dynamic>
          ? CompetitionVoteState(
              isOpen: jBool(vote['is_open']),
              votesLeft: jInt(vote['votes_left']) ?? 0,
              votedCandidateIds: (vote['voted_candidate_ids'] is List ? vote['voted_candidate_ids'] as List : const [])
                  .map(jInt)
                  .whereType<int>()
                  .toList(),
              votersCount: jInt(vote['voters_count']),
            )
          : null,
      candidates: jMaps(j['candidates']).map(_candidate).toList(),
      round: round is Map<String, dynamic> ? roundSummary(round) : null,
      standings: jMaps(j['standings']).map(_standing).toList(),
      representatives: jMaps(j['representatives']).map(_representative).toList(),
    );
  }

  static CompetitionCandidate _candidate(Map<String, dynamic> c) => CompetitionCandidate(
        id: jInt(c['id']) ?? 0,
        memberId: jInt(c['member_id']) ?? 0,
        name: jStr(c['name']) ?? '',
        pitch: jStr(c['pitch']),
        isMe: jBool(c['is_me']),
        status: jStr(c['status']) ?? 'applied',
        votesCount: jInt(c['votes_count']),
        electedRank: jInt(c['elected_rank']),
        streak: jInt(c['streak']) ?? 0,
        correctCount: jInt(c['correct_count']) ?? 0,
      );

  static CompetitionStanding _standing(Map<String, dynamic> s) => CompetitionStanding(
        rank: jInt(s['rank']) ?? 0,
        unitId: jInt(s['unit_id']) ?? 0,
        name: jStr(s['name']) ?? '',
        score: jDouble(s['score']),
        membersCount: jInt(s['members_count']) ?? 0,
        answeredToday: jInt(s['answered_today']) ?? 0,
        representativesCount: jInt(s['representatives_count']),
        isMine: jBool(s['is_mine']),
      );

  static CompetitionRepresentative _representative(Map<String, dynamic> r) => CompetitionRepresentative(
        memberId: jInt(r['member_id']) ?? 0,
        name: jStr(r['name']) ?? '',
        points: jInt(r['points']) ?? 0,
        answeredToday: jBool(r['answered_today']),
      );

  static CompetitionRoundSummary roundSummary(Map<String, dynamic> r) => CompetitionRoundSummary(
        date: jDate(r['date']),
        number: jInt(r['number']) ?? 1,
        rounds: jInt(r['rounds']) ?? 1,
        total: jInt(r['total']) ?? 0,
        answered: jInt(r['answered']) ?? 0,
        pointsToday: jInt(r['points_today']) ?? 0,
      );

  /// A round reuses the daily challenge question model: options are keyed by
  /// their index and the answer by the selected and correct index.
  static CompetitionRound round(Map<String, dynamic> j) => CompetitionRound(
        summary: roundSummary(j),
        references: {
          for (final q in jMaps(j['questions']))
            if (jStr(q['reference']) != null) (jInt(q['id']) ?? 0): jStr(q['reference'])!,
        },
        questions: jMaps(j['questions']).map((q) {
          final answer = q['answer'];
          return DailyChallengeQuestionModel.fromJson({
            ...q,
            'date': j['date'],
            'state': answer is Map ? 'answered' : 'current',
            'options': jMaps(q['options']).map((o) => {...o, 'id': o['index']}).toList(),
            'answer': answer is Map<String, dynamic>
                ? {
                    ...answer,
                    'selected_option_id': answer['selected_index'],
                    'correct_option_id': answer['correct_index'],
                    'points_awarded': answer['points'],
                    'reference': q['reference'],
                  }
                : null,
          });
        }).toList(),
      );
}

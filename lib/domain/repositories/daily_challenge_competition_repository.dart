import '../entities/daily_challenge_competition.dart';

/// Competitions between cells or churches the member takes part in.
abstract class DailyChallengeCompetitionRepository {
  Future<List<ChallengeCompetition>> getCompetitions();

  Future<ChallengeCompetitionDetail> getCompetition(int id);

  /// Applies to represent the member's group; [unitId] picks the cell when the member has several.
  Future<ChallengeCompetitionDetail> apply(int id, {String? pitch, int? unitId});

  Future<ChallengeCompetitionDetail> withdraw(int id);

  /// Adds ([add] true) or removes a vote for [candidateId].
  Future<ChallengeCompetitionDetail> vote(int id, int candidateId, {required bool add});

  /// Today's round, for an elected representative.
  Future<CompetitionRound> getRound(int id);

  /// [optionIndex] answers a multiple-choice question; [words] a passage.
  Future<CompetitionRound> answer(int id, int questionId, {int? optionIndex, List<String>? words});
}

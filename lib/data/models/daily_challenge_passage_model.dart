import '../../domain/entities/daily_challenge_passage.dart';
import 'daily_challenge_json.dart';

/// Reads the `passage` of a question and of an answer.
abstract final class DailyChallengePassageModel {
  static DailyChallengePassage? passage(dynamic value) {
    if (value is! Map<String, dynamic>) return null;
    return DailyChallengePassage(
      reference: jStr(value['reference']),
      version: jStr(value['version']),
      segments: jMaps(value['segments']).map(_segment).toList(),
      blanks: jInt(value['blanks']) ?? 0,
      mode: jStr(value['mode']) ?? 'bank',
      bank: _strings(value['bank']),
      pointsPerWord: jInt(value['points_per_word']) ?? 0,
      perfectBonus: jInt(value['perfect_bonus']) ?? 0,
    );
  }

  static DailyChallengePassageAnswer? answer(dynamic value) {
    if (value is! Map<String, dynamic>) return null;
    final results = value['results'];
    return DailyChallengePassageAnswer(
      text: jStr(value['text']) ?? '',
      blankIndexes: value['blank_indexes'] is List
          ? (value['blank_indexes'] as List).map(jInt).whereType<int>().toList()
          : const [],
      given: _strings(value['given']),
      expected: _strings(value['expected']),
      results: results is List ? results.map((r) => jBool(r)).toList() : const [],
      correctBlanks: jInt(value['correct_blanks']) ?? 0,
      totalBlanks: jInt(value['total_blanks']) ?? 0,
    );
  }

  static PassageSegment _segment(Map<String, dynamic> json) => PassageSegment(
        text: jStr(json['text']),
        blank: jInt(json['blank']),
        attached: jBool(json['attached']),
        hint: jStr(json['hint']),
        length: jInt(json['length']) ?? 0,
      );

  static List<String> _strings(dynamic value) =>
      value is List ? value.map((v) => v?.toString() ?? '').toList() : const [];
}

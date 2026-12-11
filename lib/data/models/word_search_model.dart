import '../../domain/entities/word_search_map.dart';
import '../../domain/entities/word_search_play.dart';
import 'daily_challenge_json.dart';

/// Reads the word search endpoints' JSON into domain entities.
class WordSearchModel {
  const WordSearchModel._();

  static WordSearchMap map(Map<String, dynamic> json) {
    final stats = jMap(json['stats']);
    final endless = json['endless'] == null ? null : jMaps(jMap(json['endless'])['levels']).map(node).toList();
    return WordSearchMap(
      stats: WordSearchStats(
        totalStars: jInt(stats['total_stars']) ?? 0,
        possibleStars: jInt(stats['possible_stars']) ?? 0,
        completedLevels: jInt(stats['completed_levels']) ?? 0,
        currentNumber: jInt(stats['current_number']),
      ),
      next: json['continue'] == null ? null : levelRef(jMap(json['continue'])),
      currentWorldId: jInt(json['current_world_id']),
      worlds: jMaps(json['worlds']).map(world).toList(),
      endless: endless,
    );
  }

  static WordSearchWorldLevels worldLevels(Map<String, dynamic> json) => WordSearchWorldLevels(
        world: world(jMap(json['world'])),
        levels: jMaps(json['levels']).map(node).toList(),
      );

  static WordSearchLevelRef levelRef(Map<String, dynamic> json) => WordSearchLevelRef(
        id: jInt(json['id']) ?? 0,
        number: jInt(json['number']) ?? 0,
        title: jStr(json['title']) ?? '',
        worldId: jInt(json['world_id']),
        worldTitle: jStr(json['world_title']),
        difficulty: jStr(json['difficulty']) ?? 'easy',
        playable: jBool(json['playable']),
        starsMissing: jInt(json['stars_missing']) ?? 0,
      );

  static WordSearchWorldSummary world(Map<String, dynamic> json) => WordSearchWorldSummary(
        id: jInt(json['id']) ?? 0,
        order: jInt(json['order']) ?? 0,
        title: jStr(json['title']) ?? '',
        description: jStr(json['description']),
        reference: jStr(json['reference']),
        firstNumber: jInt(json['first_number']) ?? 0,
        lastNumber: jInt(json['last_number']) ?? 0,
        levelsCount: jInt(json['levels_count']) ?? 0,
        completedCount: jInt(json['completed_count']) ?? 0,
        stars: jInt(json['stars']) ?? 0,
        starsRequired: jInt(json['stars_required']) ?? 0,
        starsMissing: jInt(json['stars_missing']) ?? 0,
        state: WordSearchWorldState.values.firstWhere(
          (s) => s.name == json['state'],
          orElse: () => WordSearchWorldState.locked,
        ),
      );

  static WordSearchLevelNode node(Map<String, dynamic> json) => WordSearchLevelNode(
        id: jInt(json['id']) ?? 0,
        number: jInt(json['number']) ?? 0,
        title: jStr(json['title']) ?? '',
        stars: jInt(json['stars']) ?? 0,
        state: WordSearchNodeState.values.firstWhere(
          (s) => s.name == json['state'],
          orElse: () => WordSearchNodeState.locked,
        ),
      );

  static List<GridCell> cells(dynamic v) => v is List
      ? v.whereType<List>().where((c) => c.length == 2).map((c) => GridCell(jInt(c[0]) ?? 0, jInt(c[1]) ?? 0)).toList()
      : const [];
}

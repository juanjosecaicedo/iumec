import '../../../../domain/entities/word_search_map.dart';

/// The world on screen at one moment: its levels, where the member's pin
/// stands and whether the way to the next world is open.
class WsMapFrame {
  final int worldId;
  final List<WordSearchLevelNode> levels;

  /// The world the path leads to, or null in the last one.
  final WordSearchWorldSummary? following;

  /// The member's level, `levels.length` when they are at the gate of the
  /// next world, or null when they are in another world.
  final int? pin;

  const WsMapFrame({required this.worldId, required this.levels, required this.following, required this.pin});

  int get _done => levels.where((l) => l.state == WordSearchNodeState.completed).length;

  bool get gateOpen => following != null && following!.state != WordSearchWorldState.locked;

  /// The place of the gate, after the last level.
  int get gate => levels.length;

  factory WsMapFrame.of(WordSearchMap map, WordSearchWorldSummary world, WordSearchWorldSummary? following, List<WordSearchLevelNode> levels) {
    final next = levels.indexWhere((l) => l.state == WordSearchNodeState.next);
    int? pin;
    if (world.state != WordSearchWorldState.locked) {
      if (next >= 0) {
        pin = next;
      } else if (levels.isNotEmpty && following != null && map.next?.worldId == following.id) {
        pin = following.state == WordSearchWorldState.locked ? levels.length - 1 : levels.length;
      }
    }
    return WsMapFrame(worldId: world.id, levels: levels, following: following, pin: pin);
  }
}

/// What changed between the last time the member saw the map and now: the
/// stars to land, the way to walk and whether the padlock breaks.
class WsMapTrip {
  final WsMapFrame from;
  final WsMapFrame to;

  /// Level and star, in the order they land.
  final List<(int, int)> stars;

  const WsMapTrip._(this.from, this.to, this.stars);

  int get start => from.pin!;
  int get end => to.pin!;
  bool get walks => end > start;
  int get finished => to._done - from._done;
  bool get breaks => walks && end == to.gate && !from.gateOpen;

  /// Null when there is nothing to tell.
  static WsMapTrip? between(WsMapFrame? from, WsMapFrame to) {
    if (from == null || from.worldId != to.worldId || from.levels.length != to.levels.length) return null;
    if (from.pin == null || to.pin == null || to.pin! < from.pin!) return null;
    final stars = [
      for (var i = 0; i < to.levels.length; i++)
        for (var s = from.levels[i].stars; s < to.levels[i].stars; s++) (i, s),
    ];
    return stars.isEmpty && to.pin == from.pin ? null : WsMapTrip._(from, to, stars);
  }
}

import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/word_search_map.dart';
import '../../../providers/word_search_map_provider.dart';
import '../../daily_challenge/motion/challenge_motion.dart';
import 'ws_map_body.dart';
import 'ws_map_frame.dart';
import 'ws_map_journey.dart';

/// Follows the map for its screen: what the member saw last, the journey
/// from there to now and the scroll that keeps their pin in sight.
mixin WsMapGuide on State<WsMapBody>, SingleTickerProviderStateMixin<WsMapBody> {
  late final WsMapJourney journey = WsMapJourney(this);
  final focusKey = GlobalKey();
  WsMapFrame? frame;
  WsMapFrame? _seen;
  bool _here = true;
  Object? _focused;

  WordSearchMapProvider get provider => widget.provider;

  @override
  void initState() {
    super.initState();
    journey.clock.addListener(_follow);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // While a level or its result covers the map, the journey waits.
    _here = ModalRoute.of(context)?.isCurrent ?? true;
    _set();
  }

  void _set() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_here) return;
        journey.start(context);
        _follow();
      });

  /// Reads the world on screen; call it at the start of build.
  void read() {
    final map = provider.map.value!;
    final index = map.worlds.indexWhere((w) => w.id == provider.selectedWorldId);
    final levels = provider.selectedWorld?.value?.levels ?? const <WordSearchLevelNode>[];
    final now = frame = index < 0 ? null : WsMapFrame.of(map, map.worlds[index], index + 1 < map.worlds.length ? map.worlds[index + 1] : null, levels);
    // The totals arrive before the levels: only new levels tell a story.
    if (now == null || levels.isEmpty || identical(_seen?.levels, levels)) return;
    final trip = WsMapTrip.between(_seen, now);
    _seen = now;
    journey.prepare(trip);
    _set();
  }

  /// Where the pin is and, once it sets off, where it is going.
  void _follow() {
    final at = (frame?.worldId, frame?.pin, journey.running && !journey.walking);
    if (at == _focused || !_here || focusKey.currentContext == null) return;
    final first = _focused == null;
    _focused = at;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = focusKey.currentContext;
      if (target == null) return;
      Scrollable.ensureVisible(
        target,
        alignment: .55,
        duration: first ? Duration.zero : ChallengeMotion.of(target, const Duration(milliseconds: 700)),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    journey.dispose();
    super.dispose();
  }
}

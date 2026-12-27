import 'package:material_ui/material_ui.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../design_system.dart';
import '../../games/game_feel.dart';
import '../motion/challenge_motion.dart';
import 'passage_answer_controller.dart';
import 'passage_tones.dart';

/// Lets the words of the bank fly to their blank. Bank words and blanks give
/// it their keys; it is the layer over both where the words travel.
class PassageFlights extends StatefulWidget {
  final PassageAnswerController answer;

  /// Built again when a word lands, so its blank can show it.
  final Widget Function(PassageFlightsState flights) builder;

  const PassageFlights({super.key, required this.answer, required this.builder});

  @override
  State<PassageFlights> createState() => PassageFlightsState();
}

class PassageFlightsState extends State<PassageFlights> with TickerProviderStateMixin {
  static const _time = Duration(milliseconds: 380);
  final _bank = <int, GlobalKey>{};
  final _blanks = <int, GlobalKey>{};
  final _flying = <int, (AnimationController, Offset, Offset)>{};

  GlobalKey bankKey(int i) => _bank.putIfAbsent(i, GlobalKey.new);
  GlobalKey blankKey(int i) => _blanks.putIfAbsent(i, GlobalKey.new);

  /// The word is still in the air: its blank waits for it.
  bool inAir(int bankIndex) => _flying.containsKey(bankIndex);

  Offset? _middle(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    final layer = context.findRenderObject() as RenderBox?;
    if (box == null || layer == null || !box.hasSize) return null;
    return box.localToGlobal(box.size.center(Offset.zero), ancestor: layer);
  }

  /// Puts the word in the next blank, flying there.
  void pick(int bankIndex) {
    final blank = widget.answer.nextEmpty;
    if (blank < 0 || widget.answer.isUsed(bankIndex)) return;
    final from = _middle(bankKey(bankIndex)), to = _middle(blankKey(blank));
    GameFeel.solo(GameSound.tap);
    GameFeel.tick();
    if (from == null || to == null || ChallengeMotion.reduced(context)) return widget.answer.pick(bankIndex);

    final clock = AnimationController(vsync: this, duration: _time);
    setState(() => _flying[bankIndex] = (clock, from, to));
    widget.answer.pick(bankIndex);
    clock.forward().whenCompleteOrCancel(() {
      if (!mounted) return;
      GameFeel.solo(GameSound.snap);
      setState(() => _flying.remove(bankIndex));
      clock.dispose();
    });
  }

  @override
  void dispose() {
    for (final (clock, _, _) in _flying.values) {
      clock.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        widget.builder(this),
        for (final MapEntry(key: word, value: (clock, from, to)) in _flying.entries)
          AnimatedBuilder(
            animation: clock,
            builder: (_, chip) {
              final t = const Cubic(.45, 0, .3, 1).transform(clock.value);
              final at = Offset.lerp(from, to, t)!;
              return Positioned(left: at.dx, top: at.dy, child: FractionalTranslation(translation: const Offset(-.5, -.5), child: chip));
            },
            child: IgnorePointer(child: _chip(word)),
          ),
      ]);

  Widget _chip(int word) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(color: passageTone(word), borderRadius: BorderRadius.circular(14)),
        child: Text(widget.answer.passage.bank[word], style: GamePalette.text(17, weight: FontWeight.w800, color: Colors.white)),
      );
}

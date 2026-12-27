import 'package:material_ui/material_ui.dart';

/// Where a widget is at one moment of a [GameMove].
class GameFrame {
  final double at;
  final double scaleX;
  final double scaleY;
  final double dx;
  final double dy;

  /// Down, as a share of its own height.
  final double drop;

  /// Turn in degrees; [flip] turns it like a coin.
  final double turn;
  final double flip;
  final double opacity;

  const GameFrame(this.at, {double scale = 1, double? scaleX, double? scaleY, this.dx = 0, this.dy = 0, this.drop = 0, this.turn = 0, this.flip = 0, this.opacity = 1})
      : scaleX = scaleX ?? scale,
        scaleY = scaleY ?? scale;

  static GameFrame between(GameFrame a, GameFrame b, double t) {
    double mix(double x, double y) => x + (y - x) * t;
    return GameFrame(
      mix(a.at, b.at),
      scaleX: mix(a.scaleX, b.scaleX),
      scaleY: mix(a.scaleY, b.scaleY),
      dx: mix(a.dx, b.dx),
      dy: mix(a.dy, b.dy),
      drop: mix(a.drop, b.drop),
      turn: mix(a.turn, b.turn),
      flip: mix(a.flip, b.flip),
      opacity: mix(a.opacity, b.opacity),
    );
  }
}

/// A move of the games as key frames, as in the design's prototypes: [curve]
/// runs between every two frames.
class GameMove {
  final int ms;
  final Curve curve;
  final bool loop;
  final Alignment origin;
  final List<GameFrame> frames;

  const GameMove(this.ms, this.frames, {this.curve = Curves.easeOut, this.loop = false, this.origin = Alignment.center});

  static const _spring = Cubic(.3, .9, .4, 1);

  /// Appears growing a little past its size.
  static const pop = GameMove(420, [GameFrame(0, scale: .4, opacity: 0), GameFrame(.6, scale: 1.14), GameFrame(1)]);

  /// Something was added to it.
  static const chip = GameMove(400, [GameFrame(0), GameFrame(.4, scale: 1.18), GameFrame(1)]);
  static const hop = GameMove(500, [GameFrame(0), GameFrame(.35, scale: 1.22, dy: -13), GameFrame(.7, scale: .94, dy: 2), GameFrame(1)]);
  static const shake = GameMove(380, [GameFrame(0), GameFrame(.2, dx: -7), GameFrame(.4, dx: 6), GameFrame(.6, dx: -4), GameFrame(.8, dx: 3), GameFrame(1)]);
  static const star = GameMove(550, [GameFrame(0, scale: 0, turn: -70), GameFrame(.65, scale: 1.3, turn: 6), GameFrame(1)]);
  static const up = GameMove(400, [GameFrame(0, dy: 28, opacity: 0), GameFrame(1)], curve: Cubic(.2, .8, .2, 1));

  /// A podium step coming out of the floor.
  static const rise = GameMove(600, [GameFrame(0, drop: 1.1), GameFrame(.7, drop: -.04), GameFrame(1)], curve: _spring);

  /// The sun of an answer, coming up.
  static const sunrise = GameMove(1000, [GameFrame(0, drop: .6), GameFrame(1)], curve: Cubic(.3, 1.4, .5, 1));

  /// The new division, coming up from below.
  static const climb = GameMove(900, [GameFrame(0, scale: .6, dy: 150, opacity: 0), GameFrame(.65, scale: 1.06, dy: -14), GameFrame(1)], curve: _spring);

  /// The division below, coming down softly.
  static const sink = GameMove(1100, [GameFrame(0, dy: -46, opacity: 0), GameFrame(1)]);

  /// A badge that turns until it faces the member.
  static const flip = GameMove(900, [GameFrame(0, scale: .5, flip: -200), GameFrame(.7, scale: 1.06, flip: 18), GameFrame(1)], curve: _spring);

  /// The streak's flame when it is stirred.
  static const flare = GameMove(800, [GameFrame(0), GameFrame(.35, scaleX: 1.22, scaleY: 1.3), GameFrame(.65, scaleX: .95, scaleY: .97), GameFrame(1)], origin: Alignment(0, .8));

  /// Calls to be tapped, over and over.
  static const beat = GameMove(600, [GameFrame(0), GameFrame(.3, scale: 1.035), GameFrame(.6, scale: .99), GameFrame(1)], curve: Curves.easeInOut, loop: true);
  static const slowBeat = GameMove(2400, [GameFrame(0), GameFrame(.3, scale: 1.035), GameFrame(.6, scale: .99), GameFrame(1)], curve: Curves.easeInOut, loop: true);
  static const ping = GameMove(1600, [GameFrame(0, opacity: .7), GameFrame(1, scale: 1.7, opacity: 0)], loop: true);

  /// The chest, impatient to be opened.
  static const jig = GameMove(1500, [
    GameFrame(0),
    GameFrame(.6),
    GameFrame(.66, turn: -4, dy: -4),
    GameFrame(.72, turn: 4),
    GameFrame(.78, turn: -3, dy: -3),
    GameFrame(.84, turn: 3),
    GameFrame(.9, turn: -1),
    GameFrame(1),
  ], curve: Curves.easeInOut, loop: true, origin: Alignment(0, .8));

  /// The halves of a broken padlock.
  static const fallLeft = GameMove(800, [GameFrame(0), GameFrame(1, dx: -70, dy: 120, turn: -80, opacity: 0)], curve: Curves.easeIn);
  static const fallRight = GameMove(800, [GameFrame(0), GameFrame(1, dx: 70, dy: 120, turn: 80, opacity: 0)], curve: Curves.easeIn);
}

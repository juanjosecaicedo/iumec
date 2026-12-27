/// The sounds of the games. Each one is `assets/sounds/<name>.wav`; those with
/// [steps] are numbered files (`letter_1.wav`…) that go up in pitch.
enum GameSound {
  tap,
  snap,
  points,
  letter(9),
  word,
  miss,
  wave,
  star(3),
  victory,
  hold,
  suspense,
  correct,
  wrong,
  chest,
  flame,
  lock;

  const GameSound([this.steps = 1]);

  final int steps;

  /// The loop that plays behind both games when the member turns it on.
  static const String music = 'music';

  /// The file for [step], counted from 0; past the last one, the last repeats.
  String file([int step = 0]) => steps == 1 ? name : '${name}_${step.clamp(0, steps - 1) + 1}';

  Iterable<String> get files => [for (var i = 0; i < steps; i++) file(i)];

  static Iterable<String> get allFiles => [for (final s in values) ...s.files];
}

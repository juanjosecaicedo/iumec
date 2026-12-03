/// How loud a beat sounds. Tapping a beat in the metronome moves to the next one.
enum BeatAccent {
  strong,
  normal,
  soft,
  mute;

  BeatAccent get next => values[(index + 1) % values.length];
}

/// The click the metronome plays.
enum MetronomeSound { beep, wood, click }

/// A metronome: tempo, time signature, emphasis of each beat, subdivision and sound.
///
/// [bpm] counts beats (the pulses shown as bars). In 6/8, 9/8 and 12/8 a beat is
/// a dotted quarter split in three eighths, the way worship charts give the tempo:
/// 6/8 at 70 BPM is two beats of three eighths each.
class MetronomeSettings {
  static const minBpm = 20;
  static const maxBpm = 300;
  static const maxBeats = 16;
  static const maxSubdivision = 4;

  /// The time signatures offered, as in the song editor plus the common x/4 ones.
  static const meters = [
    '1/4', '2/4', '3/4', '4/4', '5/4', '6/4', '7/4',
    '2/2', '3/8', '5/8', '6/8', '7/8', '9/8', '12/8',
  ];

  static const _compound = {'6/8', '9/8', '12/8'};

  final int bpm;
  final String meter;
  final List<BeatAccent> accents;
  final int subdivision;
  final MetronomeSound sound;

  const MetronomeSettings({
    required this.bpm,
    required this.meter,
    required this.accents,
    this.subdivision = 1,
    this.sound = MetronomeSound.beep,
  });

  factory MetronomeSettings.defaults() => MetronomeSettings(
    bpm: 120,
    meter: '4/4',
    accents: defaultAccents(4),
  );

  /// A song's tempo and time signature; null tempo keeps 120 BPM, unknown meters keep 4/4.
  factory MetronomeSettings.forSong({int? tempo, String? timeSignature}) {
    final base = MetronomeSettings.defaults().copyWith(bpm: tempo);
    return timeSignature == null ? base : base.withMeter(timeSignature);
  }

  int get beats => accents.length;

  bool get isCompound => _compound.contains(meter);

  /// Beats of [meter]: the numerator, or numerator / 3 in compound meters.
  static int beatsOf(String meter) {
    final top = int.tryParse(meter.split('/').first) ?? 4;
    return _compound.contains(meter) ? top ~/ 3 : top;
  }

  static bool isValidMeter(String meter) =>
      RegExp(r'^\d{1,2}/(1|2|4|8|16)$').hasMatch(meter) &&
      beatsOf(meter) >= 1 &&
      beatsOf(meter) <= maxBeats;

  /// First beat strong, then normal; in compound meters every beat is a group of three.
  static List<BeatAccent> defaultAccents(int beats) => [
    for (var i = 0; i < beats; i++) i == 0 ? BeatAccent.strong : BeatAccent.normal,
  ];

  /// Sets the time signature, its beats and (for 6/8, 9/8, 12/8) the three eighths per beat.
  MetronomeSettings withMeter(String value) {
    final next = value.trim();
    if (!isValidMeter(next)) return this;
    final beats = beatsOf(next);
    return copyWith(
      meter: next,
      accents: _resized(beats),
      subdivision: _compound.contains(next) ? 3 : (isCompound ? 1 : subdivision),
    );
  }

  /// Changes the number of beats keeping the denominator ("4/4" with 5 beats is "5/4").
  MetronomeSettings withBeats(int value) {
    final beats = value.clamp(1, maxBeats);
    final bottom = isCompound ? '4' : meter.split('/').last;
    return copyWith(meter: '$beats/$bottom', accents: _resized(beats), subdivision: isCompound ? 1 : null);
  }

  MetronomeSettings toggleAccent(int beat) => copyWith(
    accents: [
      for (var i = 0; i < beats; i++) i == beat ? accents[i].next : accents[i],
    ],
  );

  List<BeatAccent> _resized(int beats) => [
    for (var i = 0; i < beats; i++)
      i < accents.length ? accents[i] : defaultAccents(beats)[i],
  ];

  MetronomeSettings copyWith({
    int? bpm,
    String? meter,
    List<BeatAccent>? accents,
    int? subdivision,
    MetronomeSound? sound,
  }) => MetronomeSettings(
    bpm: (bpm ?? this.bpm).clamp(minBpm, maxBpm),
    meter: meter ?? this.meter,
    accents: accents ?? this.accents,
    subdivision: (subdivision ?? this.subdivision).clamp(1, maxSubdivision),
    sound: sound ?? this.sound,
  );
}

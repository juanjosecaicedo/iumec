/// Italian tempo names, as metronomes show them under the BPM.
String tempoName(int bpm) => switch (bpm) {
  < 40 => 'Grave',
  < 60 => 'Largo',
  < 66 => 'Larghetto',
  < 76 => 'Adagio',
  < 108 => 'Andante',
  < 120 => 'Moderato',
  < 156 => 'Allegro',
  < 176 => 'Vivace',
  < 200 => 'Presto',
  _ => 'Prestissimo',
};

/// Tap tempo: the BPM from the last taps. A pause of two seconds starts over.
class TapTempo {
  static const _reset = Duration(seconds: 2);
  static const _keep = 6;

  final DateTime Function() _now;
  final _taps = <DateTime>[];

  TapTempo([DateTime Function()? now]) : _now = now ?? DateTime.now;

  /// Records a tap; returns the BPM once there are two taps, else null.
  int? tap() {
    final now = _now();
    if (_taps.isNotEmpty && now.difference(_taps.last) > _reset) _taps.clear();
    _taps.add(now);
    if (_taps.length > _keep) _taps.removeAt(0);
    if (_taps.length < 2) return null;
    final total = _taps.last.difference(_taps.first).inMicroseconds;
    final average = total / (_taps.length - 1);
    return (60000000 / average).round();
  }

  int get count => _taps.length;

  void reset() => _taps.clear();
}

import 'dart:js_interop';
import 'package:web/web.dart' as web;
import 'metronome_audio.dart';
import 'metronome_synth.dart';

MetronomeAudio createMetronomeAudio() => WebMetronomeAudio();

/// Web Audio: the loop is an audio buffer that loops without a gap, and the
/// audio clock tells exactly which beat is sounding.
class WebMetronomeAudio implements MetronomeAudio {
  web.AudioContext? _context;
  web.AudioBufferSourceNode? _source;
  double? _startedAt;

  web.AudioContext get _ctx => _context ??= web.AudioContext();

  @override
  int get sampleRate => _ctx.sampleRate.round();

  @override
  Future<void> play(MetronomeLoop loop) async {
    _stopSource();
    // Browsers start the context suspended until the user interacts.
    if (_ctx.state != 'running') await _ctx.resume().toDart;
    final buffer = _ctx.createBuffer(1, loop.samples.length, loop.sampleRate);
    buffer.copyToChannel(loop.samples.toJS, 0);
    final source = _ctx.createBufferSource()
      ..buffer = buffer
      ..loop = true;
    source.connect(_ctx.destination);
    final at = _ctx.currentTime + 0.05;
    source.start(at);
    _source = source;
    _startedAt = at;
  }

  @override
  Future<void> stop() async => _stopSource();

  void _stopSource() {
    try {
      _source?.stop();
      _source?.disconnect();
    } catch (_) {}
    _source = null;
    _startedAt = null;
  }

  @override
  double? get position {
    final at = _startedAt;
    if (at == null) return null;
    final elapsed = _ctx.currentTime - at;
    return elapsed < 0 ? null : elapsed;
  }

  @override
  Future<void> dispose() async {
    _stopSource();
    await _context?.close().toDart;
    _context = null;
  }
}

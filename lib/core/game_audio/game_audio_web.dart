import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:web/web.dart' as web;
import 'game_audio.dart';

GameAudio createGameAudio() => WebGameAudio();

/// Web Audio: the sounds are decoded once and start at the moment they are
/// asked for. Browsers keep the audio asleep until the member touches the
/// page, so every sound wakes it.
class WebGameAudio implements GameAudio {
  final _buffers = <String, Future<web.AudioBuffer>>{};
  web.AudioContext? _context;
  web.AudioBufferSourceNode? _loop;

  /// The sound of a sequence, with the volume that fades it out.
  (web.AudioBufferSourceNode, web.GainNode)? _solo;
  int _turn = 0;

  /// The loop that should be sounding; null when it is off.
  String? _looping;

  web.AudioContext get _ctx => _context ??= web.AudioContext();

  Future<web.AudioBuffer> _buffer(String file) => _buffers[file] ??= _decode(file);

  Future<web.AudioBuffer> _decode(String file) async {
    final data = await rootBundle.load('assets/sounds/$file.wav');
    // Decoding takes the buffer away, so it gets its own copy.
    final bytes = Uint8List.fromList(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
    return _ctx.decodeAudioData(bytes.buffer.toJS).toDart;
  }

  void _wake() {
    if (_ctx.state != 'running') _ctx.resume();
  }

  Future<web.AudioBufferSourceNode?> _start(String file, {bool loop = false}) async {
    try {
      final buffer = await _buffer(file);
      if (loop && _looping != file) return null;
      final source = _ctx.createBufferSource()
        ..buffer = buffer
        ..loop = loop;
      source.connect(_ctx.destination);
      source.start();
      return source;
    } catch (_) {
      _buffers.remove(file);
      return null;
    }
  }

  @override
  Future<void> preload(Iterable<String> files) => Future.wait([
        for (final file in files) _buffer(file).then<void>((_) {}, onError: (Object _) => _buffers.remove(file)),
      ]);

  @override
  void play(String file) {
    _wake();
    unawaited(_start(file));
  }

  @override
  void playSolo(String file) {
    _wake();
    hush();
    unawaited(_startSolo(file, _turn));
  }

  Future<void> _startSolo(String file, int turn) async {
    try {
      final buffer = await _buffer(file);
      // Another sound took its turn while it was loading.
      if (turn != _turn) return;
      final gain = _ctx.createGain();
      final source = _ctx.createBufferSource()..buffer = buffer;
      source.connect(gain);
      gain.connect(_ctx.destination);
      source.start();
      _solo = (source, gain);
    } catch (_) {
      _buffers.remove(file);
    }
  }

  @override
  void hush() {
    _turn++;
    final playing = _solo;
    _solo = null;
    if (playing == null) return;
    final now = _ctx.currentTime;
    final (source, gain) = playing;
    gain.gain.setTargetAtTime(0, now, 0.03);
    source.stop(now + 0.2);
  }

  @override
  void startLoop(String file) {
    if (_looping != null) return;
    _looping = file;
    _wake();
    unawaited(_start(file, loop: true).then((source) => _loop = source));
  }

  @override
  void stopLoop() {
    _looping = null;
    _loop?.stop();
    _loop = null;
  }
}

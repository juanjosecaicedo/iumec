import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:injectable/injectable.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// One message of the Pusher protocol, which Laravel Reverb speaks. [data] is
/// already decoded when it came as a JSON string.
class PusherMessage {
  final String event;
  final String? channel;
  final Object? data;

  const PusherMessage(this.event, this.channel, this.data);
}

/// A WebSocket to Reverb that keeps itself alive: it answers and sends pings,
/// and reconnects with growing pauses (2 s up to 30 s) after a drop.
@lazySingleton
class PusherSocket {
  final WebSocketChannel Function(Uri uri) _connect;

  PusherSocket() : _connect = WebSocketChannel.connect;

  /// For tests: [connect] stands in for the network.
  PusherSocket.test(this._connect);

  final _messages = StreamController<PusherMessage>.broadcast();
  final _connected = StreamController<String>.broadcast();
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _sub;
  Timer? _ping, _pong, _retry;
  Duration _activity = const Duration(seconds: 30);
  Uri? _uri;
  bool _wanted = false;
  int _attempt = 0;

  /// The socket id of the live connection, or null while there is none.
  String? socketId;

  /// Messages for the app, Pusher's own housekeeping left out.
  Stream<PusherMessage> get messages => _messages.stream;

  /// The new socket id each time a connection is ready.
  Stream<String> get connected => _connected.stream;

  void open(Uri uri) {
    _wanted = true;
    if (_uri != uri) {
      _uri = uri;
      _drop();
    }
    if (_channel == null && _retry == null) _dial();
  }

  void close() {
    _wanted = false;
    _retry?.cancel();
    _retry = null;
    _drop();
  }

  void send(String event, Object? data, {String? channel}) {
    try {
      _channel?.sink.add(jsonEncode({
        'event': event,
        'data': data,
        if (channel != null) 'channel': channel,
      }));
    } catch (_) {}
  }

  void _dial() {
    _retry = null;
    final uri = _uri;
    if (!_wanted || uri == null) return;
    try {
      final channel = _channel = _connect(uri);
      _sub = channel.stream.listen(
        _receive,
        onError: (_) => _lost(),
        onDone: _lost,
        cancelOnError: true,
      );
      channel.ready.catchError((_) => _lost());
    } catch (_) {
      _lost();
    }
  }

  void _receive(dynamic raw) {
    _keepAlive();
    final Map<String, dynamic> m;
    try {
      m = jsonDecode(raw as String) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    final event = m['event'];
    if (event is! String) return;
    final data = _decode(m['data']);
    switch (event) {
      case 'pusher:connection_established':
        final d = data is Map ? data : const {};
        final timeout = d['activity_timeout'];
        if (timeout is int && timeout > 0) {
          _activity = Duration(seconds: min(timeout, 120));
        }
        _attempt = 0;
        socketId = d['socket_id']?.toString();
        if (socketId != null) _connected.add(socketId!);
      case 'pusher:ping':
        send('pusher:pong', const {});
      case 'pusher:pong':
        break;
      case 'pusher:error':
        final d = data is Map ? data : const {};
        final code = d['code'];
        // 4000–4099: the server refuses us for good (wrong key, disabled app).
        if (code is int && code >= 4000 && code < 4100) close();
      default:
        _messages.add(PusherMessage(event, m['channel'] as String?, data));
    }
  }

  static Object? _decode(Object? data) {
    if (data is! String) return data;
    try {
      return jsonDecode(data);
    } catch (_) {
      return data;
    }
  }

  /// After a quiet [_activity], ping; no answer in 20 s means the line is dead.
  void _keepAlive() {
    _pong?.cancel();
    _ping?.cancel();
    _ping = Timer(_activity, () {
      send('pusher:ping', const {});
      _pong = Timer(const Duration(seconds: 20), _lost);
    });
  }

  void _drop() {
    _ping?.cancel();
    _pong?.cancel();
    _sub?.cancel();
    _sub = null;
    try {
      _channel?.sink.close();
    } catch (_) {}
    _channel = null;
    socketId = null;
  }

  void _lost() {
    _drop();
    if (!_wanted || _retry != null) return;
    final seconds = min(30, 2 << min(_attempt, 4));
    _attempt++;
    _retry = Timer(Duration(seconds: seconds), _dial);
  }
}

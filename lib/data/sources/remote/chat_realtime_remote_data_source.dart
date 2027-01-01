import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/entities/chat_realtime.dart';
import 'member_chat_remote_data_source.dart';
import 'pusher_socket.dart';
import 'worship_api.dart';

/// The chat's private and presence channels on Reverb. The socket opens while
/// somebody listens and the app is in front, and closes a little after the
/// last one leaves (presence channels then see the member go). Channels are
/// authorised by the API with the member's token; keys are full channel names.
@lazySingleton
class ChatRealtimeRemoteDataSource {
  final WorshipApi _api;
  final MemberChatRemoteDataSource _chats;
  final PusherSocket _socket;

  ChatRealtimeRemoteDataSource(this._api, this._chats, this._socket) {
    _socket.connected.listen((_) {
      for (final name in _refs.keys.toList()) {
        _subscribe(name);
      }
    });
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycle);
  }

  final Map<String, int> _refs = {};
  Future<ChatRealtimeConfig?>? _config;
  ChatRealtimeConfig? _known;
  ChatRealtimeConfig? _public;
  Timer? _idle;
  bool _inFront = true;
  DateTime? _lastSeenSent;
  Timer? _beat;
  // ignore: unused_field
  late final AppLifecycleListener _lifecycle;

  bool get isLive => _known != null && _socket.socketId != null;

  /// Messages of the private channel [name] (without the "private-" prefix).
  Stream<PusherMessage> channel(String name) => _watch('private-$name');

  /// Messages of the public channel [name], which visitors hear too: [config]
  /// says where the WebSocket is without asking as a member.
  Stream<PusherMessage> publicChannel(String name, ChatRealtimeConfig? config) {
    if (config != null) _public = config;
    return _watch(name);
  }

  static bool _isPublic(String name) => !name.startsWith('private-') && !name.startsWith('presence-');

  /// Joins the presence channel [name] (without "presence-") while listened
  /// to: the others there see the member, and its events say who comes and goes.
  Stream<PusherMessage> presence(String name) => _watch('presence-$name');

  Stream<PusherMessage> _watch(String name) {
    late final StreamController<PusherMessage> out;
    StreamSubscription<PusherMessage>? sub;
    out = StreamController<PusherMessage>(
      onListen: () {
        sub = _socket.messages.where((m) => m.channel == name).listen(out.add);
        _retain(name);
      },
      onCancel: () {
        sub?.cancel();
        _release(name);
      },
    );
    return out.stream;
  }

  /// A client event ("whisper") to the others on the channel.
  void whisper(String name, String event, Map<String, Object?> data) {
    final full = 'private-$name';
    if (_socket.socketId == null || !_refs.containsKey(full)) return;
    _socket.send('client-$event', data, channel: full);
  }

  void _retain(String name) {
    _idle?.cancel();
    _refs[name] = (_refs[name] ?? 0) + 1;
    if (_refs[name] == 1 && _socket.socketId != null) _subscribe(name);
    _open();
  }

  void _release(String name) {
    final left = (_refs[name] ?? 1) - 1;
    if (left > 0) {
      _refs[name] = left;
      return;
    }
    _refs.remove(name);
    _socket.send('pusher:unsubscribe', {'channel': name});
    if (_refs.isEmpty) {
      _idle = Timer(const Duration(seconds: 20), _socket.close);
    }
  }

  Future<void> _open() async {
    if (!_inFront || _refs.isEmpty) return;
    final public = _public;
    if (public != null && _refs.keys.any(_isPublic)) {
      _socket.open(public.uri);
      if (_refs.keys.every(_isPublic)) return;
    }
    final pending = _config ??= _chats.getSettings().then((s) => s.realtime);
    try {
      _known = await pending;
    } catch (_) {
      _config = null; // asked again next time
      return;
    }
    final config = _known;
    if (config != null && _inFront && _refs.isNotEmpty) _socket.open(config.uri);
    _seen();
    // While the app is in front the member counts as seen now, so "últ. vez"
    // stays right even when the app closes without a pause (web tabs,
    // killed apps).
    _beat ??= Timer.periodic(const Duration(minutes: 2), (_) => _seen());
  }

  /// Tells the API the member was seen now, at most twice a minute; only
  /// when the chat is on for them.
  void _seen() {
    if (_known == null) return;
    final now = DateTime.now();
    final last = _lastSeenSent;
    if (last != null && now.difference(last) < const Duration(seconds: 30)) {
      return;
    }
    _lastSeenSent = now;
    _chats.markSeen().catchError((_) {});
  }

  Future<void> _subscribe(String name) async {
    final socketId = _socket.socketId;
    if (socketId == null) return;
    if (_isPublic(name)) {
      _socket.send('pusher:subscribe', {'channel': name});
      return;
    }
    try {
      final json = await _api.post(
        'broadcasting/auth',
        body: {'socket_id': socketId, 'channel_name': name},
      );
      final auth = json['auth'];
      if (auth is! String || socketId != _socket.socketId) return;
      if (!_refs.containsKey(name)) return;
      final data = json['channel_data'];
      _socket.send('pusher:subscribe', {
        'auth': auth,
        'channel': name,
        if (data is String) 'channel_data': data,
      });
    } catch (_) {
      // Not allowed or offline: polling still brings the messages.
    }
  }

  void _onLifecycle(AppLifecycleState state) {
    _inFront = state == AppLifecycleState.resumed;
    if (_inFront) {
      _open();
    } else if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      // Web tabs go hidden and may never pause.
      _beat?.cancel();
      _beat = null;
      _socket.close();
      // "Last seen" for whoever chats with the member one to one.
      _lastSeenSent = null;
      _seen();
    }
  }
}

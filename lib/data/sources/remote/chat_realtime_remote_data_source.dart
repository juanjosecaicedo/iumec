import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/entities/chat_realtime.dart';
import 'member_chat_remote_data_source.dart';
import 'pusher_socket.dart';
import 'worship_api.dart';

/// The chat's private channels on Reverb. The socket opens while somebody
/// listens and the app is in front, and closes a little after the last one
/// leaves. Channels are authorised by the API with the member's token.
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
  Timer? _idle;
  bool _inFront = true;
  // ignore: unused_field
  late final AppLifecycleListener _lifecycle;

  bool get isLive => _known != null && _socket.socketId != null;

  /// Messages of the private channel [name] (without the "private-" prefix).
  Stream<PusherMessage> channel(String name) {
    late final StreamController<PusherMessage> out;
    StreamSubscription<PusherMessage>? sub;
    out = StreamController<PusherMessage>(
      onListen: () {
        sub = _socket.messages
            .where((m) => m.channel == 'private-$name')
            .listen(out.add);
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
    if (_socket.socketId == null || !_refs.containsKey(name)) return;
    _socket.send('client-$event', data, channel: 'private-$name');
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
    _socket.send('pusher:unsubscribe', {'channel': 'private-$name'});
    if (_refs.isEmpty) {
      _idle = Timer(const Duration(seconds: 20), _socket.close);
    }
  }

  Future<void> _open() async {
    if (!_inFront || _refs.isEmpty) return;
    final pending = _config ??= _chats.getSettings().then((s) => s.realtime);
    try {
      _known = await pending;
    } catch (_) {
      _config = null; // asked again next time
      return;
    }
    final config = _known;
    if (config != null && _inFront && _refs.isNotEmpty) _socket.open(config.uri);
  }

  Future<void> _subscribe(String name) async {
    final socketId = _socket.socketId;
    if (socketId == null) return;
    try {
      final json = await _api.post(
        'broadcasting/auth',
        body: {'socket_id': socketId, 'channel_name': 'private-$name'},
      );
      final auth = json['auth'];
      if (auth is! String || socketId != _socket.socketId) return;
      if (!_refs.containsKey(name)) return;
      _socket.send('pusher:subscribe', {
        'auth': auth,
        'channel': 'private-$name',
      });
    } catch (_) {
      // Not allowed or offline: polling still brings the messages.
    }
  }

  void _onLifecycle(AppLifecycleState state) {
    _inFront = state == AppLifecycleState.resumed;
    if (_inFront) {
      _open();
    } else if (state == AppLifecycleState.paused) {
      _socket.close();
    }
  }
}

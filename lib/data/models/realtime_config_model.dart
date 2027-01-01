import '../../domain/entities/chat_realtime.dart';

class RealtimeConfigModel {
  /// Null when the server has no WebSocket.
  static ChatRealtimeConfig? tryParse(Object? json) {
    if (json is! Map) return null;
    final key = json['key'], host = json['host'], port = json['port'];
    if (key is! String || key.isEmpty || host is! String || host.isEmpty) return null;
    final secure = json['scheme'] != 'http';
    return ChatRealtimeConfig(
      key: key,
      host: host,
      port: port is int ? port : (secure ? 443 : 80),
      secure: secure,
    );
  }

  static Map<String, dynamic>? toJson(ChatRealtimeConfig? config) => config == null
      ? null
      : {
          'key': config.key,
          'host': config.host,
          'port': config.port,
          'scheme': config.secure ? 'https' : 'http',
        };
}

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// HTTP client wrapper that attaches a descriptive User-Agent header on native
/// platforms so backend audit logs identify the app and device instead of
/// `Dart/x.x (dart:io)`.
class AppHttpClient extends http.BaseClient {
  final http.Client _inner;
  Future<String?>? _userAgentFuture;

  AppHttpClient([http.Client? inner]) : _inner = inner ?? http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (!kIsWeb && !request.headers.containsKey('User-Agent')) {
      final userAgent = await (_userAgentFuture ??= _buildUserAgent());
      if (userAgent != null && userAgent.isNotEmpty) {
        request.headers['User-Agent'] = userAgent;
      }
    }
    return _inner.send(request);
  }

  Future<String?> _buildUserAgent() async {
    try {
      final plugin = DeviceInfoPlugin();
      if (defaultTargetPlatform == TargetPlatform.android) {
        final info = await plugin.androidInfo;
        final brand = info.manufacturer.trim();
        final model = info.model.trim();
        final device = model.toLowerCase().startsWith(brand.toLowerCase())
            ? model
            : '$brand $model'.trim();
        final release = info.version.release;
        return 'IUMEC (Android $release; $device)';
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final info = await plugin.iosInfo;
        final device =
            info.name.isNotEmpty ? info.name : info.utsname.machine;
        return 'IUMEC (iOS ${info.systemVersion}; $device)';
      }
    } catch (_) {
      // Fall back to default Dart User-Agent if device info fails.
    }
    return null;
  }

  @override
  void close() {
    _inner.close();
  }
}

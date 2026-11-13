import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';

@lazySingleton
class PushNotificationRemoteDataSource {
  final http.Client _client;

  const PushNotificationRemoteDataSource(this._client);

  static const _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<void> registerDeviceToken({
    required String token,
    required String platform,
    int? memberId,
    String? deviceName,
  }) async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}/api/v1/public/member/device-tokens',
    );

    final response = await _client.post(
      uri,
      headers: _headers,
      body: jsonEncode({
        'token': token,
        'platform': platform,
        'member_id': ?memberId,
        if (deviceName != null && deviceName.isNotEmpty)
          'device_name': deviceName,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw ServerFailure(
        'Error al registrar token de dispositivo (${response.statusCode})',
      );
    }
  }

  Future<void> unregisterDeviceToken(String token) async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}/api/v1/public/member/device-tokens',
    );

    final response = await _client.delete(
      uri,
      headers: _headers,
      body: jsonEncode({'token': token}),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw ServerFailure(
        'Error al eliminar token de dispositivo (${response.statusCode})',
      );
    }
  }
}

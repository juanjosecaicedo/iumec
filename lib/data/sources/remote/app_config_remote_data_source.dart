import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../models/app_config_model.dart';

@lazySingleton
class AppConfigRemoteDataSource {
  final http.Client _client;
  const AppConfigRemoteDataSource(this._client);

  static const _headers = {
    'Accept': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<AppConfigModel> getConfigurations() async {
    try {
      final response = await _client.get(
        Uri.parse('${ApiConstants.baseUrl}/api/v1/configurations'),
        headers: _headers,
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as Map<String, dynamic>? ?? {};
        final app = data['app'] as Map<String, dynamic>? ?? {};
        return AppConfigModel.fromJson(app);
      }
      throw ServerFailure(
        'Error ${response.statusCode} al cargar la configuración',
      );
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }
}

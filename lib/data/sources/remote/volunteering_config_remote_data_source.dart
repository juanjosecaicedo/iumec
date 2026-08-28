import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../models/volunteering_config_model.dart';

@lazySingleton
class VolunteeringConfigRemoteDataSource {
  final http.Client _client;
  const VolunteeringConfigRemoteDataSource(this._client);

  Future<VolunteeringConfigModel> getVolunteeringConfig() async {
    try {
      final response = await _client.get(
        Uri.parse('${ApiConstants.baseUrl}/api/v1/configurations'),
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as Map<String, dynamic>? ?? {};
        final volunteering =
            data['volunteering'] as Map<String, dynamic>? ?? {};
        return VolunteeringConfigModel.fromJson(volunteering);
      }
      throw ServerFailure(
        'Error ${response.statusCode} al cargar la configuración de voluntariado.',
      );
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }
}

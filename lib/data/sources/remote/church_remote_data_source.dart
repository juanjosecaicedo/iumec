import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../models/church_model.dart';

class ChurchRemoteDataSource {
  final http.Client _client;
  const ChurchRemoteDataSource(this._client);

  Future<List<ChurchModel>> getChurches() async {
    try {
      final response = await _client.get(
        Uri.parse('${ApiConstants.baseUrl}/api/v1/public/churches'),
        headers: {
          'Accept': 'application/vnd.api+json',
          'X-Public-Api-Key': ApiConstants.publicApiKey,
        },
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final list = body['data'] as List<dynamic>;
        return list
            .map((item) => ChurchModel.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      throw ServerFailure(
        'Error ${response.statusCode} al cargar las iglesias',
      );
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }
}

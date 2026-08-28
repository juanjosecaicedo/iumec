import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../models/church_model.dart';
import '../../models/church_page_model.dart';

@lazySingleton
class ChurchRemoteDataSource {
  final http.Client _client;
  const ChurchRemoteDataSource(this._client);

  static const _headers = {
    'Accept': 'application/vnd.api+json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<List<ChurchModel>> getChurches() async {
    try {
      final response = await _client.get(
        Uri.parse('${ApiConstants.baseUrl}/api/v1/public/churches'),
        headers: _headers,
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

  Future<ChurchPageModel> getChurchesPaged({
    int page = 1,
    int perPage = 15,
    String? search,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'per_page': perPage.toString(),
        if (search != null && search.isNotEmpty) 'search': search,
      };
      final uri = Uri.parse(
        '${ApiConstants.baseUrl}/api/v1/public/churches',
      ).replace(queryParameters: queryParams);

      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return ChurchPageModel.fromJson(body);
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

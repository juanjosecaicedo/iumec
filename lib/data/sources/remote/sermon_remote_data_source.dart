import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../models/sermon_model.dart';

@lazySingleton
class SermonRemoteDataSource {
  final http.Client _client;
  const SermonRemoteDataSource(this._client);

  static const _base =
      '${ApiConstants.baseUrl}/api/v1/public/member/sermons';

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<List<SermonSeriesModel>> getSeries({required int memberId}) async {
    try {
      final uri = Uri.parse(
        '$_base/series',
      ).replace(queryParameters: {'member_id': memberId.toString()});
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as List<dynamic>? ?? const [];
        return data
            .whereType<Map<String, dynamic>>()
            .map(SermonSeriesModel.fromJson)
            .toList();
      }
      throw ServerFailure('Error ${response.statusCode} al cargar las series.');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<SermonPageModel> getSermons({
    required int memberId,
    int? seriesId,
    String? speaker,
    String? search,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final query = <String, String>{
        'member_id': memberId.toString(),
        'page': page.toString(),
        'per_page': perPage.toString(),
        if (seriesId != null) 'series_id': seriesId.toString(),
        if (speaker != null && speaker.isNotEmpty) 'speaker': speaker,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      };
      final uri = Uri.parse(_base).replace(queryParameters: query);
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        return SermonPageModel.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      throw ServerFailure('Error ${response.statusCode} al cargar las prédicas.');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<SermonModel> getSermonDetail({
    required int sermonId,
    required int memberId,
  }) async {
    try {
      final uri = Uri.parse(
        '$_base/$sermonId',
      ).replace(queryParameters: {'member_id': memberId.toString()});
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return SermonModel.fromJson(
          body['data'] as Map<String, dynamic>? ?? body,
        );
      }
      throw ServerFailure('Error ${response.statusCode} al cargar la prédica.');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }
}
